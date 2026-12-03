require "weak_ref"

module Vulkan
  alias VK = LibVulkan

  class Error < Exception
    getter code : Int32

    def initialize(@code, operation : String)
      super("#{operation} failed (VkResult #{code})")
    end
  end

  enum WaitStatus
    Ready
    Timeout
    NotReady
  end
  record AcquiredImage, index : UInt32, suboptimal : Bool

  abstract class Record
    def initialize(**fields : **T) forall T
      {% for name in T.keys %}
        self.{{name.id}} = fields[{{name.symbolize}}]
      {% end %}
    end

    abstract def resources : Array(Resource)
  end

  # Ownership is expressed by ordinary references. There is no second lifetime graph.
  abstract class Resource
    @owner : Resource? = nil
    @allocator : HostAllocator? = nil
    @release_action : Proc(Nil)? = nil
    @released = false
    @generation = 0_u64
    @owner_generation = 0_u64
    @references = [] of Resource
    # Thread that created the wrapper; finalizer releases are deferred to it.
    @thread : Thread = Thread.current

    getter owner : Resource?
    getter allocator : HostAllocator?
    # :nodoc:
    getter generation : UInt64

    protected def initialize_resource(@owner, @allocator, @release_action : Proc(Nil)? = nil)
      @owner_generation = @owner.try(&.generation) || 0_u64
    end

    def destroyed? : Bool
      @released || (@owner.try { |parent| parent.destroyed? || parent.generation != @owner_generation } || false)
    end

    protected def ensure_alive!
      raise "Vulkan resource has been destroyed" if destroyed?
    end

    # :nodoc:
    def retain(value)
      references = [] of Resource
      Native.references(value, references)
      references.each do |resource|
        next if resource.same?(self) || @references.includes?(resource) || @owner.try(&.same?(resource))
        @references << resource
      end
    end

    # :nodoc:
    def retained_resources : Array(Resource)
      @references.dup
    end

    # :nodoc:
    def clear_references
      @references.clear
    end

    # :nodoc:
    def invalidate_children
      @generation += 1
    end

    # :nodoc:
    def released!
      @released = true
      @release_action = nil
    end

    def release : Nil
      @release_action.try(&.call) unless destroyed?
      released!
    end

    # Garbage-collection backstop. Finalizers run on whichever thread
    # allocates next, but Vulkan objects (and the pools they come from) need
    # external synchronization, so the release is deferred to the thread that
    # created the wrapper: it runs at that thread's next
    # `Vulkan.run_deferred_releases`. Root objects without an owner
    # (instances and devices nobody can reach any more) release directly.
    # Call `#release` explicitly to avoid both.
    def finalize
      return if @released
      if @owner.nil? || @release_action.nil?
        release
      else
        resource = self
        DeferredReleases.enqueue(@thread) { resource.release }
      end
    end

    # :nodoc:
    def device_owner : Device
      return self if self.is_a?(Device)
      owner.not_nil!.device_owner
    end
  end

  # Releases deferred from finalizers to the thread that created each
  # resource. Nothing allocates while the lock is held, because an allocation
  # can run a finalizer that would re-enter it.
  module DeferredReleases
    # :nodoc:
    class Node
      getter thread_id : UInt64
      getter action : Proc(Nil)
      property next : Node?

      def initialize(@thread_id, @action)
      end
    end

    # :nodoc:
    class Retired
      getter thread_id : UInt64
      getter next : Retired?

      def initialize(@thread_id, @next)
      end
    end

    @@lock = Thread::Mutex.new
    @@head : Node? = nil
    @@retired : Retired? = nil

    # Queues *block* for *thread*. Safe from any thread. Runs it at once if
    # *thread* retired (see `Vulkan.retire_deferred_releases`).
    def self.enqueue(thread : Thread, &block : -> Nil) : Nil
      id = ~thread.object_id
      node = Node.new(id, block)
      queued = @@lock.synchronize do
        if retired_locked?(id)
          false
        else
          node.next = @@head
          @@head = node
          true
        end
      end
      block.call unless queued
    end

    # Marks the calling thread as no longer draining: later releases for it
    # run on whichever thread finalizes them, as for unreachable roots.
    def self.retire : Nil
      entry = Retired.new(~Thread.current.object_id, nil)
      @@lock.synchronize do
        unless retired_locked?(entry.thread_id)
          @@retired = Retired.new(entry.thread_id, @@retired)
        end
      end
    end

    private def self.retired_locked?(id : UInt64) : Bool
      entry = @@retired
      while entry
        return true if entry.thread_id == id
        entry = entry.next
      end
      false
    end

    # Returns the number of queued releases for every thread.
    def self.size : Int32
      count = 0
      node = @@lock.synchronize { @@head }
      while node
        count += 1
        node = node.next
      end
      count
    end

    # Runs, in queue order, the releases queued for the calling thread.
    def self.run : Int32
      id = ~Thread.current.object_id
      mine = nil.as(Node?)
      @@lock.synchronize do
        kept = nil.as(Node?)
        node = @@head
        while node
          following = node.next
          if node.thread_id == id
            node.next = mine
            mine = node
          else
            node.next = kept
            kept = node
          end
          node = following
        end
        # Restore the others' newest-first order.
        @@head = nil
        while kept
          following = kept.next
          kept.next = @@head
          @@head = kept
          kept = following
        end
      end
      count = 0
      while node = mine
        mine = node.next
        count += 1
        begin
          node.action.call
        rescue
          # A release has no caller to report to; the rest must still run.
        end
      end
      count
    end
  end

  # Runs the Vulkan releases that garbage-collection finalizers deferred to
  # the calling thread, and returns how many ran. Call it on the thread that
  # owns the device at a safe point, such as after presenting a frame.
  def self.run_deferred_releases : Int32
    DeferredReleases.run
  end

  # Runs the calling thread's deferred releases and stops deferring to it.
  # Call it on a render thread that is about to exit after closing its
  # device: wrappers still waiting for collection then release wherever
  # they are finalized, because nothing else uses the device any more.
  def self.retire_deferred_releases : Int32
    count = DeferredReleases.run
    DeferredReleases.retire
    count + DeferredReleases.run
  end

  class Queue < Resource
    @inflight = [] of Native::Submission
    @presented = [] of Resource

    # Polls completion and releases the queue's references to finished submissions.
    def poll : Nil
      @inflight.each(&.poll)
      @inflight.reject!(&.finished?)
    end

    def in_flight_count : Int32
      @inflight.size
    end

    # :nodoc:
    def prepare_submission(values, fence : Fence?) : Native::Submission
      submission = Native::Submission.new(device_owner, to_unsafe, values, fence)
      @inflight << submission
      submission
    end

    # :nodoc:
    def retain_presentation(info : PresentInfoKHR)
      info.resources.each { |resource| @presented << resource unless @presented.includes?(resource) }
    end

    # :nodoc:
    def completed!
      @inflight.each(&.finish)
      @inflight.clear
      @presented.clear
    end

    def release : Nil
      unless destroyed? || (@inflight.empty? && @presented.empty?)
        # No allocations or exception construction in this finalizer path.
        VK.queue_wait_idle(@native)
      end
      completed!
      super
    end
  end

  class Device < Resource
    # Weak identity cache: the device does not prevent otherwise-unused queues
    # from being collected. Each live native queue has one typed submission owner.
    @queues = [] of WeakRef(Queue)

    # :nodoc:
    def queue_wrapper(native : VK::Queue) : Queue
      @queues.reject! { |reference| reference.value.nil? }
      @queues.each do |reference|
        if queue = reference.value
          return queue if !queue.destroyed? && queue.to_unsafe == native
        end
      end
      queue = Queue.new(native, self)
      @queues << WeakRef.new(queue)
      queue
    end

    # :nodoc:
    def queues_completed!
      @queues.each { |reference| reference.value.try(&.completed!) }
    end
  end

  class SwapchainKHR < Resource
    @acquisitions = [] of Native::Acquisition

    # :nodoc:
    def prepare_acquisition(semaphore : Semaphore?, fence : Fence?) : Native::Acquisition
      @acquisitions.each(&.poll)
      @acquisitions.reject!(&.finished?)
      acquisition = Native::Acquisition.new(device_owner, semaphore, fence)
      @acquisitions << acquisition
      acquisition
    end

    def release : Nil
      @acquisitions.each(&.wait)
      @acquisitions.clear
      super
    end
  end

  module Native
    def self.check(code : Int32, operation : String)
      raise Error.new(code, operation) unless code == VK::SUCCESS
    end

    def self.references(value : Resource, result : Array(Resource))
      result << value
    end

    def self.references(value : Record, result : Array(Resource))
      result.concat(value.resources)
    end

    def self.references(value : Array | StaticArray, result : Array(Resource))
      value.each { |item| references(item, result) }
    end

    def self.references(value, result : Array(Resource))
    end

    @[AlwaysInline]
    def self.keep_alive(value) : Nil
      asm("" :: "r"(pointerof(value)) : "memory" : "volatile")
    end

    # The queue owns this record. It retains command buffers and semaphores,
    # but never the queue itself, avoiding a finalizable ownership cycle.
    class Submission
      getter? finished = false
      getter? submitted = false
      @fence : VK::Fence = 0_u64
      @references = [] of Resource

      def initialize(@device : Device, @queue : VK::Queue, values, @user_fence : Fence? = nil)
        Native.references(values, @references)
        Native.references(@user_fence, @references)
        info = VK::FenceCreateInfo.new(s_type: VK::STRUCTURE_TYPE_FENCE_CREATE_INFO)
        Native.check(VK.create_fence(@device.to_unsafe, pointerof(info), nil, out fence), "vkCreateFence")
        @fence = fence
      end

      def to_unsafe : VK::Fence
        @fence
      end

      def submitted : Nil
        # A private completion fence is independent of user fence resets/reuse.
        code = @user_fence ? VK.queue_submit(@queue, 0_u32, nil, @fence) : VK::SUCCESS
        if code != VK::SUCCESS
          VK.queue_wait_idle(@queue)
          finish
          Native.check(code, "vkQueueSubmit (completion)")
        end
        @submitted = true
      end

      def finish : Nil
        return if @finished
        VK.destroy_fence(@device.to_unsafe, @fence, nil) unless @device.destroyed?
        @finished = true
        @references.clear
        @user_fence = nil
      end

      def poll : Nil
        return if @finished
        return finish if @device.destroyed?
        code = VK.get_fence_status(@device.to_unsafe, @fence)
        finish if code == VK::SUCCESS || code == VK::ERROR_DEVICE_LOST
      end
    end

    # Owned by the swapchain, retaining acquisition synchronization objects.
    class Acquisition
      getter? finished = false
      getter? submitted = false
      @fence : VK::Fence

      def initialize(@device : Device, @semaphore : Semaphore?, @user_fence : Fence?)
        @fence = if user = @user_fence
                   user.to_unsafe
                 else
                   info = VK::FenceCreateInfo.new(s_type: VK::STRUCTURE_TYPE_FENCE_CREATE_INFO)
                   Native.check(VK.create_fence(@device.to_unsafe, pointerof(info), nil, out native), "vkCreateFence")
                   native
                 end
      end

      def to_unsafe : VK::Fence
        @fence
      end

      def submitted : Nil
        @submitted = true
      end

      def finish : Nil
        return if @finished
        VK.destroy_fence(@device.to_unsafe, @fence, nil) unless @user_fence || @device.destroyed?
        @finished = true
        @semaphore = nil
        @user_fence = nil
      end

      def poll : Nil
        return if @finished
        return finish if @device.destroyed? || @user_fence.try(&.destroyed?)
        code = VK.get_fence_status(@device.to_unsafe, @fence)
        finish if code == VK::SUCCESS || code == VK::ERROR_DEVICE_LOST
      end

      def wait : Nil
        return if @finished
        unless @device.destroyed? || @user_fence.try(&.destroyed?)
          VK.wait_for_fences(@device.to_unsafe, 1_u32, pointerof(@fence), VK::TRUE, UInt64::MAX)
        end
        finish
      end
    end
  end
