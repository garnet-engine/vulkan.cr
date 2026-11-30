require "spec"
require "vulkan"

alias V = Vulkan
alias VK = LibVulkan

it "creates, records and submits a custom compute pipeline using only values and objects" do
  info = V::InstanceCreateInfo.new(application_info: V::ApplicationInfo.new(api_version: (1_u32 << 22) | (1_u32 << 12)))
  {% if flag?(:darwin) %}
    info.flags = VK::INSTANCE_CREATE_ENUMERATE_PORTABILITY_BIT_KHR
    info.enabled_extension_names = ["VK_KHR_portability_enumeration"]
  {% end %}
  instance = V.create_instance(info)
  begin
    physical = instance.physical_devices.first
    families = physical.queue_families
    family = families.index { |f| f.queue_flags & VK::QUEUE_COMPUTE_BIT != 0 }.not_nil!.to_u32
    device_info = V::DeviceCreateInfo.new(queue_create_infos: [V::DeviceQueueCreateInfo.new(queue_family_index: family, queue_priorities: [1_f32])])
    if physical.extension_properties.any? { |e| e.extension_name == "VK_KHR_portability_subset" }
      device_info.enabled_extension_names = ["VK_KHR_portability_subset"]
    end
    device = physical.create_device(device_info)
    begin
      descriptor_layout = device.create_descriptor_set_layout(V::DescriptorSetLayoutCreateInfo.new)
      descriptor_pool = device.create_descriptor_pool(V::DescriptorPoolCreateInfo.new(max_sets: 2_u32))
      sets = device.allocate_descriptor_sets(V::DescriptorSetAllocateInfo.new(descriptor_pool: descriptor_pool, set_layouts: [descriptor_layout, descriptor_layout]))
      sets.size.should eq(2)
      device.destroy_descriptor_pool(descriptor_pool)
      device.destroy_descriptor_set_layout(descriptor_layout)
      memory_properties = physical.get_memory_properties

      memory_type = memory_properties.memory_types.first(memory_properties.memory_type_count.to_i).index do |type|
        flags = VK::MEMORY_PROPERTY_HOST_VISIBLE_BIT | VK::MEMORY_PROPERTY_HOST_COHERENT_BIT
        type.property_flags & flags == flags
      end.not_nil!
      memory = device.allocate_memory(V::MemoryAllocateInfo.new(allocation_size: 4096_u64, memory_type_index: memory_type.to_u32))
      begin
        mapping = device.map_memory(memory, 4096)
        begin
          mapping.write(Bytes[1, 2, 3, 4])
          mapping.read(0, 4).should eq(Bytes[1, 2, 3, 4])
          expect_raises(IndexError) { mapping.read(4095, 2) }
        ensure
          device.unmap_memory(mapping)
        end
        expect_raises(Exception, "Memory mapping is closed") { mapping.read }
      ensure
        device.free_memory(memory)
      end
      shader_bytes = {{ read_file("#{__DIR__}/fixtures/compute.spv") }}.to_slice
      code = Array(UInt32).new(shader_bytes.size // 4) { |i| IO::ByteFormat::LittleEndian.decode(UInt32, shader_bytes[i * 4, 4]) }
      shader = device.create_shader_module(V::ShaderModuleCreateInfo.new(code: code))
      layout = device.create_pipeline_layout(V::PipelineLayoutCreateInfo.new)
      pool = device.create_command_pool(V::CommandPoolCreateInfo.new(queue_family_index: family))
      begin
        stage = V::PipelineShaderStageCreateInfo.new(stage: VK::SHADER_STAGE_COMPUTE_BIT, module: shader, name: "main")
        pipelines = device.create_compute_pipelines([V::ComputePipelineCreateInfo.new(stage: stage, layout: layout)])
        begin
          pipelines.size.should eq(1)
          command = device.allocate_command_buffers(V::CommandBufferAllocateInfo.new(command_pool: pool, level: VK::COMMAND_BUFFER_LEVEL_PRIMARY, command_buffer_count: 1_u32)).first
          command.begin_recording(V::CommandBufferBeginInfo.new)
          command.bind_pipeline(VK::PIPELINE_BIND_POINT_COMPUTE, pipelines.first)
          command.dispatch(1_u32, 1_u32, 1_u32)
          command.end_recording
          queue = device.queue(family)
          queue.submit([V::SubmitInfo.new(command_buffers: [command])])
          queue.wait_idle
        ensure
          pipelines.each { |pipeline| device.destroy_pipeline(pipeline) }
        end
      ensure
        device.destroy_command_pool(pool)
        device.destroy_pipeline_layout(layout)
        device.destroy_shader_module(shader)
      end
    ensure
      device.destroy
    end
  ensure
    instance.destroy
  end
end
