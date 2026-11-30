module Vulkan
  class Instance
    def physical_devices
      enumerate_physical_devices
    end
  end

  class PhysicalDevice
    def properties
      get_properties
    end

    def queue_families
      get_queue_family_properties
    end

    def extension_properties(layer_name : String? = nil)
      enumerate_device_extension_properties(layer_name)
    end
  end

  class Device
    def queue(family : UInt32, index : UInt32 = 0_u32)
      get_queue(family, index)
    end
  end
end

module Vulkan
  # A checked mapping. Reads return owned bytes; no borrowed pointer escapes.
  class MappedMemory
    getter size : Int32
    @closed = false
    @address : Void*

    # :nodoc:
    @thread : Thread = Thread.current

    def initialize(@device : Device, @memory : DeviceMemory, offset : UInt64, @size, flags : MemoryMapFlags)
      raise ArgumentError.new("Mapping size must be positive") unless size > 0
      Native.check(VK.map_memory(device.to_unsafe, memory.to_unsafe,
        offset, size.to_u64, flags, out address), "vkMapMemory")
      @address = address
    end

    def read(offset : Int32 = 0, count : Int32 = size - offset) : Bytes
      check_range(offset, count)
      Bytes.new(count) { |i| @address.as(UInt8*)[offset + i] }
    end

    def write(bytes : Bytes, offset : Int32 = 0) : Nil
      check_range(offset, bytes.size)
      @address.as(UInt8*).+(offset).copy_from(bytes.to_unsafe, bytes.size)
    end

    def close : Nil
      return if @closed
      raise "Mapped resource has been destroyed" if @device.destroyed? || @memory.destroyed?
      VK.unmap_memory(@device.to_unsafe, @memory.to_unsafe)
      @closed = true
    end

    # Garbage-collection backstop: the unmap is deferred to the thread that
    # mapped the memory (see `Vulkan.run_deferred_releases`).
    def finalize
      return if @closed
      @closed = true
      device, memory = @device, @memory
      DeferredReleases.enqueue(@thread) do
        VK.unmap_memory(device.to_unsafe, memory.to_unsafe) unless device.destroyed? || memory.destroyed?
      end
    end

    private def check_range(offset, count)
      raise "Memory mapping is closed" if @closed || @device.destroyed? || @memory.destroyed?
      raise IndexError.new unless offset >= 0 && count >= 0 && offset <= size && count <= size - offset
    end
  end

  class Device
    def map_memory(memory : DeviceMemory, size : Int32, offset : UInt64 = 0_u64, flags : MemoryMapFlags = 0_u32) : MappedMemory
      MappedMemory.new(self, memory, offset, size, flags)
    end

    def unmap_memory(mapping : MappedMemory) : Nil
      raise ArgumentError.new("Mapping belongs to another device") unless mapping.@device.same?(self)
      mapping.close
    end
  end
end
