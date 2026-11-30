# Optimized integration test: no explicit Vulkan resource destruction.
require "vulkan"
alias V = Vulkan
alias VK = LibVulkan

@[NoInline]
def submit_and_abandon(user_fence = false)
  info = V::InstanceCreateInfo.new(application_info: V::ApplicationInfo.new(api_version: (1_u32 << 22) | (1_u32 << 12)))
  {% if flag?(:darwin) %}
    info.flags = VK::INSTANCE_CREATE_ENUMERATE_PORTABILITY_BIT_KHR
    info.enabled_extension_names = ["VK_KHR_portability_enumeration"]
  {% end %}
  instance = V.create_instance(info)
  physical = instance.physical_devices.first
  family = physical.queue_families.index { |f| f.queue_flags & VK::QUEUE_COMPUTE_BIT != 0 }.not_nil!.to_u32
  device_info = V::DeviceCreateInfo.new(queue_create_infos: [V::DeviceQueueCreateInfo.new(queue_family_index: family, queue_priorities: [1_f32])])
  if physical.extension_properties.any? { |e| e.extension_name == "VK_KHR_portability_subset" }
    device_info.enabled_extension_names = ["VK_KHR_portability_subset"]
  end
  device = physical.create_device(device_info)
  buffer = device.create_buffer(V::BufferCreateInfo.new(size: 4096_u64, usage: VK::BUFFER_USAGE_TRANSFER_DST_BIT))
  requirements = device.get_buffer_memory_requirements(buffer)
  properties = physical.get_memory_properties
  memory_type = (0...properties.memory_type_count.to_i).find do |i|
    flags = VK::MEMORY_PROPERTY_HOST_VISIBLE_BIT | VK::MEMORY_PROPERTY_HOST_COHERENT_BIT
    requirements.memory_type_bits & (1_u32 << i) != 0 && properties.memory_types[i].property_flags & flags == flags
  end.not_nil!
  memory = device.allocate_memory(V::MemoryAllocateInfo.new(allocation_size: requirements.size, memory_type_index: memory_type.to_u32))
  device.bind_buffer_memory(buffer, memory, 0_u64)
  mapping = device.map_memory(memory, 4096)
  mapping.write(Bytes[1, 2, 3, 4])
  pool = device.create_command_pool(V::CommandPoolCreateInfo.new(queue_family_index: family, flags: VK::COMMAND_POOL_CREATE_RESET_COMMAND_BUFFER_BIT))
  command = device.allocate_command_buffers(V::CommandBufferAllocateInfo.new(command_pool: pool, command_buffer_count: 1_u32)).first
  command.begin_recording(V::CommandBufferBeginInfo.new)
  command.fill_buffer(buffer, 0_u64, 4096_u64, 0x12345678_u32)
  command.end_recording
  raise "Recording did not retain its buffer" unless command.retained_resources.includes?(buffer)
  command.reset(0_u32)
  raise "Reset retained old recording resources" unless command.retained_resources.empty?
  command.begin_recording(V::CommandBufferBeginInfo.new)
  command.fill_buffer(buffer, 0_u64, 4096_u64, 0x12345678_u32)
  command.end_recording
  queue = device.queue(family)
  raise "Queue wrappers do not share ownership" unless device.queue(family).same?(queue)
  fence = user_fence ? device.create_fence(V::FenceCreateInfo.new) : nil
  queue.submit([V::SubmitInfo.new(command_buffers: [command])], fence)
  references = [instance, physical, device, buffer, memory, pool, command].map { |resource| WeakRef(V::Resource).new(resource) }
  {queue, references}
end

@[NoInline]
def verify_queue_ownership
  queue, references = submit_and_abandon
  10.times { GC.collect }
  raise "Queue did not retain its submission" unless queue.in_flight_count == 1
  raise "Submitted resources became unreachable" if references.any? { |reference| reference.value.nil? }

  queue.wait_idle
  raise "Completed submission was not removed" unless queue.in_flight_count == 0
  20.times { GC.collect }
  raise "Completed commands retained their buffers" unless references.last(4).all? { |reference| reference.value.nil? }
  references + [WeakRef(V::Resource).new(queue)]
end

@[NoInline]
def abandon_pending_queue
  queue, references = submit_and_abandon(true)
  references + [WeakRef(V::Resource).new(queue)]
end

references = verify_queue_ownership
20.times { GC.collect }
raise "Unused parents remained reachable" unless references.all? { |reference| reference.value.nil? }

references = abandon_pending_queue
20.times { GC.collect }
raise "Abandoned queue did not release its resource tree" unless references.all? { |reference| reference.value.nil? }
puts "GPU GC: queue retained commands and buffers, completion released them, and abandoned queues finalized safely"
