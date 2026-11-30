# Generated object methods. Native pointers are confined to implementation bodies.
module Vulkan
  class Buffer < Resource
    def initialize(@native : VK::Buffer, owner : Resource? = nil, allocator : HostAllocator? = nil, *, owned : Bool = false)
      initialize_resource(owner, allocator, owned ? self.class.release_action(@native, owner, allocator) : nil)
    end

    def to_unsafe : VK::Buffer
      ensure_alive!
      @native
    end

    # :nodoc:
    def self.release_action(native : VK::Buffer, owner : Resource?, allocator : HostAllocator?) : Proc(Nil)?
      parent = owner.not_nil!.device_owner.to_unsafe
      -> { VK.destroy_buffer(parent, native, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null)); nil }
    end
  end

  class Image < Resource
    def initialize(@native : VK::Image, owner : Resource? = nil, allocator : HostAllocator? = nil, *, owned : Bool = false)
      initialize_resource(owner, allocator, owned ? self.class.release_action(@native, owner, allocator) : nil)
    end

    def to_unsafe : VK::Image
      ensure_alive!
      @native
    end

    # :nodoc:
    def self.release_action(native : VK::Image, owner : Resource?, allocator : HostAllocator?) : Proc(Nil)?
      parent = owner.not_nil!.device_owner.to_unsafe
      -> { VK.destroy_image(parent, native, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null)); nil }
    end
  end

  class Instance < Resource
    def initialize(@native : VK::Instance, owner : Resource? = nil, allocator : HostAllocator? = nil, *, owned : Bool = false)
      initialize_resource(owner, allocator, owned ? self.class.release_action(@native, owner, allocator) : nil)
    end

    def to_unsafe : VK::Instance
      ensure_alive!
      @native
    end

    # :nodoc:
    def self.release_action(native : VK::Instance, owner : Resource?, allocator : HostAllocator?) : Proc(Nil)?
      -> { VK.destroy_instance(native, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null)); nil }
    end

    # vkDestroyInstance
    def destroy(allocator : HostAllocator? = nil)
      allocator ||= self.try(&.allocator)
      return if self.try(&.destroyed?)
      VK.destroy_instance(to_unsafe, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null))
      self.try(&.released!)
      nil
    ensure
      Native.keep_alive({self, allocator})
    end

    # vkDestroySurfaceKHR
    def destroy_surface_khr(surface : SurfaceKHR? = nil, allocator : HostAllocator? = nil)
      allocator ||= surface.try(&.allocator)
      return if surface.try(&.destroyed?)
      VK.destroy_surface_khr(to_unsafe, (surface ? surface.to_unsafe : VK::SurfaceKHR.new(0_u64)), (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null))
      surface.try(&.released!)
      nil
    ensure
      Native.keep_alive({self, surface, allocator})
    end

    # vkEnumeratePhysicalDeviceGroups
    def enumerate_physical_device_groups
      count_1 = UInt32.new(0)
      Native.check(VK.enumerate_physical_device_groups(to_unsafe, pointerof(count_1), nil), "vkEnumeratePhysicalDeviceGroups")
      loop do
        values_2 = Array(VK::PhysicalDeviceGroupProperties).new(count_1.to_i) { PhysicalDeviceGroupProperties.new.to_unsafe.value }
        code = VK.enumerate_physical_device_groups(to_unsafe, pointerof(count_1), values_2.to_unsafe)
        if code == VK::INCOMPLETE
          Native.check(VK.enumerate_physical_device_groups(to_unsafe, pointerof(count_1), nil), "vkEnumeratePhysicalDeviceGroups")
          next
        end
        Native.check(code, "vkEnumeratePhysicalDeviceGroups")
        values_2 = values_2.first(count_1.to_i)
        return values_2.map { |v| PhysicalDeviceGroupProperties.new(v, self) }
      end
    ensure
      Native.keep_alive({self})
    end

    # vkEnumeratePhysicalDevices
    def enumerate_physical_devices
      count_1 = UInt32.new(0)
      Native.check(VK.enumerate_physical_devices(to_unsafe, pointerof(count_1), nil), "vkEnumeratePhysicalDevices")
      loop do
        values_2 = Array(VK::PhysicalDevice).new(count_1.to_i) { VK::PhysicalDevice.new(0_u64) }
        code = VK.enumerate_physical_devices(to_unsafe, pointerof(count_1), values_2.to_unsafe)
        if code == VK::INCOMPLETE
          Native.check(VK.enumerate_physical_devices(to_unsafe, pointerof(count_1), nil), "vkEnumeratePhysicalDevices")
          next
        end
        Native.check(code, "vkEnumeratePhysicalDevices")
        values_2 = values_2.first(count_1.to_i)
        return values_2.map { |v| PhysicalDevice.new(v, self) }
      end
    ensure
      Native.keep_alive({self})
    end

    # vkGetInstanceProcAddr
    def supports_command?(name : String)
      result = VK.get_instance_proc_addr(to_unsafe, name.to_unsafe)
      !result.pointer.null?
    ensure
      Native.keep_alive({self, name})
    end
  end

  class PhysicalDevice < Resource
    def initialize(@native : VK::PhysicalDevice, owner : Resource? = nil, allocator : HostAllocator? = nil, *, owned : Bool = false)
      initialize_resource(owner, allocator, owned ? self.class.release_action(@native, owner, allocator) : nil)
    end

    def to_unsafe : VK::PhysicalDevice
      ensure_alive!
      @native
    end

    # :nodoc:
    def self.release_action(native : VK::PhysicalDevice, owner : Resource?, allocator : HostAllocator?) : Proc(Nil)?
      nil
    end

    # vkCreateDevice
    def create_device(create_info : DeviceCreateInfo, allocator : HostAllocator? = nil)
      code = VK.create_device(to_unsafe, create_info.to_unsafe, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null), out output_3)
      Native.check(code, "vkCreateDevice")
      Device.new(output_3, self, allocator, owned: true).tap { |resource| resource.retain(create_info) }
    ensure
      Native.keep_alive({self, create_info, allocator})
    end

    # vkEnumerateDeviceExtensionProperties
    def enumerate_device_extension_properties(layer_name : String? = nil)
      count_2 = UInt32.new(0)
      Native.check(VK.enumerate_device_extension_properties(to_unsafe, (layer_name ? layer_name.to_unsafe : Pointer(UInt8).null), pointerof(count_2), nil), "vkEnumerateDeviceExtensionProperties")
      loop do
        values_3 = Array(VK::ExtensionProperties).new(count_2.to_i) { ExtensionProperties.new.to_unsafe.value }
        code = VK.enumerate_device_extension_properties(to_unsafe, (layer_name ? layer_name.to_unsafe : Pointer(UInt8).null), pointerof(count_2), values_3.to_unsafe)
        if code == VK::INCOMPLETE
          Native.check(VK.enumerate_device_extension_properties(to_unsafe, (layer_name ? layer_name.to_unsafe : Pointer(UInt8).null), pointerof(count_2), nil), "vkEnumerateDeviceExtensionProperties")
          next
        end
        Native.check(code, "vkEnumerateDeviceExtensionProperties")
        values_3 = values_3.first(count_2.to_i)
        return values_3.map { |v| ExtensionProperties.new(v, self) }
      end
    ensure
      Native.keep_alive({self, layer_name})
    end

    # vkEnumerateDeviceLayerProperties
    def enumerate_device_layer_properties
      count_1 = UInt32.new(0)
      Native.check(VK.enumerate_device_layer_properties(to_unsafe, pointerof(count_1), nil), "vkEnumerateDeviceLayerProperties")
      loop do
        values_2 = Array(VK::LayerProperties).new(count_1.to_i) { LayerProperties.new.to_unsafe.value }
        code = VK.enumerate_device_layer_properties(to_unsafe, pointerof(count_1), values_2.to_unsafe)
        if code == VK::INCOMPLETE
          Native.check(VK.enumerate_device_layer_properties(to_unsafe, pointerof(count_1), nil), "vkEnumerateDeviceLayerProperties")
          next
        end
        Native.check(code, "vkEnumerateDeviceLayerProperties")
        values_2 = values_2.first(count_1.to_i)
        return values_2.map { |v| LayerProperties.new(v, self) }
      end
    ensure
      Native.keep_alive({self})
    end

    # vkGetPhysicalDeviceExternalBufferProperties
    def get_external_buffer_properties(external_buffer_info : PhysicalDeviceExternalBufferInfo, external_buffer_properties : ExternalBufferProperties = ExternalBufferProperties.new)
      output_2 = external_buffer_properties.to_unsafe.value
      VK.get_physical_device_external_buffer_properties(to_unsafe, external_buffer_info.to_unsafe, pointerof(output_2))
      external_buffer_properties.read_native(output_2, self)
    ensure
      Native.keep_alive({self, external_buffer_info, external_buffer_properties})
    end

    # vkGetPhysicalDeviceExternalFenceProperties
    def get_external_fence_properties(external_fence_info : PhysicalDeviceExternalFenceInfo, external_fence_properties : ExternalFenceProperties = ExternalFenceProperties.new)
      output_2 = external_fence_properties.to_unsafe.value
      VK.get_physical_device_external_fence_properties(to_unsafe, external_fence_info.to_unsafe, pointerof(output_2))
      external_fence_properties.read_native(output_2, self)
    ensure
      Native.keep_alive({self, external_fence_info, external_fence_properties})
    end

    # vkGetPhysicalDeviceExternalSemaphoreProperties
    def get_external_semaphore_properties(external_semaphore_info : PhysicalDeviceExternalSemaphoreInfo, external_semaphore_properties : ExternalSemaphoreProperties = ExternalSemaphoreProperties.new)
      output_2 = external_semaphore_properties.to_unsafe.value
      VK.get_physical_device_external_semaphore_properties(to_unsafe, external_semaphore_info.to_unsafe, pointerof(output_2))
      external_semaphore_properties.read_native(output_2, self)
    ensure
      Native.keep_alive({self, external_semaphore_info, external_semaphore_properties})
    end

    # vkGetPhysicalDeviceFeatures
    def get_features(features : PhysicalDeviceFeatures = PhysicalDeviceFeatures.new)
      output_1 = features.to_unsafe.value
      VK.get_physical_device_features(to_unsafe, pointerof(output_1))
      features.read_native(output_1, self)
    ensure
      Native.keep_alive({self, features})
    end

    # vkGetPhysicalDeviceFeatures2
    def get_features2(features : PhysicalDeviceFeatures2 = PhysicalDeviceFeatures2.new)
      output_1 = features.to_unsafe.value
      VK.get_physical_device_features2(to_unsafe, pointerof(output_1))
      features.read_native(output_1, self)
    ensure
      Native.keep_alive({self, features})
    end

    # vkGetPhysicalDeviceFormatProperties
    def get_format_properties(format : Format, format_properties : FormatProperties = FormatProperties.new)
      output_2 = format_properties.to_unsafe.value
      VK.get_physical_device_format_properties(to_unsafe, format, pointerof(output_2))
      format_properties.read_native(output_2, self)
    ensure
      Native.keep_alive({self, format, format_properties})
    end

    # vkGetPhysicalDeviceFormatProperties2
    def get_format_properties2(format : Format, format_properties : FormatProperties2 = FormatProperties2.new)
      output_2 = format_properties.to_unsafe.value
      VK.get_physical_device_format_properties2(to_unsafe, format, pointerof(output_2))
      format_properties.read_native(output_2, self)
    ensure
      Native.keep_alive({self, format, format_properties})
    end

    # vkGetPhysicalDeviceImageFormatProperties
    def get_image_format_properties(format : Format, type : ImageType, tiling : ImageTiling, usage : ImageUsageFlags, flags : ImageCreateFlags, image_format_properties : ImageFormatProperties = ImageFormatProperties.new)
      output_6 = image_format_properties.to_unsafe.value
      code = VK.get_physical_device_image_format_properties(to_unsafe, format, type, tiling, usage, flags, pointerof(output_6))
      Native.check(code, "vkGetPhysicalDeviceImageFormatProperties")
      image_format_properties.read_native(output_6, self)
    ensure
      Native.keep_alive({self, format, type, tiling, usage, flags, image_format_properties})
    end

    # vkGetPhysicalDeviceImageFormatProperties2
    def get_image_format_properties2(image_format_info : PhysicalDeviceImageFormatInfo2, image_format_properties : ImageFormatProperties2 = ImageFormatProperties2.new)
      output_2 = image_format_properties.to_unsafe.value
      code = VK.get_physical_device_image_format_properties2(to_unsafe, image_format_info.to_unsafe, pointerof(output_2))
      Native.check(code, "vkGetPhysicalDeviceImageFormatProperties2")
      image_format_properties.read_native(output_2, self)
    ensure
      Native.keep_alive({self, image_format_info, image_format_properties})
    end

    # vkGetPhysicalDeviceMemoryProperties
    def get_memory_properties(memory_properties : PhysicalDeviceMemoryProperties = PhysicalDeviceMemoryProperties.new)
      output_1 = memory_properties.to_unsafe.value
      VK.get_physical_device_memory_properties(to_unsafe, pointerof(output_1))
      memory_properties.read_native(output_1, self)
    ensure
      Native.keep_alive({self, memory_properties})
    end

    # vkGetPhysicalDeviceMemoryProperties2
    def get_memory_properties2(memory_properties : PhysicalDeviceMemoryProperties2 = PhysicalDeviceMemoryProperties2.new)
      output_1 = memory_properties.to_unsafe.value
      VK.get_physical_device_memory_properties2(to_unsafe, pointerof(output_1))
      memory_properties.read_native(output_1, self)
    ensure
      Native.keep_alive({self, memory_properties})
    end

    # vkGetPhysicalDeviceProperties
    def get_properties(properties : PhysicalDeviceProperties = PhysicalDeviceProperties.new)
      output_1 = properties.to_unsafe.value
      VK.get_physical_device_properties(to_unsafe, pointerof(output_1))
      properties.read_native(output_1, self)
    ensure
      Native.keep_alive({self, properties})
    end

    # vkGetPhysicalDeviceProperties2
    def get_properties2(properties : PhysicalDeviceProperties2 = PhysicalDeviceProperties2.new)
      output_1 = properties.to_unsafe.value
      VK.get_physical_device_properties2(to_unsafe, pointerof(output_1))
      properties.read_native(output_1, self)
    ensure
      Native.keep_alive({self, properties})
    end

    # vkGetPhysicalDeviceQueueFamilyProperties
    def get_queue_family_properties
      count_1 = UInt32.new(0)
      VK.get_physical_device_queue_family_properties(to_unsafe, pointerof(count_1), nil)
      loop do
        values_2 = Array(VK::QueueFamilyProperties).new(count_1.to_i) { QueueFamilyProperties.new.to_unsafe.value }
        VK.get_physical_device_queue_family_properties(to_unsafe, pointerof(count_1), values_2.to_unsafe)
        values_2 = values_2.first(count_1.to_i)
        return values_2.map { |v| QueueFamilyProperties.new(v, self) }
      end
    ensure
      Native.keep_alive({self})
    end

    # vkGetPhysicalDeviceQueueFamilyProperties2
    def get_queue_family_properties2
      count_1 = UInt32.new(0)
      VK.get_physical_device_queue_family_properties2(to_unsafe, pointerof(count_1), nil)
      loop do
        values_2 = Array(VK::QueueFamilyProperties2).new(count_1.to_i) { QueueFamilyProperties2.new.to_unsafe.value }
        VK.get_physical_device_queue_family_properties2(to_unsafe, pointerof(count_1), values_2.to_unsafe)
        values_2 = values_2.first(count_1.to_i)
        return values_2.map { |v| QueueFamilyProperties2.new(v, self) }
      end
    ensure
      Native.keep_alive({self})
    end

    # vkGetPhysicalDeviceSparseImageFormatProperties
    def get_sparse_image_format_properties(format : Format, type : ImageType, samples : SampleCountFlagBits, usage : ImageUsageFlags, tiling : ImageTiling)
      count_6 = UInt32.new(0)
      VK.get_physical_device_sparse_image_format_properties(to_unsafe, format, type, samples, usage, tiling, pointerof(count_6), nil)
      loop do
        values_7 = Array(VK::SparseImageFormatProperties).new(count_6.to_i) { SparseImageFormatProperties.new.to_unsafe.value }
        VK.get_physical_device_sparse_image_format_properties(to_unsafe, format, type, samples, usage, tiling, pointerof(count_6), values_7.to_unsafe)
        values_7 = values_7.first(count_6.to_i)
        return values_7.map { |v| SparseImageFormatProperties.new(v, self) }
      end
    ensure
      Native.keep_alive({self, format, type, samples, usage, tiling})
    end

    # vkGetPhysicalDeviceSparseImageFormatProperties2
    def get_sparse_image_format_properties2(format_info : PhysicalDeviceSparseImageFormatInfo2)
      count_2 = UInt32.new(0)
      VK.get_physical_device_sparse_image_format_properties2(to_unsafe, format_info.to_unsafe, pointerof(count_2), nil)
      loop do
        values_3 = Array(VK::SparseImageFormatProperties2).new(count_2.to_i) { SparseImageFormatProperties2.new.to_unsafe.value }
        VK.get_physical_device_sparse_image_format_properties2(to_unsafe, format_info.to_unsafe, pointerof(count_2), values_3.to_unsafe)
        values_3 = values_3.first(count_2.to_i)
        return values_3.map { |v| SparseImageFormatProperties2.new(v, self) }
      end
    ensure
      Native.keep_alive({self, format_info})
    end

    # vkGetPhysicalDeviceSurfaceCapabilitiesKHR
    def get_surface_capabilities_khr(surface : SurfaceKHR, surface_capabilities : SurfaceCapabilitiesKHR = SurfaceCapabilitiesKHR.new)
      output_2 = surface_capabilities.to_unsafe.value
      code = VK.get_physical_device_surface_capabilities_khr(to_unsafe, surface.to_unsafe, pointerof(output_2))
      Native.check(code, "vkGetPhysicalDeviceSurfaceCapabilitiesKHR")
      surface_capabilities.read_native(output_2, self)
    ensure
      Native.keep_alive({self, surface, surface_capabilities})
    end

    # vkGetPhysicalDeviceSurfaceFormatsKHR
    def get_surface_formats_khr(surface : SurfaceKHR? = nil)
      count_2 = UInt32.new(0)
      Native.check(VK.get_physical_device_surface_formats_khr(to_unsafe, (surface ? surface.to_unsafe : VK::SurfaceKHR.new(0_u64)), pointerof(count_2), nil), "vkGetPhysicalDeviceSurfaceFormatsKHR")
      loop do
        values_3 = Array(VK::SurfaceFormatKHR).new(count_2.to_i) { SurfaceFormatKHR.new.to_unsafe.value }
        code = VK.get_physical_device_surface_formats_khr(to_unsafe, (surface ? surface.to_unsafe : VK::SurfaceKHR.new(0_u64)), pointerof(count_2), values_3.to_unsafe)
        if code == VK::INCOMPLETE
          Native.check(VK.get_physical_device_surface_formats_khr(to_unsafe, (surface ? surface.to_unsafe : VK::SurfaceKHR.new(0_u64)), pointerof(count_2), nil), "vkGetPhysicalDeviceSurfaceFormatsKHR")
          next
        end
        Native.check(code, "vkGetPhysicalDeviceSurfaceFormatsKHR")
        values_3 = values_3.first(count_2.to_i)
        return values_3.map { |v| SurfaceFormatKHR.new(v, self) }
      end
    ensure
      Native.keep_alive({self, surface})
    end

    # vkGetPhysicalDeviceSurfacePresentModesKHR
    def get_surface_present_modes_khr(surface : SurfaceKHR? = nil)
      count_2 = UInt32.new(0)
      Native.check(VK.get_physical_device_surface_present_modes_khr(to_unsafe, (surface ? surface.to_unsafe : VK::SurfaceKHR.new(0_u64)), pointerof(count_2), nil), "vkGetPhysicalDeviceSurfacePresentModesKHR")
      loop do
        values_3 = Array(VK::PresentModeKHR).new(count_2.to_i) { VK::PresentModeKHR.new(0_u64) }
        code = VK.get_physical_device_surface_present_modes_khr(to_unsafe, (surface ? surface.to_unsafe : VK::SurfaceKHR.new(0_u64)), pointerof(count_2), values_3.to_unsafe)
        if code == VK::INCOMPLETE
          Native.check(VK.get_physical_device_surface_present_modes_khr(to_unsafe, (surface ? surface.to_unsafe : VK::SurfaceKHR.new(0_u64)), pointerof(count_2), nil), "vkGetPhysicalDeviceSurfacePresentModesKHR")
          next
        end
        Native.check(code, "vkGetPhysicalDeviceSurfacePresentModesKHR")
        values_3 = values_3.first(count_2.to_i)
        return values_3.map { |v| v }
      end
    ensure
      Native.keep_alive({self, surface})
    end

    # vkGetPhysicalDeviceSurfaceSupportKHR
    def get_surface_support_khr(queue_family_index : UInt32, surface : SurfaceKHR)
      code = VK.get_physical_device_surface_support_khr(to_unsafe, queue_family_index, surface.to_unsafe, out output_3)
      Native.check(code, "vkGetPhysicalDeviceSurfaceSupportKHR")
      output_3
    ensure
      Native.keep_alive({self, queue_family_index, surface})
    end

    # vkGetPhysicalDeviceToolProperties
    def get_tool_properties
      count_1 = UInt32.new(0)
      Native.check(VK.get_physical_device_tool_properties(to_unsafe, pointerof(count_1), nil), "vkGetPhysicalDeviceToolProperties")
      loop do
        values_2 = Array(VK::PhysicalDeviceToolProperties).new(count_1.to_i) { PhysicalDeviceToolProperties.new.to_unsafe.value }
        code = VK.get_physical_device_tool_properties(to_unsafe, pointerof(count_1), values_2.to_unsafe)
        if code == VK::INCOMPLETE
          Native.check(VK.get_physical_device_tool_properties(to_unsafe, pointerof(count_1), nil), "vkGetPhysicalDeviceToolProperties")
          next
        end
        Native.check(code, "vkGetPhysicalDeviceToolProperties")
        values_2 = values_2.first(count_1.to_i)
        return values_2.map { |v| PhysicalDeviceToolProperties.new(v, self) }
      end
    ensure
      Native.keep_alive({self})
    end
  end

  class Device < Resource
    def initialize(@native : VK::Device, owner : Resource? = nil, allocator : HostAllocator? = nil, *, owned : Bool = false)
      initialize_resource(owner, allocator, owned ? self.class.release_action(@native, owner, allocator) : nil)
    end

    def to_unsafe : VK::Device
      ensure_alive!
      @native
    end

    # :nodoc:
    def self.release_action(native : VK::Device, owner : Resource?, allocator : HostAllocator?) : Proc(Nil)?
      -> { VK.destroy_device(native, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null)); nil }
    end

    # vkAcquireNextImageKHR
    def acquire_next_image_khr(swapchain : SwapchainKHR, timeout : UInt64, semaphore : Semaphore? = nil, fence : Fence? = nil)
      acquisition = swapchain.prepare_acquisition(semaphore, fence)
      code = VK.acquire_next_image_khr(to_unsafe, swapchain.to_unsafe, timeout, (semaphore ? semaphore.to_unsafe : VK::Semaphore.new(0_u64)), acquisition.to_unsafe, out output_5)
      acquisition.submitted if code == VK::SUCCESS || code == VK::SUBOPTIMAL_KHR
      return AcquiredImage.new(output_5, code == VK::SUBOPTIMAL_KHR) if code == VK::SUCCESS || code == VK::SUBOPTIMAL_KHR
      Native.check(code, "vkAcquireNextImageKHR")
      raise Error.new(code, "vkAcquireNextImageKHR")
    ensure
      acquisition.try { |value| value.finish unless value.submitted? }
      Native.keep_alive({self, swapchain, timeout, semaphore, fence})
    end

    # vkAllocateCommandBuffers
    def allocate_command_buffers(allocate_info : CommandBufferAllocateInfo)
      values_2 = Array(VK::CommandBuffer).new(allocate_info.to_unsafe.value.command_buffer_count.to_i) { VK::CommandBuffer.new(0_u64) }
      code = VK.allocate_command_buffers(to_unsafe, allocate_info.to_unsafe, values_2.to_unsafe)
      Native.check(code, "vkAllocateCommandBuffers")
      values_2.map { |v| CommandBuffer.new(v, allocate_info.command_pool.not_nil!, nil, owned: true) }
    ensure
      Native.keep_alive({self, allocate_info})
    end

    # vkAllocateDescriptorSets
    def allocate_descriptor_sets(allocate_info : DescriptorSetAllocateInfo)
      values_2 = Array(VK::DescriptorSet).new(allocate_info.to_unsafe.value.descriptor_set_count.to_i) { VK::DescriptorSet.new(0_u64) }
      code = VK.allocate_descriptor_sets(to_unsafe, allocate_info.to_unsafe, values_2.to_unsafe)
      Native.check(code, "vkAllocateDescriptorSets")
      values_2.map { |v| DescriptorSet.new(v, allocate_info.descriptor_pool.not_nil!, nil, owned: true) }
    ensure
      Native.keep_alive({self, allocate_info})
    end

    # vkAllocateMemory
    def allocate_memory(allocate_info : MemoryAllocateInfo, allocator : HostAllocator? = nil)
      code = VK.allocate_memory(to_unsafe, allocate_info.to_unsafe, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null), out output_3)
      Native.check(code, "vkAllocateMemory")
      DeviceMemory.new(output_3, self, allocator, owned: true)
    ensure
      Native.keep_alive({self, allocate_info, allocator})
    end

    # vkBindBufferMemory
    def bind_buffer_memory(buffer : Buffer, memory : DeviceMemory, memory_offset : DeviceSize)
      code = VK.bind_buffer_memory(to_unsafe, buffer.to_unsafe, memory.to_unsafe, memory_offset)
      Native.check(code, "vkBindBufferMemory")
      buffer.retain(memory)
      nil
    ensure
      Native.keep_alive({self, buffer, memory, memory_offset})
    end

    # vkBindBufferMemory2
    def bind_buffer_memory2(bind_infos : Array(BindBufferMemoryInfo))
      native_bind_infos = bind_infos.map { |v| v.to_unsafe.value }
      code = VK.bind_buffer_memory2(to_unsafe, bind_infos.size.to_u32, native_bind_infos.to_unsafe)
      Native.check(code, "vkBindBufferMemory2")
      bind_infos.each { |info| info.buffer.not_nil!.retain(info.memory) }
      nil
    ensure
      Native.keep_alive({self, bind_infos, native_bind_infos})
    end

    # vkBindImageMemory
    def bind_image_memory(image : Image, memory : DeviceMemory, memory_offset : DeviceSize)
      code = VK.bind_image_memory(to_unsafe, image.to_unsafe, memory.to_unsafe, memory_offset)
      Native.check(code, "vkBindImageMemory")
      image.retain(memory)
      nil
    ensure
      Native.keep_alive({self, image, memory, memory_offset})
    end

    # vkBindImageMemory2
    def bind_image_memory2(bind_infos : Array(BindImageMemoryInfo))
      native_bind_infos = bind_infos.map { |v| v.to_unsafe.value }
      code = VK.bind_image_memory2(to_unsafe, bind_infos.size.to_u32, native_bind_infos.to_unsafe)
      Native.check(code, "vkBindImageMemory2")
      bind_infos.each { |info| info.image.not_nil!.retain(info.memory) }
      nil
    ensure
      Native.keep_alive({self, bind_infos, native_bind_infos})
    end

    # vkCreateBuffer
    def create_buffer(create_info : BufferCreateInfo, allocator : HostAllocator? = nil)
      code = VK.create_buffer(to_unsafe, create_info.to_unsafe, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null), out output_3)
      Native.check(code, "vkCreateBuffer")
      Buffer.new(output_3, self, allocator, owned: true).tap { |resource| resource.retain(create_info) }
    ensure
      Native.keep_alive({self, create_info, allocator})
    end

    # vkCreateBufferView
    def create_buffer_view(create_info : BufferViewCreateInfo, allocator : HostAllocator? = nil)
      code = VK.create_buffer_view(to_unsafe, create_info.to_unsafe, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null), out output_3)
      Native.check(code, "vkCreateBufferView")
      BufferView.new(output_3, self, allocator, owned: true).tap { |resource| resource.retain(create_info) }
    ensure
      Native.keep_alive({self, create_info, allocator})
    end

    # vkCreateCommandPool
    def create_command_pool(create_info : CommandPoolCreateInfo, allocator : HostAllocator? = nil)
      code = VK.create_command_pool(to_unsafe, create_info.to_unsafe, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null), out output_3)
      Native.check(code, "vkCreateCommandPool")
      CommandPool.new(output_3, self, allocator, owned: true).tap { |resource| resource.retain(create_info) }
    ensure
      Native.keep_alive({self, create_info, allocator})
    end

    # vkCreateComputePipelines
    def create_compute_pipelines(create_infos : Array(ComputePipelineCreateInfo), pipeline_cache : PipelineCache? = nil, allocator : HostAllocator? = nil)
      native_create_infos = create_infos.map { |v| v.to_unsafe.value }
      values_5 = Array(VK::Pipeline).new(create_infos.size.to_u32.to_i) { VK::Pipeline.new(0_u64) }
      code = VK.create_compute_pipelines(to_unsafe, (pipeline_cache ? pipeline_cache.to_unsafe : VK::PipelineCache.new(0_u64)), create_infos.size.to_u32, native_create_infos.to_unsafe, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null), values_5.to_unsafe)
      if code != VK::SUCCESS
        values_5.each { |pipeline| VK.destroy_pipeline(to_unsafe, pipeline, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null)) unless pipeline == 0 }
      end
      Native.check(code, "vkCreateComputePipelines")
      values_5.map { |v| Pipeline.new(v, self, allocator, owned: true).tap { |resource| resource.retain(create_infos) } }
    ensure
      Native.keep_alive({self, create_infos, pipeline_cache, allocator, native_create_infos})
    end

    # vkCreateDescriptorPool
    def create_descriptor_pool(create_info : DescriptorPoolCreateInfo, allocator : HostAllocator? = nil)
      code = VK.create_descriptor_pool(to_unsafe, create_info.to_unsafe, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null), out output_3)
      Native.check(code, "vkCreateDescriptorPool")
      DescriptorPool.new(output_3, self, allocator, owned: true).tap { |resource| resource.retain(create_info) }.tap { |pool| pool.individual_free = create_info.flags & VK::DESCRIPTOR_POOL_CREATE_FREE_DESCRIPTOR_SET_BIT != 0 }
    ensure
      Native.keep_alive({self, create_info, allocator})
    end

    # vkCreateDescriptorSetLayout
    def create_descriptor_set_layout(create_info : DescriptorSetLayoutCreateInfo, allocator : HostAllocator? = nil)
      code = VK.create_descriptor_set_layout(to_unsafe, create_info.to_unsafe, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null), out output_3)
      Native.check(code, "vkCreateDescriptorSetLayout")
      DescriptorSetLayout.new(output_3, self, allocator, owned: true).tap { |resource| resource.retain(create_info) }
    ensure
      Native.keep_alive({self, create_info, allocator})
    end

    # vkCreateDescriptorUpdateTemplate
    def create_descriptor_update_template(create_info : DescriptorUpdateTemplateCreateInfo, allocator : HostAllocator? = nil)
      code = VK.create_descriptor_update_template(to_unsafe, create_info.to_unsafe, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null), out output_3)
      Native.check(code, "vkCreateDescriptorUpdateTemplate")
      DescriptorUpdateTemplate.new(output_3, self, allocator, owned: true).tap { |resource| resource.retain(create_info) }
    ensure
      Native.keep_alive({self, create_info, allocator})
    end

    # vkCreateEvent
    def create_event(create_info : EventCreateInfo, allocator : HostAllocator? = nil)
      code = VK.create_event(to_unsafe, create_info.to_unsafe, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null), out output_3)
      Native.check(code, "vkCreateEvent")
      Event.new(output_3, self, allocator, owned: true).tap { |resource| resource.retain(create_info) }
    ensure
      Native.keep_alive({self, create_info, allocator})
    end

    # vkCreateFence
    def create_fence(create_info : FenceCreateInfo, allocator : HostAllocator? = nil)
      code = VK.create_fence(to_unsafe, create_info.to_unsafe, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null), out output_3)
      Native.check(code, "vkCreateFence")
      Fence.new(output_3, self, allocator, owned: true).tap { |resource| resource.retain(create_info) }
    ensure
      Native.keep_alive({self, create_info, allocator})
    end

    # vkCreateFramebuffer
    def create_framebuffer(create_info : FramebufferCreateInfo, allocator : HostAllocator? = nil)
      code = VK.create_framebuffer(to_unsafe, create_info.to_unsafe, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null), out output_3)
      Native.check(code, "vkCreateFramebuffer")
      Framebuffer.new(output_3, self, allocator, owned: true).tap { |resource| resource.retain(create_info) }
    ensure
      Native.keep_alive({self, create_info, allocator})
    end

    # vkCreateGraphicsPipelines
    def create_graphics_pipelines(create_infos : Array(GraphicsPipelineCreateInfo), pipeline_cache : PipelineCache? = nil, allocator : HostAllocator? = nil)
      native_create_infos = create_infos.map { |v| v.to_unsafe.value }
      values_5 = Array(VK::Pipeline).new(create_infos.size.to_u32.to_i) { VK::Pipeline.new(0_u64) }
      code = VK.create_graphics_pipelines(to_unsafe, (pipeline_cache ? pipeline_cache.to_unsafe : VK::PipelineCache.new(0_u64)), create_infos.size.to_u32, native_create_infos.to_unsafe, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null), values_5.to_unsafe)
      if code != VK::SUCCESS
        values_5.each { |pipeline| VK.destroy_pipeline(to_unsafe, pipeline, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null)) unless pipeline == 0 }
      end
      Native.check(code, "vkCreateGraphicsPipelines")
      values_5.map { |v| Pipeline.new(v, self, allocator, owned: true).tap { |resource| resource.retain(create_infos) } }
    ensure
      Native.keep_alive({self, create_infos, pipeline_cache, allocator, native_create_infos})
    end

    # vkCreateImage
    def create_image(create_info : ImageCreateInfo, allocator : HostAllocator? = nil)
      code = VK.create_image(to_unsafe, create_info.to_unsafe, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null), out output_3)
      Native.check(code, "vkCreateImage")
      Image.new(output_3, self, allocator, owned: true).tap { |resource| resource.retain(create_info) }
    ensure
      Native.keep_alive({self, create_info, allocator})
    end

    # vkCreateImageView
    def create_image_view(create_info : ImageViewCreateInfo, allocator : HostAllocator? = nil)
      code = VK.create_image_view(to_unsafe, create_info.to_unsafe, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null), out output_3)
      Native.check(code, "vkCreateImageView")
      ImageView.new(output_3, self, allocator, owned: true).tap { |resource| resource.retain(create_info) }
    ensure
      Native.keep_alive({self, create_info, allocator})
    end

    # vkCreatePipelineCache
    def create_pipeline_cache(create_info : PipelineCacheCreateInfo, allocator : HostAllocator? = nil)
      code = VK.create_pipeline_cache(to_unsafe, create_info.to_unsafe, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null), out output_3)
      Native.check(code, "vkCreatePipelineCache")
      PipelineCache.new(output_3, self, allocator, owned: true).tap { |resource| resource.retain(create_info) }
    ensure
      Native.keep_alive({self, create_info, allocator})
    end

    # vkCreatePipelineLayout
    def create_pipeline_layout(create_info : PipelineLayoutCreateInfo, allocator : HostAllocator? = nil)
      code = VK.create_pipeline_layout(to_unsafe, create_info.to_unsafe, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null), out output_3)
      Native.check(code, "vkCreatePipelineLayout")
      PipelineLayout.new(output_3, self, allocator, owned: true).tap { |resource| resource.retain(create_info) }
    ensure
      Native.keep_alive({self, create_info, allocator})
    end

    # vkCreatePrivateDataSlot
    def create_private_data_slot(create_info : PrivateDataSlotCreateInfo, allocator : HostAllocator? = nil)
      code = VK.create_private_data_slot(to_unsafe, create_info.to_unsafe, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null), out output_3)
      Native.check(code, "vkCreatePrivateDataSlot")
      PrivateDataSlot.new(output_3, self, allocator, owned: true).tap { |resource| resource.retain(create_info) }
    ensure
      Native.keep_alive({self, create_info, allocator})
    end

    # vkCreateQueryPool
    def create_query_pool(create_info : QueryPoolCreateInfo, allocator : HostAllocator? = nil)
      code = VK.create_query_pool(to_unsafe, create_info.to_unsafe, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null), out output_3)
      Native.check(code, "vkCreateQueryPool")
      QueryPool.new(output_3, self, allocator, owned: true).tap { |resource| resource.retain(create_info) }
    ensure
      Native.keep_alive({self, create_info, allocator})
    end

    # vkCreateRenderPass
    def create_render_pass(create_info : RenderPassCreateInfo, allocator : HostAllocator? = nil)
      code = VK.create_render_pass(to_unsafe, create_info.to_unsafe, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null), out output_3)
      Native.check(code, "vkCreateRenderPass")
      RenderPass.new(output_3, self, allocator, owned: true).tap { |resource| resource.retain(create_info) }
    ensure
      Native.keep_alive({self, create_info, allocator})
    end

    # vkCreateRenderPass2
    def create_render_pass2(create_info : RenderPassCreateInfo2, allocator : HostAllocator? = nil)
      code = VK.create_render_pass2(to_unsafe, create_info.to_unsafe, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null), out output_3)
      Native.check(code, "vkCreateRenderPass2")
      RenderPass.new(output_3, self, allocator, owned: true).tap { |resource| resource.retain(create_info) }
    ensure
      Native.keep_alive({self, create_info, allocator})
    end

    # vkCreateSampler
    def create_sampler(create_info : SamplerCreateInfo, allocator : HostAllocator? = nil)
      code = VK.create_sampler(to_unsafe, create_info.to_unsafe, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null), out output_3)
      Native.check(code, "vkCreateSampler")
      Sampler.new(output_3, self, allocator, owned: true).tap { |resource| resource.retain(create_info) }
    ensure
      Native.keep_alive({self, create_info, allocator})
    end

    # vkCreateSamplerYcbcrConversion
    def create_sampler_ycbcr_conversion(create_info : SamplerYcbcrConversionCreateInfo, allocator : HostAllocator? = nil)
      code = VK.create_sampler_ycbcr_conversion(to_unsafe, create_info.to_unsafe, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null), out output_3)
      Native.check(code, "vkCreateSamplerYcbcrConversion")
      SamplerYcbcrConversion.new(output_3, self, allocator, owned: true).tap { |resource| resource.retain(create_info) }
    ensure
      Native.keep_alive({self, create_info, allocator})
    end

    # vkCreateSemaphore
    def create_semaphore(create_info : SemaphoreCreateInfo, allocator : HostAllocator? = nil)
      code = VK.create_semaphore(to_unsafe, create_info.to_unsafe, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null), out output_3)
      Native.check(code, "vkCreateSemaphore")
      Semaphore.new(output_3, self, allocator, owned: true).tap { |resource| resource.retain(create_info) }
    ensure
      Native.keep_alive({self, create_info, allocator})
    end

    # vkCreateShaderModule
    def create_shader_module(create_info : ShaderModuleCreateInfo, allocator : HostAllocator? = nil)
      code = VK.create_shader_module(to_unsafe, create_info.to_unsafe, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null), out output_3)
      Native.check(code, "vkCreateShaderModule")
      ShaderModule.new(output_3, self, allocator, owned: true).tap { |resource| resource.retain(create_info) }
    ensure
      Native.keep_alive({self, create_info, allocator})
    end

    # vkCreateSwapchainKHR
    def create_swapchain_khr(create_info : SwapchainCreateInfoKHR, allocator : HostAllocator? = nil)
      code = VK.create_swapchain_khr(to_unsafe, create_info.to_unsafe, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null), out output_3)
      Native.check(code, "vkCreateSwapchainKHR")
      SwapchainKHR.new(output_3, self, allocator, owned: true).tap { |resource| resource.retain(create_info) }
    ensure
      Native.keep_alive({self, create_info, allocator})
    end

    # vkDestroyBuffer
    def destroy_buffer(buffer : Buffer? = nil, allocator : HostAllocator? = nil)
      allocator ||= buffer.try(&.allocator)
      return if buffer.try(&.destroyed?)
      VK.destroy_buffer(to_unsafe, (buffer ? buffer.to_unsafe : VK::Buffer.new(0_u64)), (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null))
      buffer.try(&.released!)
      nil
    ensure
      Native.keep_alive({self, buffer, allocator})
    end

    # vkDestroyBufferView
    def destroy_buffer_view(buffer_view : BufferView? = nil, allocator : HostAllocator? = nil)
      allocator ||= buffer_view.try(&.allocator)
      return if buffer_view.try(&.destroyed?)
      VK.destroy_buffer_view(to_unsafe, (buffer_view ? buffer_view.to_unsafe : VK::BufferView.new(0_u64)), (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null))
      buffer_view.try(&.released!)
      nil
    ensure
      Native.keep_alive({self, buffer_view, allocator})
    end

    # vkDestroyCommandPool
    def destroy_command_pool(command_pool : CommandPool? = nil, allocator : HostAllocator? = nil)
      allocator ||= command_pool.try(&.allocator)
      return if command_pool.try(&.destroyed?)
      VK.destroy_command_pool(to_unsafe, (command_pool ? command_pool.to_unsafe : VK::CommandPool.new(0_u64)), (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null))
      command_pool.try(&.released!)
      nil
    ensure
      Native.keep_alive({self, command_pool, allocator})
    end

    # vkDestroyDescriptorPool
    def destroy_descriptor_pool(descriptor_pool : DescriptorPool? = nil, allocator : HostAllocator? = nil)
      allocator ||= descriptor_pool.try(&.allocator)
      return if descriptor_pool.try(&.destroyed?)
      VK.destroy_descriptor_pool(to_unsafe, (descriptor_pool ? descriptor_pool.to_unsafe : VK::DescriptorPool.new(0_u64)), (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null))
      descriptor_pool.try(&.released!)
      nil
    ensure
      Native.keep_alive({self, descriptor_pool, allocator})
    end

    # vkDestroyDescriptorSetLayout
    def destroy_descriptor_set_layout(descriptor_set_layout : DescriptorSetLayout? = nil, allocator : HostAllocator? = nil)
      allocator ||= descriptor_set_layout.try(&.allocator)
      return if descriptor_set_layout.try(&.destroyed?)
      VK.destroy_descriptor_set_layout(to_unsafe, (descriptor_set_layout ? descriptor_set_layout.to_unsafe : VK::DescriptorSetLayout.new(0_u64)), (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null))
      descriptor_set_layout.try(&.released!)
      nil
    ensure
      Native.keep_alive({self, descriptor_set_layout, allocator})
    end

    # vkDestroyDescriptorUpdateTemplate
    def destroy_descriptor_update_template(descriptor_update_template : DescriptorUpdateTemplate? = nil, allocator : HostAllocator? = nil)
      allocator ||= descriptor_update_template.try(&.allocator)
      return if descriptor_update_template.try(&.destroyed?)
      VK.destroy_descriptor_update_template(to_unsafe, (descriptor_update_template ? descriptor_update_template.to_unsafe : VK::DescriptorUpdateTemplate.new(0_u64)), (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null))
      descriptor_update_template.try(&.released!)
      nil
    ensure
      Native.keep_alive({self, descriptor_update_template, allocator})
    end

    # vkDestroyDevice
    def destroy(allocator : HostAllocator? = nil)
      allocator ||= self.try(&.allocator)
      return if self.try(&.destroyed?)
      VK.destroy_device(to_unsafe, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null))
      self.try(&.released!)
      nil
    ensure
      Native.keep_alive({self, allocator})
    end

    # vkDestroyEvent
    def destroy_event(event : Event? = nil, allocator : HostAllocator? = nil)
      allocator ||= event.try(&.allocator)
      return if event.try(&.destroyed?)
      VK.destroy_event(to_unsafe, (event ? event.to_unsafe : VK::Event.new(0_u64)), (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null))
      event.try(&.released!)
      nil
    ensure
      Native.keep_alive({self, event, allocator})
    end

    # vkDestroyFence
    def destroy_fence(fence : Fence? = nil, allocator : HostAllocator? = nil)
      allocator ||= fence.try(&.allocator)
      return if fence.try(&.destroyed?)
      VK.destroy_fence(to_unsafe, (fence ? fence.to_unsafe : VK::Fence.new(0_u64)), (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null))
      fence.try(&.released!)
      nil
    ensure
      Native.keep_alive({self, fence, allocator})
    end

    # vkDestroyFramebuffer
    def destroy_framebuffer(framebuffer : Framebuffer? = nil, allocator : HostAllocator? = nil)
      allocator ||= framebuffer.try(&.allocator)
      return if framebuffer.try(&.destroyed?)
      VK.destroy_framebuffer(to_unsafe, (framebuffer ? framebuffer.to_unsafe : VK::Framebuffer.new(0_u64)), (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null))
      framebuffer.try(&.released!)
      nil
    ensure
      Native.keep_alive({self, framebuffer, allocator})
    end

    # vkDestroyImage
    def destroy_image(image : Image? = nil, allocator : HostAllocator? = nil)
      allocator ||= image.try(&.allocator)
      return if image.try(&.destroyed?)
      VK.destroy_image(to_unsafe, (image ? image.to_unsafe : VK::Image.new(0_u64)), (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null))
      image.try(&.released!)
      nil
    ensure
      Native.keep_alive({self, image, allocator})
    end

    # vkDestroyImageView
    def destroy_image_view(image_view : ImageView? = nil, allocator : HostAllocator? = nil)
      allocator ||= image_view.try(&.allocator)
      return if image_view.try(&.destroyed?)
      VK.destroy_image_view(to_unsafe, (image_view ? image_view.to_unsafe : VK::ImageView.new(0_u64)), (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null))
      image_view.try(&.released!)
      nil
    ensure
      Native.keep_alive({self, image_view, allocator})
    end

    # vkDestroyPipeline
    def destroy_pipeline(pipeline : Pipeline? = nil, allocator : HostAllocator? = nil)
      allocator ||= pipeline.try(&.allocator)
      return if pipeline.try(&.destroyed?)
      VK.destroy_pipeline(to_unsafe, (pipeline ? pipeline.to_unsafe : VK::Pipeline.new(0_u64)), (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null))
      pipeline.try(&.released!)
      nil
    ensure
      Native.keep_alive({self, pipeline, allocator})
    end

    # vkDestroyPipelineCache
    def destroy_pipeline_cache(pipeline_cache : PipelineCache? = nil, allocator : HostAllocator? = nil)
      allocator ||= pipeline_cache.try(&.allocator)
      return if pipeline_cache.try(&.destroyed?)
      VK.destroy_pipeline_cache(to_unsafe, (pipeline_cache ? pipeline_cache.to_unsafe : VK::PipelineCache.new(0_u64)), (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null))
      pipeline_cache.try(&.released!)
      nil
    ensure
      Native.keep_alive({self, pipeline_cache, allocator})
    end

    # vkDestroyPipelineLayout
    def destroy_pipeline_layout(pipeline_layout : PipelineLayout? = nil, allocator : HostAllocator? = nil)
      allocator ||= pipeline_layout.try(&.allocator)
      return if pipeline_layout.try(&.destroyed?)
      VK.destroy_pipeline_layout(to_unsafe, (pipeline_layout ? pipeline_layout.to_unsafe : VK::PipelineLayout.new(0_u64)), (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null))
      pipeline_layout.try(&.released!)
      nil
    ensure
      Native.keep_alive({self, pipeline_layout, allocator})
    end

    # vkDestroyPrivateDataSlot
    def destroy_private_data_slot(private_data_slot : PrivateDataSlot? = nil, allocator : HostAllocator? = nil)
      allocator ||= private_data_slot.try(&.allocator)
      return if private_data_slot.try(&.destroyed?)
      VK.destroy_private_data_slot(to_unsafe, (private_data_slot ? private_data_slot.to_unsafe : VK::PrivateDataSlot.new(0_u64)), (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null))
      private_data_slot.try(&.released!)
      nil
    ensure
      Native.keep_alive({self, private_data_slot, allocator})
    end

    # vkDestroyQueryPool
    def destroy_query_pool(query_pool : QueryPool? = nil, allocator : HostAllocator? = nil)
      allocator ||= query_pool.try(&.allocator)
      return if query_pool.try(&.destroyed?)
      VK.destroy_query_pool(to_unsafe, (query_pool ? query_pool.to_unsafe : VK::QueryPool.new(0_u64)), (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null))
      query_pool.try(&.released!)
      nil
    ensure
      Native.keep_alive({self, query_pool, allocator})
    end

    # vkDestroyRenderPass
    def destroy_render_pass(render_pass : RenderPass? = nil, allocator : HostAllocator? = nil)
      allocator ||= render_pass.try(&.allocator)
      return if render_pass.try(&.destroyed?)
      VK.destroy_render_pass(to_unsafe, (render_pass ? render_pass.to_unsafe : VK::RenderPass.new(0_u64)), (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null))
      render_pass.try(&.released!)
      nil
    ensure
      Native.keep_alive({self, render_pass, allocator})
    end

    # vkDestroySampler
    def destroy_sampler(sampler : Sampler? = nil, allocator : HostAllocator? = nil)
      allocator ||= sampler.try(&.allocator)
      return if sampler.try(&.destroyed?)
      VK.destroy_sampler(to_unsafe, (sampler ? sampler.to_unsafe : VK::Sampler.new(0_u64)), (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null))
      sampler.try(&.released!)
      nil
    ensure
      Native.keep_alive({self, sampler, allocator})
    end

    # vkDestroySamplerYcbcrConversion
    def destroy_sampler_ycbcr_conversion(ycbcr_conversion : SamplerYcbcrConversion? = nil, allocator : HostAllocator? = nil)
      allocator ||= ycbcr_conversion.try(&.allocator)
      return if ycbcr_conversion.try(&.destroyed?)
      VK.destroy_sampler_ycbcr_conversion(to_unsafe, (ycbcr_conversion ? ycbcr_conversion.to_unsafe : VK::SamplerYcbcrConversion.new(0_u64)), (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null))
      ycbcr_conversion.try(&.released!)
      nil
    ensure
      Native.keep_alive({self, ycbcr_conversion, allocator})
    end

    # vkDestroySemaphore
    def destroy_semaphore(semaphore : Semaphore? = nil, allocator : HostAllocator? = nil)
      allocator ||= semaphore.try(&.allocator)
      return if semaphore.try(&.destroyed?)
      VK.destroy_semaphore(to_unsafe, (semaphore ? semaphore.to_unsafe : VK::Semaphore.new(0_u64)), (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null))
      semaphore.try(&.released!)
      nil
    ensure
      Native.keep_alive({self, semaphore, allocator})
    end

    # vkDestroyShaderModule
    def destroy_shader_module(shader_module : ShaderModule? = nil, allocator : HostAllocator? = nil)
      allocator ||= shader_module.try(&.allocator)
      return if shader_module.try(&.destroyed?)
      VK.destroy_shader_module(to_unsafe, (shader_module ? shader_module.to_unsafe : VK::ShaderModule.new(0_u64)), (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null))
      shader_module.try(&.released!)
      nil
    ensure
      Native.keep_alive({self, shader_module, allocator})
    end

    # vkDestroySwapchainKHR
    def destroy_swapchain_khr(swapchain : SwapchainKHR? = nil, allocator : HostAllocator? = nil)
      allocator ||= swapchain.try(&.allocator)
      return if swapchain.try(&.destroyed?)
      VK.destroy_swapchain_khr(to_unsafe, (swapchain ? swapchain.to_unsafe : VK::SwapchainKHR.new(0_u64)), (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null))
      swapchain.try(&.released!)
      nil
    ensure
      Native.keep_alive({self, swapchain, allocator})
    end

    # vkDeviceWaitIdle
    def wait_idle
      code = VK.device_wait_idle(to_unsafe)
      Native.check(code, "vkDeviceWaitIdle")
      queues_completed!
      nil
    ensure
      Native.keep_alive({self})
    end

    # vkFlushMappedMemoryRanges
    def flush_mapped_memory_ranges(memory_ranges : Array(MappedMemoryRange))
      native_memory_ranges = memory_ranges.map { |v| v.to_unsafe.value }
      code = VK.flush_mapped_memory_ranges(to_unsafe, memory_ranges.size.to_u32, native_memory_ranges.to_unsafe)
      Native.check(code, "vkFlushMappedMemoryRanges")
      nil
    ensure
      Native.keep_alive({self, memory_ranges, native_memory_ranges})
    end

    # vkFreeCommandBuffers
    def free_command_buffers(command_pool : CommandPool, command_buffers : Array(CommandBuffer))
      native_command_buffers = command_buffers.map { |v| v.to_unsafe }
      VK.free_command_buffers(to_unsafe, command_pool.to_unsafe, command_buffers.size.to_u32, native_command_buffers.to_unsafe)
      command_buffers.each(&.released!)
      nil
    ensure
      Native.keep_alive({self, command_pool, command_buffers, native_command_buffers})
    end

    # vkFreeDescriptorSets
    def free_descriptor_sets(descriptor_pool : DescriptorPool, descriptor_sets : Array(DescriptorSet))
      native_descriptor_sets = descriptor_sets.map { |v| v.to_unsafe }
      code = VK.free_descriptor_sets(to_unsafe, descriptor_pool.to_unsafe, descriptor_sets.size.to_u32, native_descriptor_sets.to_unsafe)
      Native.check(code, "vkFreeDescriptorSets")
      descriptor_sets.each(&.released!)
      nil
    ensure
      Native.keep_alive({self, descriptor_pool, descriptor_sets, native_descriptor_sets})
    end

    # vkFreeMemory
    def free_memory(memory : DeviceMemory? = nil, allocator : HostAllocator? = nil)
      allocator ||= memory.try(&.allocator)
      return if memory.try(&.destroyed?)
      VK.free_memory(to_unsafe, (memory ? memory.to_unsafe : VK::DeviceMemory.new(0_u64)), (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null))
      memory.try(&.released!)
      nil
    ensure
      Native.keep_alive({self, memory, allocator})
    end

    # vkGetBufferDeviceAddress
    def get_buffer_address(info : BufferDeviceAddressInfo)
      result = VK.get_buffer_device_address(to_unsafe, info.to_unsafe)
      result
    ensure
      Native.keep_alive({self, info})
    end

    # vkGetBufferMemoryRequirements
    def get_buffer_memory_requirements(buffer : Buffer, memory_requirements : MemoryRequirements = MemoryRequirements.new)
      output_2 = memory_requirements.to_unsafe.value
      VK.get_buffer_memory_requirements(to_unsafe, buffer.to_unsafe, pointerof(output_2))
      memory_requirements.read_native(output_2, self)
    ensure
      Native.keep_alive({self, buffer, memory_requirements})
    end

    # vkGetBufferMemoryRequirements2
    def get_buffer_memory_requirements2(info : BufferMemoryRequirementsInfo2, memory_requirements : MemoryRequirements2 = MemoryRequirements2.new)
      output_2 = memory_requirements.to_unsafe.value
      VK.get_buffer_memory_requirements2(to_unsafe, info.to_unsafe, pointerof(output_2))
      memory_requirements.read_native(output_2, self)
    ensure
      Native.keep_alive({self, info, memory_requirements})
    end

    # vkGetBufferOpaqueCaptureAddress
    def get_buffer_opaque_capture_address(info : BufferDeviceAddressInfo)
      result = VK.get_buffer_opaque_capture_address(to_unsafe, info.to_unsafe)
      result
    ensure
      Native.keep_alive({self, info})
    end

    # vkGetDescriptorSetLayoutSupport
    def get_descriptor_set_layout_support(create_info : DescriptorSetLayoutCreateInfo, support : DescriptorSetLayoutSupport = DescriptorSetLayoutSupport.new)
      output_2 = support.to_unsafe.value
      VK.get_descriptor_set_layout_support(to_unsafe, create_info.to_unsafe, pointerof(output_2))
      support.read_native(output_2, self)
    ensure
      Native.keep_alive({self, create_info, support})
    end

    # vkGetDeviceBufferMemoryRequirements
    def get_buffer_memory_requirements(info : DeviceBufferMemoryRequirements, memory_requirements : MemoryRequirements2 = MemoryRequirements2.new)
      output_2 = memory_requirements.to_unsafe.value
      VK.get_device_buffer_memory_requirements(to_unsafe, info.to_unsafe, pointerof(output_2))
      memory_requirements.read_native(output_2, self)
    ensure
      Native.keep_alive({self, info, memory_requirements})
    end

    # vkGetDeviceGroupPeerMemoryFeatures
    def get_group_peer_memory_features(heap_index : UInt32, local_device_index : UInt32, remote_device_index : UInt32)
      VK.get_device_group_peer_memory_features(to_unsafe, heap_index, local_device_index, remote_device_index, out output_4)
      output_4
    ensure
      Native.keep_alive({self, heap_index, local_device_index, remote_device_index})
    end

    # vkGetDeviceImageMemoryRequirements
    def get_image_memory_requirements(info : DeviceImageMemoryRequirements, memory_requirements : MemoryRequirements2 = MemoryRequirements2.new)
      output_2 = memory_requirements.to_unsafe.value
      VK.get_device_image_memory_requirements(to_unsafe, info.to_unsafe, pointerof(output_2))
      memory_requirements.read_native(output_2, self)
    ensure
      Native.keep_alive({self, info, memory_requirements})
    end

    # vkGetDeviceImageSparseMemoryRequirements
    def get_image_sparse_memory_requirements(info : DeviceImageMemoryRequirements)
      count_2 = UInt32.new(0)
      VK.get_device_image_sparse_memory_requirements(to_unsafe, info.to_unsafe, pointerof(count_2), nil)
      loop do
        values_3 = Array(VK::SparseImageMemoryRequirements2).new(count_2.to_i) { SparseImageMemoryRequirements2.new.to_unsafe.value }
        VK.get_device_image_sparse_memory_requirements(to_unsafe, info.to_unsafe, pointerof(count_2), values_3.to_unsafe)
        values_3 = values_3.first(count_2.to_i)
        return values_3.map { |v| SparseImageMemoryRequirements2.new(v, self) }
      end
    ensure
      Native.keep_alive({self, info})
    end

    # vkGetDeviceMemoryCommitment
    def get_memory_commitment(memory : DeviceMemory)
      VK.get_device_memory_commitment(to_unsafe, memory.to_unsafe, out output_2)
      output_2
    ensure
      Native.keep_alive({self, memory})
    end

    # vkGetDeviceMemoryOpaqueCaptureAddress
    def get_memory_opaque_capture_address(info : DeviceMemoryOpaqueCaptureAddressInfo)
      result = VK.get_device_memory_opaque_capture_address(to_unsafe, info.to_unsafe)
      result
    ensure
      Native.keep_alive({self, info})
    end

    # vkGetDeviceProcAddr
    def supports_command?(name : String)
      result = VK.get_device_proc_addr(to_unsafe, name.to_unsafe)
      !result.pointer.null?
    ensure
      Native.keep_alive({self, name})
    end

    # vkGetDeviceQueue
    def get_queue(queue_family_index : UInt32, queue_index : UInt32)
      VK.get_device_queue(to_unsafe, queue_family_index, queue_index, out output_3)
      queue_wrapper(output_3)
    ensure
      Native.keep_alive({self, queue_family_index, queue_index})
    end

    # vkGetDeviceQueue2
    def get_queue2(queue_info : DeviceQueueInfo2)
      VK.get_device_queue2(to_unsafe, queue_info.to_unsafe, out output_2)
      queue_wrapper(output_2)
    ensure
      Native.keep_alive({self, queue_info})
    end

    # vkGetEventStatus
    def get_event_status(event : Event)
      code = VK.get_event_status(to_unsafe, event.to_unsafe)
      return true if code == VK::EVENT_SET
      return false if code == VK::EVENT_RESET
      Native.check(code, "vkGetEventStatus")
      nil
    ensure
      Native.keep_alive({self, event})
    end

    # vkGetFenceStatus
    def get_fence_status(fence : Fence)
      code = VK.get_fence_status(to_unsafe, fence.to_unsafe)
      return WaitStatus::Timeout if code == VK::TIMEOUT
      return WaitStatus::NotReady if code == VK::NOT_READY
      Native.check(code, "vkGetFenceStatus")
      WaitStatus::Ready
    ensure
      Native.keep_alive({self, fence})
    end

    # vkGetImageMemoryRequirements
    def get_image_memory_requirements(image : Image, memory_requirements : MemoryRequirements = MemoryRequirements.new)
      output_2 = memory_requirements.to_unsafe.value
      VK.get_image_memory_requirements(to_unsafe, image.to_unsafe, pointerof(output_2))
      memory_requirements.read_native(output_2, self)
    ensure
      Native.keep_alive({self, image, memory_requirements})
    end

    # vkGetImageMemoryRequirements2
    def get_image_memory_requirements2(info : ImageMemoryRequirementsInfo2, memory_requirements : MemoryRequirements2 = MemoryRequirements2.new)
      output_2 = memory_requirements.to_unsafe.value
      VK.get_image_memory_requirements2(to_unsafe, info.to_unsafe, pointerof(output_2))
      memory_requirements.read_native(output_2, self)
    ensure
      Native.keep_alive({self, info, memory_requirements})
    end

    # vkGetImageSparseMemoryRequirements
    def get_image_sparse_memory_requirements(image : Image)
      count_2 = UInt32.new(0)
      VK.get_image_sparse_memory_requirements(to_unsafe, image.to_unsafe, pointerof(count_2), nil)
      loop do
        values_3 = Array(VK::SparseImageMemoryRequirements).new(count_2.to_i) { SparseImageMemoryRequirements.new.to_unsafe.value }
        VK.get_image_sparse_memory_requirements(to_unsafe, image.to_unsafe, pointerof(count_2), values_3.to_unsafe)
        values_3 = values_3.first(count_2.to_i)
        return values_3.map { |v| SparseImageMemoryRequirements.new(v, self) }
      end
    ensure
      Native.keep_alive({self, image})
    end

    # vkGetImageSparseMemoryRequirements2
    def get_image_sparse_memory_requirements2(info : ImageSparseMemoryRequirementsInfo2)
      count_2 = UInt32.new(0)
      VK.get_image_sparse_memory_requirements2(to_unsafe, info.to_unsafe, pointerof(count_2), nil)
      loop do
        values_3 = Array(VK::SparseImageMemoryRequirements2).new(count_2.to_i) { SparseImageMemoryRequirements2.new.to_unsafe.value }
        VK.get_image_sparse_memory_requirements2(to_unsafe, info.to_unsafe, pointerof(count_2), values_3.to_unsafe)
        values_3 = values_3.first(count_2.to_i)
        return values_3.map { |v| SparseImageMemoryRequirements2.new(v, self) }
      end
    ensure
      Native.keep_alive({self, info})
    end

    # vkGetImageSubresourceLayout
    def get_image_subresource_layout(image : Image, subresource : ImageSubresource, layout : SubresourceLayout = SubresourceLayout.new)
      output_3 = layout.to_unsafe.value
      VK.get_image_subresource_layout(to_unsafe, image.to_unsafe, subresource.to_unsafe, pointerof(output_3))
      layout.read_native(output_3, self)
    ensure
      Native.keep_alive({self, image, subresource, layout})
    end

    # vkGetPipelineCacheData
    def get_pipeline_cache_data(pipeline_cache : PipelineCache)
      count_2 = LibC::SizeT.new(0)
      Native.check(VK.get_pipeline_cache_data(to_unsafe, pipeline_cache.to_unsafe, pointerof(count_2), nil), "vkGetPipelineCacheData")
      loop do
        values_3 = Array(UInt8).new(count_2.to_i) { UInt8.new(0_u64) }
        code = VK.get_pipeline_cache_data(to_unsafe, pipeline_cache.to_unsafe, pointerof(count_2), values_3.to_unsafe)
        if code == VK::INCOMPLETE
          Native.check(VK.get_pipeline_cache_data(to_unsafe, pipeline_cache.to_unsafe, pointerof(count_2), nil), "vkGetPipelineCacheData")
          next
        end
        Native.check(code, "vkGetPipelineCacheData")
        values_3 = values_3.first(count_2.to_i)
        return Bytes.new(values_3.size) { |j| values_3[j] }
      end
    ensure
      Native.keep_alive({self, pipeline_cache})
    end

    # vkGetPrivateData
    def get_private_data(object_type : ObjectType, object_handle : UInt64, private_data_slot : PrivateDataSlot)
      VK.get_private_data(to_unsafe, object_type, object_handle, private_data_slot.to_unsafe, out output_4)
      output_4
    ensure
      Native.keep_alive({self, object_type, object_handle, private_data_slot})
    end

    # vkGetQueryPoolResults
    def get_query_pool_results(query_pool : QueryPool, first_query : UInt32, query_count : UInt32, data_size : LibC::SizeT, stride : DeviceSize, flags : QueryResultFlags)
      values_5 = Array(UInt8).new(data_size.to_i) { UInt8.new(0_u64) }
      code = VK.get_query_pool_results(to_unsafe, query_pool.to_unsafe, first_query, query_count, data_size, values_5.to_unsafe, stride, flags)
      Native.check(code, "vkGetQueryPoolResults")
      Bytes.new(values_5.size) { |j| values_5[j] }
    ensure
      Native.keep_alive({self, query_pool, first_query, query_count, data_size, stride, flags})
    end

    # vkGetRenderAreaGranularity
    def get_render_area_granularity(render_pass : RenderPass, granularity : Extent2D = Extent2D.new)
      output_2 = granularity.to_unsafe.value
      VK.get_render_area_granularity(to_unsafe, render_pass.to_unsafe, pointerof(output_2))
      granularity.read_native(output_2, self)
    ensure
      Native.keep_alive({self, render_pass, granularity})
    end

    # vkGetSemaphoreCounterValue
    def get_semaphore_counter_value(semaphore : Semaphore)
      code = VK.get_semaphore_counter_value(to_unsafe, semaphore.to_unsafe, out output_2)
      Native.check(code, "vkGetSemaphoreCounterValue")
      output_2
    ensure
      Native.keep_alive({self, semaphore})
    end

    # vkGetSwapchainImagesKHR
    def get_swapchain_images_khr(swapchain : SwapchainKHR)
      count_2 = UInt32.new(0)
      Native.check(VK.get_swapchain_images_khr(to_unsafe, swapchain.to_unsafe, pointerof(count_2), nil), "vkGetSwapchainImagesKHR")
      loop do
        values_3 = Array(VK::Image).new(count_2.to_i) { VK::Image.new(0_u64) }
        code = VK.get_swapchain_images_khr(to_unsafe, swapchain.to_unsafe, pointerof(count_2), values_3.to_unsafe)
        if code == VK::INCOMPLETE
          Native.check(VK.get_swapchain_images_khr(to_unsafe, swapchain.to_unsafe, pointerof(count_2), nil), "vkGetSwapchainImagesKHR")
          next
        end
        Native.check(code, "vkGetSwapchainImagesKHR")
        values_3 = values_3.first(count_2.to_i)
        return values_3.map { |v| Image.new(v, swapchain) }
      end
    ensure
      Native.keep_alive({self, swapchain})
    end

    # vkInvalidateMappedMemoryRanges
    def invalidate_mapped_memory_ranges(memory_ranges : Array(MappedMemoryRange))
      native_memory_ranges = memory_ranges.map { |v| v.to_unsafe.value }
      code = VK.invalidate_mapped_memory_ranges(to_unsafe, memory_ranges.size.to_u32, native_memory_ranges.to_unsafe)
      Native.check(code, "vkInvalidateMappedMemoryRanges")
      nil
    ensure
      Native.keep_alive({self, memory_ranges, native_memory_ranges})
    end

    # vkMergePipelineCaches
    def merge_pipeline_caches(dst_cache : PipelineCache, src_caches : Array(PipelineCache))
      native_src_caches = src_caches.map { |v| v.to_unsafe }
      code = VK.merge_pipeline_caches(to_unsafe, dst_cache.to_unsafe, src_caches.size.to_u32, native_src_caches.to_unsafe)
      Native.check(code, "vkMergePipelineCaches")
      nil
    ensure
      Native.keep_alive({self, dst_cache, src_caches, native_src_caches})
    end

    # vkResetCommandPool
    def reset_command_pool(command_pool : CommandPool, flags : CommandPoolResetFlags)
      code = VK.reset_command_pool(to_unsafe, command_pool.to_unsafe, flags)
      Native.check(code, "vkResetCommandPool")
      nil
    ensure
      Native.keep_alive({self, command_pool, flags})
    end

    # vkResetDescriptorPool
    def reset_descriptor_pool(descriptor_pool : DescriptorPool, flags : DescriptorPoolResetFlags)
      code = VK.reset_descriptor_pool(to_unsafe, descriptor_pool.to_unsafe, flags)
      Native.check(code, "vkResetDescriptorPool")
      descriptor_pool.invalidate_children
      nil
    ensure
      Native.keep_alive({self, descriptor_pool, flags})
    end

    # vkResetEvent
    def reset_event(event : Event)
      code = VK.reset_event(to_unsafe, event.to_unsafe)
      Native.check(code, "vkResetEvent")
      nil
    ensure
      Native.keep_alive({self, event})
    end

    # vkResetFences
    def reset_fences(fences : Array(Fence))
      native_fences = fences.map { |v| v.to_unsafe }
      code = VK.reset_fences(to_unsafe, fences.size.to_u32, native_fences.to_unsafe)
      Native.check(code, "vkResetFences")
      nil
    ensure
      Native.keep_alive({self, fences, native_fences})
    end

    # vkResetQueryPool
    def reset_query_pool(query_pool : QueryPool, first_query : UInt32, query_count : UInt32)
      VK.reset_query_pool(to_unsafe, query_pool.to_unsafe, first_query, query_count)
      nil
    ensure
      Native.keep_alive({self, query_pool, first_query, query_count})
    end

    # vkSetEvent
    def set_event(event : Event)
      code = VK.set_event(to_unsafe, event.to_unsafe)
      Native.check(code, "vkSetEvent")
      nil
    ensure
      Native.keep_alive({self, event})
    end

    # vkSetPrivateData
    def set_private_data(object_type : ObjectType, object_handle : UInt64, private_data_slot : PrivateDataSlot, data : UInt64)
      code = VK.set_private_data(to_unsafe, object_type, object_handle, private_data_slot.to_unsafe, data)
      Native.check(code, "vkSetPrivateData")
      nil
    ensure
      Native.keep_alive({self, object_type, object_handle, private_data_slot, data})
    end

    # vkSignalSemaphore
    def signal_semaphore(signal_info : SemaphoreSignalInfo)
      code = VK.signal_semaphore(to_unsafe, signal_info.to_unsafe)
      Native.check(code, "vkSignalSemaphore")
      nil
    ensure
      Native.keep_alive({self, signal_info})
    end

    # vkTrimCommandPool
    def trim_command_pool(command_pool : CommandPool, flags : CommandPoolTrimFlags)
      VK.trim_command_pool(to_unsafe, command_pool.to_unsafe, flags)
      nil
    ensure
      Native.keep_alive({self, command_pool, flags})
    end

    # vkUpdateDescriptorSetWithTemplate
    def update_descriptor_set_with_template(descriptor_set : DescriptorSet, descriptor_update_template : DescriptorUpdateTemplate, data : Bytes)
      VK.update_descriptor_set_with_template(to_unsafe, descriptor_set.to_unsafe, descriptor_update_template.to_unsafe, data.to_unsafe)
      nil
    ensure
      Native.keep_alive({self, descriptor_set, descriptor_update_template, data})
    end

    # vkUpdateDescriptorSets
    def update_descriptor_sets(descriptor_writes : Array(WriteDescriptorSet), descriptor_copies : Array(CopyDescriptorSet))
      native_descriptor_writes = descriptor_writes.map { |v| v.to_unsafe.value }
      native_descriptor_copies = descriptor_copies.map { |v| v.to_unsafe.value }
      VK.update_descriptor_sets(to_unsafe, descriptor_writes.size.to_u32, native_descriptor_writes.to_unsafe, descriptor_copies.size.to_u32, native_descriptor_copies.to_unsafe)
      descriptor_writes.each { |write| write.dst_set.not_nil!.retain(write) }
      descriptor_copies.each { |copy| copy.dst_set.not_nil!.retain(copy.src_set) }
      nil
    ensure
      Native.keep_alive({self, descriptor_writes, descriptor_copies, native_descriptor_writes, native_descriptor_copies})
    end

    # vkWaitForFences
    def wait_for_fences(fences : Array(Fence), wait_all : Bool32, timeout : UInt64)
      native_fences = fences.map { |v| v.to_unsafe }
      code = VK.wait_for_fences(to_unsafe, fences.size.to_u32, native_fences.to_unsafe, wait_all, timeout)
      return WaitStatus::Timeout if code == VK::TIMEOUT
      return WaitStatus::NotReady if code == VK::NOT_READY
      Native.check(code, "vkWaitForFences")
      WaitStatus::Ready
    ensure
      Native.keep_alive({self, fences, wait_all, timeout, native_fences})
    end

    # vkWaitSemaphores
    def wait_semaphores(wait_info : SemaphoreWaitInfo, timeout : UInt64)
      code = VK.wait_semaphores(to_unsafe, wait_info.to_unsafe, timeout)
      return WaitStatus::Timeout if code == VK::TIMEOUT
      return WaitStatus::NotReady if code == VK::NOT_READY
      Native.check(code, "vkWaitSemaphores")
      WaitStatus::Ready
    ensure
      Native.keep_alive({self, wait_info, timeout})
    end
  end

  class Queue < Resource
    def initialize(@native : VK::Queue, owner : Resource? = nil, allocator : HostAllocator? = nil, *, owned : Bool = false)
      initialize_resource(owner, allocator, owned ? self.class.release_action(@native, owner, allocator) : nil)
    end

    def to_unsafe : VK::Queue
      ensure_alive!
      @native
    end

    # :nodoc:
    def self.release_action(native : VK::Queue, owner : Resource?, allocator : HostAllocator?) : Proc(Nil)?
      nil
    end

    # vkQueueBindSparse
    def bind_sparse(bind_info : Array(BindSparseInfo), fence : Fence? = nil)
      poll
      pending = prepare_submission(bind_info, fence)
      native_bind_info = bind_info.map { |v| v.to_unsafe.value }
      code = VK.queue_bind_sparse(to_unsafe, bind_info.size.to_u32, native_bind_info.to_unsafe, (fence ? fence.to_unsafe : pending.to_unsafe))
      Native.check(code, "vkQueueBindSparse")
      pending.submitted
      nil
    ensure
      pending.try { |value| value.finish unless value.submitted? }
      Native.keep_alive({self, bind_info, fence, native_bind_info})
    end

    # vkQueuePresentKHR
    def present_khr(present_info : PresentInfoKHR)
      poll
      code = VK.queue_present_khr(to_unsafe, present_info.to_unsafe)
      retain_presentation(present_info)
      present_info.read_results
      return code == VK::SUBOPTIMAL_KHR if code == VK::SUCCESS || code == VK::SUBOPTIMAL_KHR
      Native.check(code, "vkQueuePresentKHR")
      nil
    ensure
      Native.keep_alive({self, present_info})
    end

    # vkQueueSubmit
    def submit(submits : Array(SubmitInfo), fence : Fence? = nil)
      poll
      pending = prepare_submission(submits, fence)
      native_submits = submits.map { |v| v.to_unsafe.value }
      code = VK.queue_submit(to_unsafe, submits.size.to_u32, native_submits.to_unsafe, (fence ? fence.to_unsafe : pending.to_unsafe))
      Native.check(code, "vkQueueSubmit")
      pending.submitted
      nil
    ensure
      pending.try { |value| value.finish unless value.submitted? }
      Native.keep_alive({self, submits, fence, native_submits})
    end

    # vkQueueSubmit2
    def submit2(submits : Array(SubmitInfo2), fence : Fence? = nil)
      poll
      pending = prepare_submission(submits, fence)
      native_submits = submits.map { |v| v.to_unsafe.value }
      code = VK.queue_submit2(to_unsafe, submits.size.to_u32, native_submits.to_unsafe, (fence ? fence.to_unsafe : pending.to_unsafe))
      Native.check(code, "vkQueueSubmit2")
      pending.submitted
      nil
    ensure
      pending.try { |value| value.finish unless value.submitted? }
      Native.keep_alive({self, submits, fence, native_submits})
    end

    # vkQueueWaitIdle
    def wait_idle
      poll
      code = VK.queue_wait_idle(to_unsafe)
      Native.check(code, "vkQueueWaitIdle")
      completed!
      nil
    ensure
      Native.keep_alive({self})
    end
  end

  class Semaphore < Resource
    def initialize(@native : VK::Semaphore, owner : Resource? = nil, allocator : HostAllocator? = nil, *, owned : Bool = false)
      initialize_resource(owner, allocator, owned ? self.class.release_action(@native, owner, allocator) : nil)
    end

    def to_unsafe : VK::Semaphore
      ensure_alive!
      @native
    end

    # :nodoc:
    def self.release_action(native : VK::Semaphore, owner : Resource?, allocator : HostAllocator?) : Proc(Nil)?
      parent = owner.not_nil!.device_owner.to_unsafe
      -> { VK.destroy_semaphore(parent, native, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null)); nil }
    end
  end

  class CommandBuffer < Resource
    def initialize(@native : VK::CommandBuffer, owner : Resource? = nil, allocator : HostAllocator? = nil, *, owned : Bool = false)
      initialize_resource(owner, allocator, owned ? self.class.release_action(@native, owner, allocator) : nil)
    end

    def to_unsafe : VK::CommandBuffer
      ensure_alive!
      @native
    end

    # :nodoc:
    def self.release_action(native : VK::CommandBuffer, owner : Resource?, allocator : HostAllocator?) : Proc(Nil)?
      parent = owner.not_nil!.device_owner.to_unsafe
      pool = owner.not_nil!.as(CommandPool).to_unsafe
      -> { VK.free_command_buffers(parent, pool, 1_u32, pointerof(native)); nil }
    end

    # vkBeginCommandBuffer
    def begin_recording(begin_info : CommandBufferBeginInfo)
      code = VK.begin_command_buffer(to_unsafe, begin_info.to_unsafe)
      Native.check(code, "vkBeginCommandBuffer")
      clear_references
      retain(begin_info)
      nil
    ensure
      Native.keep_alive({self, begin_info})
    end

    # vkCmdBeginQuery
    def begin_query(query_pool : QueryPool, query : UInt32, flags : QueryControlFlags)
      retain(query_pool)
      retain(query)
      retain(flags)
      VK.cmd_begin_query(to_unsafe, query_pool.to_unsafe, query, flags)
      nil
    ensure
      Native.keep_alive({self, query_pool, query, flags})
    end

    # vkCmdBeginRenderPass
    def begin_render_pass(render_pass_begin : RenderPassBeginInfo, contents : SubpassContents)
      retain(render_pass_begin)
      retain(contents)
      VK.cmd_begin_render_pass(to_unsafe, render_pass_begin.to_unsafe, contents)
      nil
    ensure
      Native.keep_alive({self, render_pass_begin, contents})
    end

    # vkCmdBeginRenderPass2
    def begin_render_pass2(render_pass_begin : RenderPassBeginInfo, subpass_begin_info : SubpassBeginInfo)
      retain(render_pass_begin)
      retain(subpass_begin_info)
      VK.cmd_begin_render_pass2(to_unsafe, render_pass_begin.to_unsafe, subpass_begin_info.to_unsafe)
      nil
    ensure
      Native.keep_alive({self, render_pass_begin, subpass_begin_info})
    end

    # vkCmdBeginRendering
    def begin_rendering(rendering_info : RenderingInfo)
      retain(rendering_info)
      VK.cmd_begin_rendering(to_unsafe, rendering_info.to_unsafe)
      nil
    ensure
      Native.keep_alive({self, rendering_info})
    end

    # vkCmdBindDescriptorSets
    def bind_descriptor_sets(pipeline_bind_point : PipelineBindPoint, layout : PipelineLayout, first_set : UInt32, descriptor_sets : Array(DescriptorSet), dynamic_offsets : Array(UInt32))
      retain(pipeline_bind_point)
      retain(layout)
      retain(first_set)
      retain(descriptor_sets)
      retain(dynamic_offsets)
      native_descriptor_sets = descriptor_sets.map { |v| v.to_unsafe }
      native_dynamic_offsets = dynamic_offsets.map { |v| v }
      VK.cmd_bind_descriptor_sets(to_unsafe, pipeline_bind_point, layout.to_unsafe, first_set, descriptor_sets.size.to_u32, native_descriptor_sets.to_unsafe, dynamic_offsets.size.to_u32, native_dynamic_offsets.to_unsafe)
      nil
    ensure
      Native.keep_alive({self, pipeline_bind_point, layout, first_set, descriptor_sets, dynamic_offsets, native_descriptor_sets, native_dynamic_offsets})
    end

    # vkCmdBindIndexBuffer
    def bind_index_buffer(buffer : Buffer, offset : DeviceSize, index_type : IndexType)
      retain(buffer)
      retain(offset)
      retain(index_type)
      VK.cmd_bind_index_buffer(to_unsafe, buffer.to_unsafe, offset, index_type)
      nil
    ensure
      Native.keep_alive({self, buffer, offset, index_type})
    end

    # vkCmdBindPipeline
    def bind_pipeline(pipeline_bind_point : PipelineBindPoint, pipeline : Pipeline)
      retain(pipeline_bind_point)
      retain(pipeline)
      VK.cmd_bind_pipeline(to_unsafe, pipeline_bind_point, pipeline.to_unsafe)
      nil
    ensure
      Native.keep_alive({self, pipeline_bind_point, pipeline})
    end

    # vkCmdBindVertexBuffers
    def bind_vertex_buffers(first_binding : UInt32, buffers : Array(Buffer), offsets : Array(DeviceSize))
      retain(first_binding)
      retain(buffers)
      retain(offsets)
      native_buffers = buffers.map { |v| v.to_unsafe }
      native_offsets = offsets.map { |v| v }
      raise ArgumentError.new("vkCmdBindVertexBuffers: arrays sharing bindingCount must have matching lengths") unless [buffers.size, offsets.size].uniq.size == 1
      VK.cmd_bind_vertex_buffers(to_unsafe, first_binding, offsets.size.to_u32, native_buffers.to_unsafe, native_offsets.to_unsafe)
      nil
    ensure
      Native.keep_alive({self, first_binding, buffers, offsets, native_buffers, native_offsets})
    end

    # vkCmdBindVertexBuffers2
    def bind_vertex_buffers2(first_binding : UInt32, buffers : Array(Buffer), offsets : Array(DeviceSize), sizes : Array(DeviceSize), strides : Array(DeviceSize))
      retain(first_binding)
      retain(buffers)
      retain(offsets)
      retain(sizes)
      retain(strides)
      native_buffers = buffers.map { |v| v.to_unsafe }
      native_offsets = offsets.map { |v| v }
      native_sizes = sizes.map { |v| v }
      native_strides = strides.map { |v| v }
      raise ArgumentError.new("vkCmdBindVertexBuffers2: arrays sharing bindingCount must have matching lengths") unless [buffers.size, offsets.size, sizes.size, strides.size].uniq.size == 1
      VK.cmd_bind_vertex_buffers2(to_unsafe, first_binding, strides.size.to_u32, native_buffers.to_unsafe, native_offsets.to_unsafe, native_sizes.to_unsafe, native_strides.to_unsafe)
      nil
    ensure
      Native.keep_alive({self, first_binding, buffers, offsets, sizes, strides, native_buffers, native_offsets, native_sizes, native_strides})
    end

    # vkCmdBlitImage
    def blit_image(src_image : Image, src_image_layout : ImageLayout, dst_image : Image, dst_image_layout : ImageLayout, regions : Array(ImageBlit), filter : Filter)
      retain(src_image)
      retain(src_image_layout)
      retain(dst_image)
      retain(dst_image_layout)
      retain(regions)
      retain(filter)
      native_regions = regions.map { |v| v.to_unsafe.value }
      VK.cmd_blit_image(to_unsafe, src_image.to_unsafe, src_image_layout, dst_image.to_unsafe, dst_image_layout, regions.size.to_u32, native_regions.to_unsafe, filter)
      nil
    ensure
      Native.keep_alive({self, src_image, src_image_layout, dst_image, dst_image_layout, regions, filter, native_regions})
    end

    # vkCmdBlitImage2
    def blit_image2(blit_image_info : BlitImageInfo2)
      retain(blit_image_info)
      VK.cmd_blit_image2(to_unsafe, blit_image_info.to_unsafe)
      nil
    ensure
      Native.keep_alive({self, blit_image_info})
    end

    # vkCmdClearAttachments
    def clear_attachments(attachments : Array(ClearAttachment), rects : Array(ClearRect))
      retain(attachments)
      retain(rects)
      native_attachments = attachments.map { |v| v.to_unsafe.value }
      native_rects = rects.map { |v| v.to_unsafe.value }
      VK.cmd_clear_attachments(to_unsafe, attachments.size.to_u32, native_attachments.to_unsafe, rects.size.to_u32, native_rects.to_unsafe)
      nil
    ensure
      Native.keep_alive({self, attachments, rects, native_attachments, native_rects})
    end

    # vkCmdClearColorImage
    def clear_color_image(image : Image, image_layout : ImageLayout, color : ClearColorValue, ranges : Array(ImageSubresourceRange))
      retain(image)
      retain(image_layout)
      retain(color)
      retain(ranges)
      native_ranges = ranges.map { |v| v.to_unsafe.value }
      VK.cmd_clear_color_image(to_unsafe, image.to_unsafe, image_layout, color.to_unsafe, ranges.size.to_u32, native_ranges.to_unsafe)
      nil
    ensure
      Native.keep_alive({self, image, image_layout, color, ranges, native_ranges})
    end

    # vkCmdClearDepthStencilImage
    def clear_depth_stencil_image(image : Image, image_layout : ImageLayout, depth_stencil : ClearDepthStencilValue, ranges : Array(ImageSubresourceRange))
      retain(image)
      retain(image_layout)
      retain(depth_stencil)
      retain(ranges)
      native_ranges = ranges.map { |v| v.to_unsafe.value }
      VK.cmd_clear_depth_stencil_image(to_unsafe, image.to_unsafe, image_layout, depth_stencil.to_unsafe, ranges.size.to_u32, native_ranges.to_unsafe)
      nil
    ensure
      Native.keep_alive({self, image, image_layout, depth_stencil, ranges, native_ranges})
    end

    # vkCmdCopyBuffer
    def copy_buffer(src_buffer : Buffer, dst_buffer : Buffer, regions : Array(BufferCopy))
      retain(src_buffer)
      retain(dst_buffer)
      retain(regions)
      native_regions = regions.map { |v| v.to_unsafe.value }
      VK.cmd_copy_buffer(to_unsafe, src_buffer.to_unsafe, dst_buffer.to_unsafe, regions.size.to_u32, native_regions.to_unsafe)
      nil
    ensure
      Native.keep_alive({self, src_buffer, dst_buffer, regions, native_regions})
    end

    # vkCmdCopyBuffer2
    def copy_buffer2(copy_buffer_info : CopyBufferInfo2)
      retain(copy_buffer_info)
      VK.cmd_copy_buffer2(to_unsafe, copy_buffer_info.to_unsafe)
      nil
    ensure
      Native.keep_alive({self, copy_buffer_info})
    end

    # vkCmdCopyBufferToImage
    def copy_buffer_to_image(src_buffer : Buffer, dst_image : Image, dst_image_layout : ImageLayout, regions : Array(BufferImageCopy))
      retain(src_buffer)
      retain(dst_image)
      retain(dst_image_layout)
      retain(regions)
      native_regions = regions.map { |v| v.to_unsafe.value }
      VK.cmd_copy_buffer_to_image(to_unsafe, src_buffer.to_unsafe, dst_image.to_unsafe, dst_image_layout, regions.size.to_u32, native_regions.to_unsafe)
      nil
    ensure
      Native.keep_alive({self, src_buffer, dst_image, dst_image_layout, regions, native_regions})
    end

    # vkCmdCopyBufferToImage2
    def copy_buffer_to_image2(copy_buffer_to_image_info : CopyBufferToImageInfo2)
      retain(copy_buffer_to_image_info)
      VK.cmd_copy_buffer_to_image2(to_unsafe, copy_buffer_to_image_info.to_unsafe)
      nil
    ensure
      Native.keep_alive({self, copy_buffer_to_image_info})
    end

    # vkCmdCopyImage
    def copy_image(src_image : Image, src_image_layout : ImageLayout, dst_image : Image, dst_image_layout : ImageLayout, regions : Array(ImageCopy))
      retain(src_image)
      retain(src_image_layout)
      retain(dst_image)
      retain(dst_image_layout)
      retain(regions)
      native_regions = regions.map { |v| v.to_unsafe.value }
      VK.cmd_copy_image(to_unsafe, src_image.to_unsafe, src_image_layout, dst_image.to_unsafe, dst_image_layout, regions.size.to_u32, native_regions.to_unsafe)
      nil
    ensure
      Native.keep_alive({self, src_image, src_image_layout, dst_image, dst_image_layout, regions, native_regions})
    end

    # vkCmdCopyImage2
    def copy_image2(copy_image_info : CopyImageInfo2)
      retain(copy_image_info)
      VK.cmd_copy_image2(to_unsafe, copy_image_info.to_unsafe)
      nil
    ensure
      Native.keep_alive({self, copy_image_info})
    end

    # vkCmdCopyImageToBuffer
    def copy_image_to_buffer(src_image : Image, src_image_layout : ImageLayout, dst_buffer : Buffer, regions : Array(BufferImageCopy))
      retain(src_image)
      retain(src_image_layout)
      retain(dst_buffer)
      retain(regions)
      native_regions = regions.map { |v| v.to_unsafe.value }
      VK.cmd_copy_image_to_buffer(to_unsafe, src_image.to_unsafe, src_image_layout, dst_buffer.to_unsafe, regions.size.to_u32, native_regions.to_unsafe)
      nil
    ensure
      Native.keep_alive({self, src_image, src_image_layout, dst_buffer, regions, native_regions})
    end

    # vkCmdCopyImageToBuffer2
    def copy_image_to_buffer2(copy_image_to_buffer_info : CopyImageToBufferInfo2)
      retain(copy_image_to_buffer_info)
      VK.cmd_copy_image_to_buffer2(to_unsafe, copy_image_to_buffer_info.to_unsafe)
      nil
    ensure
      Native.keep_alive({self, copy_image_to_buffer_info})
    end

    # vkCmdCopyQueryPoolResults
    def copy_query_pool_results(query_pool : QueryPool, first_query : UInt32, query_count : UInt32, dst_buffer : Buffer, dst_offset : DeviceSize, stride : DeviceSize, flags : QueryResultFlags)
      retain(query_pool)
      retain(first_query)
      retain(query_count)
      retain(dst_buffer)
      retain(dst_offset)
      retain(stride)
      retain(flags)
      VK.cmd_copy_query_pool_results(to_unsafe, query_pool.to_unsafe, first_query, query_count, dst_buffer.to_unsafe, dst_offset, stride, flags)
      nil
    ensure
      Native.keep_alive({self, query_pool, first_query, query_count, dst_buffer, dst_offset, stride, flags})
    end

    # vkCmdDispatch
    def dispatch(group_count_x : UInt32, group_count_y : UInt32, group_count_z : UInt32)
      retain(group_count_x)
      retain(group_count_y)
      retain(group_count_z)
      VK.cmd_dispatch(to_unsafe, group_count_x, group_count_y, group_count_z)
      nil
    ensure
      Native.keep_alive({self, group_count_x, group_count_y, group_count_z})
    end

    # vkCmdDispatchBase
    def dispatch_base(base_group_x : UInt32, base_group_y : UInt32, base_group_z : UInt32, group_count_x : UInt32, group_count_y : UInt32, group_count_z : UInt32)
      retain(base_group_x)
      retain(base_group_y)
      retain(base_group_z)
      retain(group_count_x)
      retain(group_count_y)
      retain(group_count_z)
      VK.cmd_dispatch_base(to_unsafe, base_group_x, base_group_y, base_group_z, group_count_x, group_count_y, group_count_z)
      nil
    ensure
      Native.keep_alive({self, base_group_x, base_group_y, base_group_z, group_count_x, group_count_y, group_count_z})
    end

    # vkCmdDispatchIndirect
    def dispatch_indirect(buffer : Buffer, offset : DeviceSize)
      retain(buffer)
      retain(offset)
      VK.cmd_dispatch_indirect(to_unsafe, buffer.to_unsafe, offset)
      nil
    ensure
      Native.keep_alive({self, buffer, offset})
    end

    # vkCmdDraw
    def draw(vertex_count : UInt32, instance_count : UInt32, first_vertex : UInt32, first_instance : UInt32)
      retain(vertex_count)
      retain(instance_count)
      retain(first_vertex)
      retain(first_instance)
      VK.cmd_draw(to_unsafe, vertex_count, instance_count, first_vertex, first_instance)
      nil
    ensure
      Native.keep_alive({self, vertex_count, instance_count, first_vertex, first_instance})
    end

    # vkCmdDrawIndexed
    def draw_indexed(index_count : UInt32, instance_count : UInt32, first_index : UInt32, vertex_offset : Int32, first_instance : UInt32)
      retain(index_count)
      retain(instance_count)
      retain(first_index)
      retain(vertex_offset)
      retain(first_instance)
      VK.cmd_draw_indexed(to_unsafe, index_count, instance_count, first_index, vertex_offset, first_instance)
      nil
    ensure
      Native.keep_alive({self, index_count, instance_count, first_index, vertex_offset, first_instance})
    end

    # vkCmdDrawIndexedIndirect
    def draw_indexed_indirect(buffer : Buffer, offset : DeviceSize, draw_count : UInt32, stride : UInt32)
      retain(buffer)
      retain(offset)
      retain(draw_count)
      retain(stride)
      VK.cmd_draw_indexed_indirect(to_unsafe, buffer.to_unsafe, offset, draw_count, stride)
      nil
    ensure
      Native.keep_alive({self, buffer, offset, draw_count, stride})
    end

    # vkCmdDrawIndexedIndirectCount
    def draw_indexed_indirect_count(buffer : Buffer, offset : DeviceSize, count_buffer : Buffer, count_buffer_offset : DeviceSize, max_draw_count : UInt32, stride : UInt32)
      retain(buffer)
      retain(offset)
      retain(count_buffer)
      retain(count_buffer_offset)
      retain(max_draw_count)
      retain(stride)
      VK.cmd_draw_indexed_indirect_count(to_unsafe, buffer.to_unsafe, offset, count_buffer.to_unsafe, count_buffer_offset, max_draw_count, stride)
      nil
    ensure
      Native.keep_alive({self, buffer, offset, count_buffer, count_buffer_offset, max_draw_count, stride})
    end

    # vkCmdDrawIndirect
    def draw_indirect(buffer : Buffer, offset : DeviceSize, draw_count : UInt32, stride : UInt32)
      retain(buffer)
      retain(offset)
      retain(draw_count)
      retain(stride)
      VK.cmd_draw_indirect(to_unsafe, buffer.to_unsafe, offset, draw_count, stride)
      nil
    ensure
      Native.keep_alive({self, buffer, offset, draw_count, stride})
    end

    # vkCmdDrawIndirectCount
    def draw_indirect_count(buffer : Buffer, offset : DeviceSize, count_buffer : Buffer, count_buffer_offset : DeviceSize, max_draw_count : UInt32, stride : UInt32)
      retain(buffer)
      retain(offset)
      retain(count_buffer)
      retain(count_buffer_offset)
      retain(max_draw_count)
      retain(stride)
      VK.cmd_draw_indirect_count(to_unsafe, buffer.to_unsafe, offset, count_buffer.to_unsafe, count_buffer_offset, max_draw_count, stride)
      nil
    ensure
      Native.keep_alive({self, buffer, offset, count_buffer, count_buffer_offset, max_draw_count, stride})
    end

    # vkCmdEndQuery
    def end_query(query_pool : QueryPool, query : UInt32)
      retain(query_pool)
      retain(query)
      VK.cmd_end_query(to_unsafe, query_pool.to_unsafe, query)
      nil
    ensure
      Native.keep_alive({self, query_pool, query})
    end

    # vkCmdEndRenderPass
    def end_render_pass
      VK.cmd_end_render_pass(to_unsafe)
      nil
    ensure
      Native.keep_alive({self})
    end

    # vkCmdEndRenderPass2
    def end_render_pass2(subpass_end_info : SubpassEndInfo)
      retain(subpass_end_info)
      VK.cmd_end_render_pass2(to_unsafe, subpass_end_info.to_unsafe)
      nil
    ensure
      Native.keep_alive({self, subpass_end_info})
    end

    # vkCmdEndRendering
    def end_rendering
      VK.cmd_end_rendering(to_unsafe)
      nil
    ensure
      Native.keep_alive({self})
    end

    # vkCmdExecuteCommands
    def execute_commands(command_buffers : Array(CommandBuffer))
      retain(command_buffers)
      native_command_buffers = command_buffers.map { |v| v.to_unsafe }
      VK.cmd_execute_commands(to_unsafe, command_buffers.size.to_u32, native_command_buffers.to_unsafe)
      nil
    ensure
      Native.keep_alive({self, command_buffers, native_command_buffers})
    end

    # vkCmdFillBuffer
    def fill_buffer(dst_buffer : Buffer, dst_offset : DeviceSize, size : DeviceSize, data : UInt32)
      retain(dst_buffer)
      retain(dst_offset)
      retain(size)
      retain(data)
      VK.cmd_fill_buffer(to_unsafe, dst_buffer.to_unsafe, dst_offset, size, data)
      nil
    ensure
      Native.keep_alive({self, dst_buffer, dst_offset, size, data})
    end

    # vkCmdNextSubpass
    def next_subpass(contents : SubpassContents)
      retain(contents)
      VK.cmd_next_subpass(to_unsafe, contents)
      nil
    ensure
      Native.keep_alive({self, contents})
    end

    # vkCmdNextSubpass2
    def next_subpass2(subpass_begin_info : SubpassBeginInfo, subpass_end_info : SubpassEndInfo)
      retain(subpass_begin_info)
      retain(subpass_end_info)
      VK.cmd_next_subpass2(to_unsafe, subpass_begin_info.to_unsafe, subpass_end_info.to_unsafe)
      nil
    ensure
      Native.keep_alive({self, subpass_begin_info, subpass_end_info})
    end

    # vkCmdPipelineBarrier
    def pipeline_barrier(src_stage_mask : PipelineStageFlags, dst_stage_mask : PipelineStageFlags, dependency_flags : DependencyFlags, memory_barriers : Array(MemoryBarrier), buffer_memory_barriers : Array(BufferMemoryBarrier), image_memory_barriers : Array(ImageMemoryBarrier))
      retain(src_stage_mask)
      retain(dst_stage_mask)
      retain(dependency_flags)
      retain(memory_barriers)
      retain(buffer_memory_barriers)
      retain(image_memory_barriers)
      native_memory_barriers = memory_barriers.map { |v| v.to_unsafe.value }
      native_buffer_memory_barriers = buffer_memory_barriers.map { |v| v.to_unsafe.value }
      native_image_memory_barriers = image_memory_barriers.map { |v| v.to_unsafe.value }
      VK.cmd_pipeline_barrier(to_unsafe, src_stage_mask, dst_stage_mask, dependency_flags, memory_barriers.size.to_u32, native_memory_barriers.to_unsafe, buffer_memory_barriers.size.to_u32, native_buffer_memory_barriers.to_unsafe, image_memory_barriers.size.to_u32, native_image_memory_barriers.to_unsafe)
      nil
    ensure
      Native.keep_alive({self, src_stage_mask, dst_stage_mask, dependency_flags, memory_barriers, buffer_memory_barriers, image_memory_barriers, native_memory_barriers, native_buffer_memory_barriers, native_image_memory_barriers})
    end

    # vkCmdPipelineBarrier2
    def pipeline_barrier2(dependency_info : DependencyInfo)
      retain(dependency_info)
      VK.cmd_pipeline_barrier2(to_unsafe, dependency_info.to_unsafe)
      nil
    ensure
      Native.keep_alive({self, dependency_info})
    end

    # vkCmdPushConstants
    def push_constants(layout : PipelineLayout, stage_flags : ShaderStageFlags, offset : UInt32, values : Bytes)
      retain(layout)
      retain(stage_flags)
      retain(offset)
      retain(values)
      VK.cmd_push_constants(to_unsafe, layout.to_unsafe, stage_flags, offset, values.size.to_u32, values.to_unsafe)
      nil
    ensure
      Native.keep_alive({self, layout, stage_flags, offset, values})
    end

    # vkCmdResetEvent
    def reset_event(event : Event, stage_mask : PipelineStageFlags)
      retain(event)
      retain(stage_mask)
      VK.cmd_reset_event(to_unsafe, event.to_unsafe, stage_mask)
      nil
    ensure
      Native.keep_alive({self, event, stage_mask})
    end

    # vkCmdResetEvent2
    def reset_event2(event : Event, stage_mask : PipelineStageFlags2)
      retain(event)
      retain(stage_mask)
      VK.cmd_reset_event2(to_unsafe, event.to_unsafe, stage_mask)
      nil
    ensure
      Native.keep_alive({self, event, stage_mask})
    end

    # vkCmdResetQueryPool
    def reset_query_pool(query_pool : QueryPool, first_query : UInt32, query_count : UInt32)
      retain(query_pool)
      retain(first_query)
      retain(query_count)
      VK.cmd_reset_query_pool(to_unsafe, query_pool.to_unsafe, first_query, query_count)
      nil
    ensure
      Native.keep_alive({self, query_pool, first_query, query_count})
    end

    # vkCmdResolveImage
    def resolve_image(src_image : Image, src_image_layout : ImageLayout, dst_image : Image, dst_image_layout : ImageLayout, regions : Array(ImageResolve))
      retain(src_image)
      retain(src_image_layout)
      retain(dst_image)
      retain(dst_image_layout)
      retain(regions)
      native_regions = regions.map { |v| v.to_unsafe.value }
      VK.cmd_resolve_image(to_unsafe, src_image.to_unsafe, src_image_layout, dst_image.to_unsafe, dst_image_layout, regions.size.to_u32, native_regions.to_unsafe)
      nil
    ensure
      Native.keep_alive({self, src_image, src_image_layout, dst_image, dst_image_layout, regions, native_regions})
    end

    # vkCmdResolveImage2
    def resolve_image2(resolve_image_info : ResolveImageInfo2)
      retain(resolve_image_info)
      VK.cmd_resolve_image2(to_unsafe, resolve_image_info.to_unsafe)
      nil
    ensure
      Native.keep_alive({self, resolve_image_info})
    end

    # vkCmdSetBlendConstants
    def set_blend_constants(blend_constants : StaticArray(Float32, 4))
      retain(blend_constants)
      native_blend_constants = blend_constants.map { |v| v }
      VK.cmd_set_blend_constants(to_unsafe, native_blend_constants.to_unsafe)
      nil
    ensure
      Native.keep_alive({self, blend_constants, native_blend_constants})
    end

    # vkCmdSetCullMode
    def set_cull_mode(cull_mode : CullModeFlags)
      retain(cull_mode)
      VK.cmd_set_cull_mode(to_unsafe, cull_mode)
      nil
    ensure
      Native.keep_alive({self, cull_mode})
    end

    # vkCmdSetDepthBias
    def set_depth_bias(depth_bias_constant_factor : Float32, depth_bias_clamp : Float32, depth_bias_slope_factor : Float32)
      retain(depth_bias_constant_factor)
      retain(depth_bias_clamp)
      retain(depth_bias_slope_factor)
      VK.cmd_set_depth_bias(to_unsafe, depth_bias_constant_factor, depth_bias_clamp, depth_bias_slope_factor)
      nil
    ensure
      Native.keep_alive({self, depth_bias_constant_factor, depth_bias_clamp, depth_bias_slope_factor})
    end

    # vkCmdSetDepthBiasEnable
    def set_depth_bias_enable(depth_bias_enable : Bool32)
      retain(depth_bias_enable)
      VK.cmd_set_depth_bias_enable(to_unsafe, depth_bias_enable)
      nil
    ensure
      Native.keep_alive({self, depth_bias_enable})
    end

    # vkCmdSetDepthBounds
    def set_depth_bounds(min_depth_bounds : Float32, max_depth_bounds : Float32)
      retain(min_depth_bounds)
      retain(max_depth_bounds)
      VK.cmd_set_depth_bounds(to_unsafe, min_depth_bounds, max_depth_bounds)
      nil
    ensure
      Native.keep_alive({self, min_depth_bounds, max_depth_bounds})
    end

    # vkCmdSetDepthBoundsTestEnable
    def set_depth_bounds_test_enable(depth_bounds_test_enable : Bool32)
      retain(depth_bounds_test_enable)
      VK.cmd_set_depth_bounds_test_enable(to_unsafe, depth_bounds_test_enable)
      nil
    ensure
      Native.keep_alive({self, depth_bounds_test_enable})
    end

    # vkCmdSetDepthCompareOp
    def set_depth_compare_op(depth_compare_op : CompareOp)
      retain(depth_compare_op)
      VK.cmd_set_depth_compare_op(to_unsafe, depth_compare_op)
      nil
    ensure
      Native.keep_alive({self, depth_compare_op})
    end

    # vkCmdSetDepthTestEnable
    def set_depth_test_enable(depth_test_enable : Bool32)
      retain(depth_test_enable)
      VK.cmd_set_depth_test_enable(to_unsafe, depth_test_enable)
      nil
    ensure
      Native.keep_alive({self, depth_test_enable})
    end

    # vkCmdSetDepthWriteEnable
    def set_depth_write_enable(depth_write_enable : Bool32)
      retain(depth_write_enable)
      VK.cmd_set_depth_write_enable(to_unsafe, depth_write_enable)
      nil
    ensure
      Native.keep_alive({self, depth_write_enable})
    end

    # vkCmdSetDeviceMask
    def set_device_mask(device_mask : UInt32)
      retain(device_mask)
      VK.cmd_set_device_mask(to_unsafe, device_mask)
      nil
    ensure
      Native.keep_alive({self, device_mask})
    end

    # vkCmdSetEvent
    def set_event(event : Event, stage_mask : PipelineStageFlags)
      retain(event)
      retain(stage_mask)
      VK.cmd_set_event(to_unsafe, event.to_unsafe, stage_mask)
      nil
    ensure
      Native.keep_alive({self, event, stage_mask})
    end

    # vkCmdSetEvent2
    def set_event2(event : Event, dependency_info : DependencyInfo)
      retain(event)
      retain(dependency_info)
      VK.cmd_set_event2(to_unsafe, event.to_unsafe, dependency_info.to_unsafe)
      nil
    ensure
      Native.keep_alive({self, event, dependency_info})
    end

    # vkCmdSetFrontFace
    def set_front_face(front_face : FrontFace)
      retain(front_face)
      VK.cmd_set_front_face(to_unsafe, front_face)
      nil
    ensure
      Native.keep_alive({self, front_face})
    end

    # vkCmdSetLineWidth
    def set_line_width(line_width : Float32)
      retain(line_width)
      VK.cmd_set_line_width(to_unsafe, line_width)
      nil
    ensure
      Native.keep_alive({self, line_width})
    end

    # vkCmdSetPrimitiveRestartEnable
    def set_primitive_restart_enable(primitive_restart_enable : Bool32)
      retain(primitive_restart_enable)
      VK.cmd_set_primitive_restart_enable(to_unsafe, primitive_restart_enable)
      nil
    ensure
      Native.keep_alive({self, primitive_restart_enable})
    end

    # vkCmdSetPrimitiveTopology
    def set_primitive_topology(primitive_topology : PrimitiveTopology)
      retain(primitive_topology)
      VK.cmd_set_primitive_topology(to_unsafe, primitive_topology)
      nil
    ensure
      Native.keep_alive({self, primitive_topology})
    end

    # vkCmdSetRasterizerDiscardEnable
    def set_rasterizer_discard_enable(rasterizer_discard_enable : Bool32)
      retain(rasterizer_discard_enable)
      VK.cmd_set_rasterizer_discard_enable(to_unsafe, rasterizer_discard_enable)
      nil
    ensure
      Native.keep_alive({self, rasterizer_discard_enable})
    end

    # vkCmdSetScissor
    def set_scissor(first_scissor : UInt32, scissors : Array(Rect2D))
      retain(first_scissor)
      retain(scissors)
      native_scissors = scissors.map { |v| v.to_unsafe.value }
      VK.cmd_set_scissor(to_unsafe, first_scissor, scissors.size.to_u32, native_scissors.to_unsafe)
      nil
    ensure
      Native.keep_alive({self, first_scissor, scissors, native_scissors})
    end

    # vkCmdSetScissorWithCount
    def set_scissor_with_count(scissors : Array(Rect2D))
      retain(scissors)
      native_scissors = scissors.map { |v| v.to_unsafe.value }
      VK.cmd_set_scissor_with_count(to_unsafe, scissors.size.to_u32, native_scissors.to_unsafe)
      nil
    ensure
      Native.keep_alive({self, scissors, native_scissors})
    end

    # vkCmdSetStencilCompareMask
    def set_stencil_compare_mask(face_mask : StencilFaceFlags, compare_mask : UInt32)
      retain(face_mask)
      retain(compare_mask)
      VK.cmd_set_stencil_compare_mask(to_unsafe, face_mask, compare_mask)
      nil
    ensure
      Native.keep_alive({self, face_mask, compare_mask})
    end

    # vkCmdSetStencilOp
    def set_stencil_op(face_mask : StencilFaceFlags, fail_op : StencilOp, pass_op : StencilOp, depth_fail_op : StencilOp, compare_op : CompareOp)
      retain(face_mask)
      retain(fail_op)
      retain(pass_op)
      retain(depth_fail_op)
      retain(compare_op)
      VK.cmd_set_stencil_op(to_unsafe, face_mask, fail_op, pass_op, depth_fail_op, compare_op)
      nil
    ensure
      Native.keep_alive({self, face_mask, fail_op, pass_op, depth_fail_op, compare_op})
    end

    # vkCmdSetStencilReference
    def set_stencil_reference(face_mask : StencilFaceFlags, reference : UInt32)
      retain(face_mask)
      retain(reference)
      VK.cmd_set_stencil_reference(to_unsafe, face_mask, reference)
      nil
    ensure
      Native.keep_alive({self, face_mask, reference})
    end

    # vkCmdSetStencilTestEnable
    def set_stencil_test_enable(stencil_test_enable : Bool32)
      retain(stencil_test_enable)
      VK.cmd_set_stencil_test_enable(to_unsafe, stencil_test_enable)
      nil
    ensure
      Native.keep_alive({self, stencil_test_enable})
    end

    # vkCmdSetStencilWriteMask
    def set_stencil_write_mask(face_mask : StencilFaceFlags, write_mask : UInt32)
      retain(face_mask)
      retain(write_mask)
      VK.cmd_set_stencil_write_mask(to_unsafe, face_mask, write_mask)
      nil
    ensure
      Native.keep_alive({self, face_mask, write_mask})
    end

    # vkCmdSetViewport
    def set_viewport(first_viewport : UInt32, viewports : Array(Viewport))
      retain(first_viewport)
      retain(viewports)
      native_viewports = viewports.map { |v| v.to_unsafe.value }
      VK.cmd_set_viewport(to_unsafe, first_viewport, viewports.size.to_u32, native_viewports.to_unsafe)
      nil
    ensure
      Native.keep_alive({self, first_viewport, viewports, native_viewports})
    end

    # vkCmdSetViewportWithCount
    def set_viewport_with_count(viewports : Array(Viewport))
      retain(viewports)
      native_viewports = viewports.map { |v| v.to_unsafe.value }
      VK.cmd_set_viewport_with_count(to_unsafe, viewports.size.to_u32, native_viewports.to_unsafe)
      nil
    ensure
      Native.keep_alive({self, viewports, native_viewports})
    end

    # vkCmdUpdateBuffer
    def update_buffer(dst_buffer : Buffer, dst_offset : DeviceSize, data : Bytes)
      retain(dst_buffer)
      retain(dst_offset)
      retain(data)
      VK.cmd_update_buffer(to_unsafe, dst_buffer.to_unsafe, dst_offset, data.size.to_u32, data.to_unsafe)
      nil
    ensure
      Native.keep_alive({self, dst_buffer, dst_offset, data})
    end

    # vkCmdWaitEvents
    def wait_events(events : Array(Event), src_stage_mask : PipelineStageFlags, dst_stage_mask : PipelineStageFlags, memory_barriers : Array(MemoryBarrier), buffer_memory_barriers : Array(BufferMemoryBarrier), image_memory_barriers : Array(ImageMemoryBarrier))
      retain(events)
      retain(src_stage_mask)
      retain(dst_stage_mask)
      retain(memory_barriers)
      retain(buffer_memory_barriers)
      retain(image_memory_barriers)
      native_events = events.map { |v| v.to_unsafe }
      native_memory_barriers = memory_barriers.map { |v| v.to_unsafe.value }
      native_buffer_memory_barriers = buffer_memory_barriers.map { |v| v.to_unsafe.value }
      native_image_memory_barriers = image_memory_barriers.map { |v| v.to_unsafe.value }
      VK.cmd_wait_events(to_unsafe, events.size.to_u32, native_events.to_unsafe, src_stage_mask, dst_stage_mask, memory_barriers.size.to_u32, native_memory_barriers.to_unsafe, buffer_memory_barriers.size.to_u32, native_buffer_memory_barriers.to_unsafe, image_memory_barriers.size.to_u32, native_image_memory_barriers.to_unsafe)
      nil
    ensure
      Native.keep_alive({self, events, src_stage_mask, dst_stage_mask, memory_barriers, buffer_memory_barriers, image_memory_barriers, native_events, native_memory_barriers, native_buffer_memory_barriers, native_image_memory_barriers})
    end

    # vkCmdWaitEvents2
    def wait_events2(events : Array(Event), dependency_infos : Array(DependencyInfo))
      retain(events)
      retain(dependency_infos)
      native_events = events.map { |v| v.to_unsafe }
      native_dependency_infos = dependency_infos.map { |v| v.to_unsafe.value }
      raise ArgumentError.new("vkCmdWaitEvents2: arrays sharing eventCount must have matching lengths") unless [events.size, dependency_infos.size].uniq.size == 1
      VK.cmd_wait_events2(to_unsafe, dependency_infos.size.to_u32, native_events.to_unsafe, native_dependency_infos.to_unsafe)
      nil
    ensure
      Native.keep_alive({self, events, dependency_infos, native_events, native_dependency_infos})
    end

    # vkCmdWriteTimestamp
    def write_timestamp(pipeline_stage : PipelineStageFlagBits, query_pool : QueryPool, query : UInt32)
      retain(pipeline_stage)
      retain(query_pool)
      retain(query)
      VK.cmd_write_timestamp(to_unsafe, pipeline_stage, query_pool.to_unsafe, query)
      nil
    ensure
      Native.keep_alive({self, pipeline_stage, query_pool, query})
    end

    # vkCmdWriteTimestamp2
    def write_timestamp2(stage : PipelineStageFlags2, query_pool : QueryPool, query : UInt32)
      retain(stage)
      retain(query_pool)
      retain(query)
      VK.cmd_write_timestamp2(to_unsafe, stage, query_pool.to_unsafe, query)
      nil
    ensure
      Native.keep_alive({self, stage, query_pool, query})
    end

    # vkEndCommandBuffer
    def end_recording
      code = VK.end_command_buffer(to_unsafe)
      Native.check(code, "vkEndCommandBuffer")
      nil
    ensure
      Native.keep_alive({self})
    end

    # vkResetCommandBuffer
    def reset(flags : CommandBufferResetFlags)
      code = VK.reset_command_buffer(to_unsafe, flags)
      Native.check(code, "vkResetCommandBuffer")
      clear_references
      nil
    ensure
      Native.keep_alive({self, flags})
    end
  end

  class Fence < Resource
    def initialize(@native : VK::Fence, owner : Resource? = nil, allocator : HostAllocator? = nil, *, owned : Bool = false)
      initialize_resource(owner, allocator, owned ? self.class.release_action(@native, owner, allocator) : nil)
    end

    def to_unsafe : VK::Fence
      ensure_alive!
      @native
    end

    # :nodoc:
    def self.release_action(native : VK::Fence, owner : Resource?, allocator : HostAllocator?) : Proc(Nil)?
      parent = owner.not_nil!.device_owner.to_unsafe
      -> { VK.destroy_fence(parent, native, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null)); nil }
    end
  end

  class DeviceMemory < Resource
    def initialize(@native : VK::DeviceMemory, owner : Resource? = nil, allocator : HostAllocator? = nil, *, owned : Bool = false)
      initialize_resource(owner, allocator, owned ? self.class.release_action(@native, owner, allocator) : nil)
    end

    def to_unsafe : VK::DeviceMemory
      ensure_alive!
      @native
    end

    # :nodoc:
    def self.release_action(native : VK::DeviceMemory, owner : Resource?, allocator : HostAllocator?) : Proc(Nil)?
      parent = owner.not_nil!.device_owner.to_unsafe
      -> { VK.free_memory(parent, native, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null)); nil }
    end
  end

  class Event < Resource
    def initialize(@native : VK::Event, owner : Resource? = nil, allocator : HostAllocator? = nil, *, owned : Bool = false)
      initialize_resource(owner, allocator, owned ? self.class.release_action(@native, owner, allocator) : nil)
    end

    def to_unsafe : VK::Event
      ensure_alive!
      @native
    end

    # :nodoc:
    def self.release_action(native : VK::Event, owner : Resource?, allocator : HostAllocator?) : Proc(Nil)?
      parent = owner.not_nil!.device_owner.to_unsafe
      -> { VK.destroy_event(parent, native, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null)); nil }
    end
  end

  class QueryPool < Resource
    def initialize(@native : VK::QueryPool, owner : Resource? = nil, allocator : HostAllocator? = nil, *, owned : Bool = false)
      initialize_resource(owner, allocator, owned ? self.class.release_action(@native, owner, allocator) : nil)
    end

    def to_unsafe : VK::QueryPool
      ensure_alive!
      @native
    end

    # :nodoc:
    def self.release_action(native : VK::QueryPool, owner : Resource?, allocator : HostAllocator?) : Proc(Nil)?
      parent = owner.not_nil!.device_owner.to_unsafe
      -> { VK.destroy_query_pool(parent, native, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null)); nil }
    end
  end

  class BufferView < Resource
    def initialize(@native : VK::BufferView, owner : Resource? = nil, allocator : HostAllocator? = nil, *, owned : Bool = false)
      initialize_resource(owner, allocator, owned ? self.class.release_action(@native, owner, allocator) : nil)
    end

    def to_unsafe : VK::BufferView
      ensure_alive!
      @native
    end

    # :nodoc:
    def self.release_action(native : VK::BufferView, owner : Resource?, allocator : HostAllocator?) : Proc(Nil)?
      parent = owner.not_nil!.device_owner.to_unsafe
      -> { VK.destroy_buffer_view(parent, native, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null)); nil }
    end
  end

  class ImageView < Resource
    def initialize(@native : VK::ImageView, owner : Resource? = nil, allocator : HostAllocator? = nil, *, owned : Bool = false)
      initialize_resource(owner, allocator, owned ? self.class.release_action(@native, owner, allocator) : nil)
    end

    def to_unsafe : VK::ImageView
      ensure_alive!
      @native
    end

    # :nodoc:
    def self.release_action(native : VK::ImageView, owner : Resource?, allocator : HostAllocator?) : Proc(Nil)?
      parent = owner.not_nil!.device_owner.to_unsafe
      -> { VK.destroy_image_view(parent, native, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null)); nil }
    end
  end

  class ShaderModule < Resource
    def initialize(@native : VK::ShaderModule, owner : Resource? = nil, allocator : HostAllocator? = nil, *, owned : Bool = false)
      initialize_resource(owner, allocator, owned ? self.class.release_action(@native, owner, allocator) : nil)
    end

    def to_unsafe : VK::ShaderModule
      ensure_alive!
      @native
    end

    # :nodoc:
    def self.release_action(native : VK::ShaderModule, owner : Resource?, allocator : HostAllocator?) : Proc(Nil)?
      parent = owner.not_nil!.device_owner.to_unsafe
      -> { VK.destroy_shader_module(parent, native, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null)); nil }
    end
  end

  class PipelineCache < Resource
    def initialize(@native : VK::PipelineCache, owner : Resource? = nil, allocator : HostAllocator? = nil, *, owned : Bool = false)
      initialize_resource(owner, allocator, owned ? self.class.release_action(@native, owner, allocator) : nil)
    end

    def to_unsafe : VK::PipelineCache
      ensure_alive!
      @native
    end

    # :nodoc:
    def self.release_action(native : VK::PipelineCache, owner : Resource?, allocator : HostAllocator?) : Proc(Nil)?
      parent = owner.not_nil!.device_owner.to_unsafe
      -> { VK.destroy_pipeline_cache(parent, native, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null)); nil }
    end
  end

  class PipelineLayout < Resource
    def initialize(@native : VK::PipelineLayout, owner : Resource? = nil, allocator : HostAllocator? = nil, *, owned : Bool = false)
      initialize_resource(owner, allocator, owned ? self.class.release_action(@native, owner, allocator) : nil)
    end

    def to_unsafe : VK::PipelineLayout
      ensure_alive!
      @native
    end

    # :nodoc:
    def self.release_action(native : VK::PipelineLayout, owner : Resource?, allocator : HostAllocator?) : Proc(Nil)?
      parent = owner.not_nil!.device_owner.to_unsafe
      -> { VK.destroy_pipeline_layout(parent, native, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null)); nil }
    end
  end

  class Pipeline < Resource
    def initialize(@native : VK::Pipeline, owner : Resource? = nil, allocator : HostAllocator? = nil, *, owned : Bool = false)
      initialize_resource(owner, allocator, owned ? self.class.release_action(@native, owner, allocator) : nil)
    end

    def to_unsafe : VK::Pipeline
      ensure_alive!
      @native
    end

    # :nodoc:
    def self.release_action(native : VK::Pipeline, owner : Resource?, allocator : HostAllocator?) : Proc(Nil)?
      parent = owner.not_nil!.device_owner.to_unsafe
      -> { VK.destroy_pipeline(parent, native, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null)); nil }
    end
  end

  class RenderPass < Resource
    def initialize(@native : VK::RenderPass, owner : Resource? = nil, allocator : HostAllocator? = nil, *, owned : Bool = false)
      initialize_resource(owner, allocator, owned ? self.class.release_action(@native, owner, allocator) : nil)
    end

    def to_unsafe : VK::RenderPass
      ensure_alive!
      @native
    end

    # :nodoc:
    def self.release_action(native : VK::RenderPass, owner : Resource?, allocator : HostAllocator?) : Proc(Nil)?
      parent = owner.not_nil!.device_owner.to_unsafe
      -> { VK.destroy_render_pass(parent, native, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null)); nil }
    end
  end

  class DescriptorSetLayout < Resource
    def initialize(@native : VK::DescriptorSetLayout, owner : Resource? = nil, allocator : HostAllocator? = nil, *, owned : Bool = false)
      initialize_resource(owner, allocator, owned ? self.class.release_action(@native, owner, allocator) : nil)
    end

    def to_unsafe : VK::DescriptorSetLayout
      ensure_alive!
      @native
    end

    # :nodoc:
    def self.release_action(native : VK::DescriptorSetLayout, owner : Resource?, allocator : HostAllocator?) : Proc(Nil)?
      parent = owner.not_nil!.device_owner.to_unsafe
      -> { VK.destroy_descriptor_set_layout(parent, native, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null)); nil }
    end
  end

  class Sampler < Resource
    def initialize(@native : VK::Sampler, owner : Resource? = nil, allocator : HostAllocator? = nil, *, owned : Bool = false)
      initialize_resource(owner, allocator, owned ? self.class.release_action(@native, owner, allocator) : nil)
    end

    def to_unsafe : VK::Sampler
      ensure_alive!
      @native
    end

    # :nodoc:
    def self.release_action(native : VK::Sampler, owner : Resource?, allocator : HostAllocator?) : Proc(Nil)?
      parent = owner.not_nil!.device_owner.to_unsafe
      -> { VK.destroy_sampler(parent, native, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null)); nil }
    end
  end

  class DescriptorSet < Resource
    def initialize(@native : VK::DescriptorSet, owner : Resource? = nil, allocator : HostAllocator? = nil, *, owned : Bool = false)
      initialize_resource(owner, allocator, owned ? self.class.release_action(@native, owner, allocator) : nil)
    end

    def to_unsafe : VK::DescriptorSet
      ensure_alive!
      @native
    end

    # :nodoc:
    def self.release_action(native : VK::DescriptorSet, owner : Resource?, allocator : HostAllocator?) : Proc(Nil)?
      return nil unless owner.not_nil!.as(DescriptorPool).individual_free?
      parent = owner.not_nil!.device_owner.to_unsafe
      pool = owner.not_nil!.as(DescriptorPool).to_unsafe
      -> { Native.check(VK.free_descriptor_sets(parent, pool, 1_u32, pointerof(native)), "vkFreeDescriptorSets"); nil }
    end
  end

  class DescriptorPool < Resource
    def initialize(@native : VK::DescriptorPool, owner : Resource? = nil, allocator : HostAllocator? = nil, *, owned : Bool = false)
      initialize_resource(owner, allocator, owned ? self.class.release_action(@native, owner, allocator) : nil)
    end

    def to_unsafe : VK::DescriptorPool
      ensure_alive!
      @native
    end

    # :nodoc:
    def self.release_action(native : VK::DescriptorPool, owner : Resource?, allocator : HostAllocator?) : Proc(Nil)?
      parent = owner.not_nil!.device_owner.to_unsafe
      -> { VK.destroy_descriptor_pool(parent, native, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null)); nil }
    end

    # :nodoc:
    property? individual_free = false
  end

  class Framebuffer < Resource
    def initialize(@native : VK::Framebuffer, owner : Resource? = nil, allocator : HostAllocator? = nil, *, owned : Bool = false)
      initialize_resource(owner, allocator, owned ? self.class.release_action(@native, owner, allocator) : nil)
    end

    def to_unsafe : VK::Framebuffer
      ensure_alive!
      @native
    end

    # :nodoc:
    def self.release_action(native : VK::Framebuffer, owner : Resource?, allocator : HostAllocator?) : Proc(Nil)?
      parent = owner.not_nil!.device_owner.to_unsafe
      -> { VK.destroy_framebuffer(parent, native, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null)); nil }
    end
  end

  class CommandPool < Resource
    def initialize(@native : VK::CommandPool, owner : Resource? = nil, allocator : HostAllocator? = nil, *, owned : Bool = false)
      initialize_resource(owner, allocator, owned ? self.class.release_action(@native, owner, allocator) : nil)
    end

    def to_unsafe : VK::CommandPool
      ensure_alive!
      @native
    end

    # :nodoc:
    def self.release_action(native : VK::CommandPool, owner : Resource?, allocator : HostAllocator?) : Proc(Nil)?
      parent = owner.not_nil!.device_owner.to_unsafe
      -> { VK.destroy_command_pool(parent, native, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null)); nil }
    end
  end

  class SamplerYcbcrConversion < Resource
    def initialize(@native : VK::SamplerYcbcrConversion, owner : Resource? = nil, allocator : HostAllocator? = nil, *, owned : Bool = false)
      initialize_resource(owner, allocator, owned ? self.class.release_action(@native, owner, allocator) : nil)
    end

    def to_unsafe : VK::SamplerYcbcrConversion
      ensure_alive!
      @native
    end

    # :nodoc:
    def self.release_action(native : VK::SamplerYcbcrConversion, owner : Resource?, allocator : HostAllocator?) : Proc(Nil)?
      parent = owner.not_nil!.device_owner.to_unsafe
      -> { VK.destroy_sampler_ycbcr_conversion(parent, native, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null)); nil }
    end
  end

  class DescriptorUpdateTemplate < Resource
    def initialize(@native : VK::DescriptorUpdateTemplate, owner : Resource? = nil, allocator : HostAllocator? = nil, *, owned : Bool = false)
      initialize_resource(owner, allocator, owned ? self.class.release_action(@native, owner, allocator) : nil)
    end

    def to_unsafe : VK::DescriptorUpdateTemplate
      ensure_alive!
      @native
    end

    # :nodoc:
    def self.release_action(native : VK::DescriptorUpdateTemplate, owner : Resource?, allocator : HostAllocator?) : Proc(Nil)?
      parent = owner.not_nil!.device_owner.to_unsafe
      -> { VK.destroy_descriptor_update_template(parent, native, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null)); nil }
    end
  end

  class PrivateDataSlot < Resource
    def initialize(@native : VK::PrivateDataSlot, owner : Resource? = nil, allocator : HostAllocator? = nil, *, owned : Bool = false)
      initialize_resource(owner, allocator, owned ? self.class.release_action(@native, owner, allocator) : nil)
    end

    def to_unsafe : VK::PrivateDataSlot
      ensure_alive!
      @native
    end

    # :nodoc:
    def self.release_action(native : VK::PrivateDataSlot, owner : Resource?, allocator : HostAllocator?) : Proc(Nil)?
      parent = owner.not_nil!.device_owner.to_unsafe
      -> { VK.destroy_private_data_slot(parent, native, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null)); nil }
    end
  end

  class SurfaceKHR < Resource
    def initialize(@native : VK::SurfaceKHR, owner : Resource? = nil, allocator : HostAllocator? = nil, *, owned : Bool = false)
      initialize_resource(owner, allocator, owned ? self.class.release_action(@native, owner, allocator) : nil)
    end

    def to_unsafe : VK::SurfaceKHR
      ensure_alive!
      @native
    end

    # :nodoc:
    def self.release_action(native : VK::SurfaceKHR, owner : Resource?, allocator : HostAllocator?) : Proc(Nil)?
      parent = owner.not_nil!.as(Instance).to_unsafe
      -> { VK.destroy_surface_khr(parent, native, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null)); nil }
    end
  end

  class SwapchainKHR < Resource
    def initialize(@native : VK::SwapchainKHR, owner : Resource? = nil, allocator : HostAllocator? = nil, *, owned : Bool = false)
      initialize_resource(owner, allocator, owned ? self.class.release_action(@native, owner, allocator) : nil)
    end

    def to_unsafe : VK::SwapchainKHR
      ensure_alive!
      @native
    end

    # :nodoc:
    def self.release_action(native : VK::SwapchainKHR, owner : Resource?, allocator : HostAllocator?) : Proc(Nil)?
      parent = owner.not_nil!.device_owner.to_unsafe
      -> { VK.destroy_swapchain_khr(parent, native, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null)); nil }
    end
  end

  # vkCreateInstance
  def self.create_instance(create_info : InstanceCreateInfo, allocator : HostAllocator? = nil)
    code = VK.create_instance(create_info.to_unsafe, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null), out output_2)
    Native.check(code, "vkCreateInstance")
    Instance.new(output_2, nil, allocator, owned: true).tap { |resource| resource.retain(create_info) }
  ensure
    Native.keep_alive({create_info, allocator})
  end

  # vkEnumerateInstanceExtensionProperties
  def self.enumerate_instance_extension_properties(layer_name : String? = nil)
    count_1 = UInt32.new(0)
    Native.check(VK.enumerate_instance_extension_properties((layer_name ? layer_name.to_unsafe : Pointer(UInt8).null), pointerof(count_1), nil), "vkEnumerateInstanceExtensionProperties")
    loop do
      values_2 = Array(VK::ExtensionProperties).new(count_1.to_i) { ExtensionProperties.new.to_unsafe.value }
      code = VK.enumerate_instance_extension_properties((layer_name ? layer_name.to_unsafe : Pointer(UInt8).null), pointerof(count_1), values_2.to_unsafe)
      if code == VK::INCOMPLETE
        Native.check(VK.enumerate_instance_extension_properties((layer_name ? layer_name.to_unsafe : Pointer(UInt8).null), pointerof(count_1), nil), "vkEnumerateInstanceExtensionProperties")
        next
      end
      Native.check(code, "vkEnumerateInstanceExtensionProperties")
      values_2 = values_2.first(count_1.to_i)
      return values_2.map { |v| ExtensionProperties.new(v, nil) }
    end
  ensure
    Native.keep_alive({layer_name})
  end

  # vkEnumerateInstanceLayerProperties
  def self.enumerate_instance_layer_properties
    count_0 = UInt32.new(0)
    Native.check(VK.enumerate_instance_layer_properties(pointerof(count_0), nil), "vkEnumerateInstanceLayerProperties")
    loop do
      values_1 = Array(VK::LayerProperties).new(count_0.to_i) { LayerProperties.new.to_unsafe.value }
      code = VK.enumerate_instance_layer_properties(pointerof(count_0), values_1.to_unsafe)
      if code == VK::INCOMPLETE
        Native.check(VK.enumerate_instance_layer_properties(pointerof(count_0), nil), "vkEnumerateInstanceLayerProperties")
        next
      end
      Native.check(code, "vkEnumerateInstanceLayerProperties")
      values_1 = values_1.first(count_0.to_i)
      return values_1.map { |v| LayerProperties.new(v, nil) }
    end
  ensure
  end

  # vkEnumerateInstanceVersion
  def self.enumerate_instance_version
    code = VK.enumerate_instance_version(out output_0)
    Native.check(code, "vkEnumerateInstanceVersion")
    output_0
  ensure
  end
end
