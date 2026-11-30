require "spec"
require "vulkan"

it "preserves the selected clear union member" do
  color = Vulkan::ClearColorValue.new(float32: [0.25_f32, 0.5_f32, 0.75_f32, 1_f32])
  clear = Vulkan::ClearValue.new(color: color)
  native = clear.to_unsafe.value
  native.color.float32.to_a.should eq(color.float32)
end

it "derives string table counts and retains its entries" do
  info = Vulkan::InstanceCreateInfo.new(enabled_extension_names: ["first", "second"])
  native = info.to_unsafe.value
  native.enabled_extension_count.should eq(2)
  String.new(native.pp_enabled_extension_names[1]).should eq("second")
end

it "does not treat non-success statuses as initialized outputs" do
  expect_raises(Vulkan::Error) { Vulkan::Native.check(LibVulkan::NOT_READY, "query") }
end

it "rejects inconsistent parallel descriptor arrays before native calls" do
  info = Vulkan::SemaphoreWaitInfo.new(semaphores: [] of Vulkan::Semaphore, values: [1_u64, 2_u64])
  # Native handles are internal fixtures; callers pass Semaphore objects.
  semaphore = Vulkan::Semaphore.new(1_u64)
  info.semaphores = [semaphore]
  expect_raises(ArgumentError, "matching lengths") { info.to_unsafe.value }
end

it "reads output chain fields back into the original descriptor objects" do
  extension = Vulkan::MemoryRequirements2.new
  query = Vulkan::MemoryRequirements2.new(next: extension)
  native = query.to_unsafe.value
  native.p_next.as(LibVulkan::MemoryRequirements2*).value.memory_requirements.size = 256_u64
  query.read_native
  extension.memory_requirements.size.should eq(256_u64)
  query.next.should be(extension)
end

it "keeps pointers out of generated public method and property declarations" do
  ["api.cr", "types.cr"].each do |file|
    source = File.read(File.join(__DIR__, "../src/vulkan", file))
    source.scan(/^  class .*?^  end/m).each do |block|
      block[0].lines.each do |line|
        next unless line.matches?(/^    (def |property |getter )/)
        next if line.includes?("def to_unsafe")
        line.should_not match(/[A-Za-z0-9_)\]]\*|Pointer\(/)
      end
    end
  end
end

it "marshals descriptor writes with only their selected resource payload" do
  image = Vulkan::WriteDescriptorSet.new(descriptor_type: LibVulkan::DESCRIPTOR_TYPE_COMBINED_IMAGE_SAMPLER, image_info: [Vulkan::DescriptorImageInfo.new])
  image.to_unsafe.value.descriptor_count.should eq(1)
  buffer = Vulkan::WriteDescriptorSet.new(descriptor_type: LibVulkan::DESCRIPTOR_TYPE_UNIFORM_BUFFER, buffer_info: [Vulkan::DescriptorBufferInfo.new])
  buffer.to_unsafe.value.descriptor_count.should eq(1)
end