end

lib LibVulkanHostMemory
  {% if flag?(:win32) %}
    # The MSVC runtime has no posix_memalign; aligned blocks need _aligned_free.
    fun aligned_malloc = _aligned_malloc(size : LibC::SizeT, alignment : LibC::SizeT) : Void*
    fun aligned_free = _aligned_free(address : Void*)
  {% else %}
    fun posix_memalign(address : Void**, alignment : LibC::SizeT, size : LibC::SizeT) : Int32
    fun free(address : Void*)
  {% end %}
end

module Vulkan
  # CPU allocations used by custom Vulkan host allocators. Native addresses stay private.
  class HostMemory
    getter size : UInt64

    def initialize(@size, alignment : UInt64)
      @address = allocate_aligned(size, Math.max(alignment, sizeof(Void*).to_u64))
    end

    private def allocate_aligned(size : UInt64, alignment : UInt64) : Void*
      {% if flag?(:win32) %}
        address = LibVulkanHostMemory.aligned_malloc(size, alignment)
        raise "Host allocation failed" if address.null?
        address
      {% else %}
        code = LibVulkanHostMemory.posix_memalign(out address, alignment, size)
        raise "Host allocation failed" unless code == 0
        address
      {% end %}
    end

    def close
      return if @address.null?
      {% if flag?(:win32) %}
        LibVulkanHostMemory.aligned_free(@address)
      {% else %}
        LibVulkanHostMemory.free(@address)
      {% end %}
      @address = Pointer(Void).null
    end

    def finalize
      close
    end
  end

  class HostAllocator
    @context : Native::AllocatorContext?

    # :nodoc:
    def native_context : Native::AllocatorContext
      @context ||= Native::AllocatorContext.new(self)
    end

    def to_unsafe
      native_context.to_unsafe
    end

    def allocate(size : UInt64, alignment : UInt64, scope : LibVulkan::SystemAllocationScope) : HostMemory?
      HostMemory.new(size, alignment)
    rescue
      nil
    end

    def reallocate(previous : HostMemory?, size : UInt64, alignment : UInt64, scope : LibVulkan::SystemAllocationScope) : HostMemory?
      return allocate(size, alignment, scope) unless previous
      if size == 0
        free(previous)
        return nil
      end
      replacement = allocate(size, alignment, scope)
      if replacement
        replacement.@address.as(UInt8*).copy_from(previous.@address.as(UInt8*), Math.min(previous.size, size))
        free(previous)
      end
      replacement
    end

    def free(memory : HostMemory)
      memory.close
    end

    def allocated(size : UInt64, type : LibVulkan::InternalAllocationType, scope : LibVulkan::SystemAllocationScope)
    end

    def freed(size : UInt64, type : LibVulkan::InternalAllocationType, scope : LibVulkan::SystemAllocationScope)
    end
  end

  module Native
    class AllocatorContext
      getter callbacks : VK::AllocationCallbacks = VK::AllocationCallbacks.new
      @box : Pointer(AllocatorContext) = Pointer(AllocatorContext).null
      @memory = {} of UInt64 => HostMemory

      def to_unsafe
        pointerof(@callbacks)
      end

      def initialize(@allocator : HostAllocator)
        @box = Pointer(AllocatorContext).malloc(1, self)
        @callbacks = VK::AllocationCallbacks.new(
          p_user_data: @box.as(Void*),
          pfn_allocation: ->(data : Void*, size : LibC::SizeT, alignment : LibC::SizeT, scope : VK::SystemAllocationScope) {
            data.as(AllocatorContext*).value.allocate(size, alignment, scope)
          },
          pfn_reallocation: ->(data : Void*, previous : Void*, size : LibC::SizeT, alignment : LibC::SizeT, scope : VK::SystemAllocationScope) {
            data.as(AllocatorContext*).value.reallocate(previous, size, alignment, scope)
          },
          pfn_free: ->(data : Void*, address : Void*) { data.as(AllocatorContext*).value.free(address) })
      end

      def allocate(size, alignment, scope) : Void*
        memory = @allocator.allocate(size, alignment, scope)
        return Pointer(Void).null unless memory
        @memory[memory.@address.address] = memory
        memory.@address
      rescue
        Pointer(Void).null
      end

      def reallocate(address, size, alignment, scope) : Void*
        previous = @memory[address.address]?
        memory = @allocator.reallocate(previous, size, alignment, scope)
        if memory
          @memory.delete(address.address)
          @memory[memory.@address.address] = memory
          memory.@address
        else
          @memory.delete(address.address) if size == 0
          Pointer(Void).null
        end
      rescue
        Pointer(Void).null
      end

      def free(address)
        if memory = @memory.delete(address.address)
          @allocator.free(memory)
        end
      end
    end
  end
end
