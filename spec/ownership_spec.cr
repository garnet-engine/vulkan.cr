require "spec"
require "vulkan"

class LifetimeProbe < Vulkan::Resource
  def initialize(action : Proc(Nil), owner : Vulkan::Resource? = nil)
    initialize_resource(owner, nil, action)
  end
end

it "keeps descriptor pointers stable across repeated borrows and collection" do
  info = Vulkan::InstanceCreateInfo.new(enabled_extension_names: ["one", "two"])
  pointer = info.to_unsafe
  strings = pointer.value.pp_enabled_extension_names
  GC.collect
  info.to_unsafe.should eq(pointer)
  info.to_unsafe.value.pp_enabled_extension_names.should eq(strings)
  String.new(strings[1]).should eq("two")
end

it "copies native descriptor data into independently owned storage" do
  source = Vulkan::ApplicationInfo.new(application_name: "original")
  copy = Vulkan::ApplicationInfo.new(source.to_unsafe.value)
  source.application_name = "changed"
  source.to_unsafe
  copy.application_name.should eq("original")
end

it "releases an owned resource directly and only once" do
  calls = [] of String
  resource = LifetimeProbe.new(-> { calls << "release"; nil })
  resource.finalize
  calls.should eq(["release"])
  resource.release
  calls.should eq(["release"])
  resource.destroyed?.should be_true
end

it "keeps recorded references until reset without losing its parent" do
  parent = LifetimeProbe.new(-> { nil })
  command = LifetimeProbe.new(-> { nil }, parent)
  buffer = LifetimeProbe.new(-> { nil })
  command.retain(buffer)
  command.retain(parent)
  command.retained_resources.should eq([buffer])
  command.clear_references
  command.retained_resources.should be_empty
  command.owner.should be(parent)
end

it "does not free pool allocations again after their pool was reset" do
  calls = [] of String
  pool = LifetimeProbe.new(-> { nil })
  allocation = LifetimeProbe.new(-> { calls << "free"; nil }, pool)
  pool.invalidate_children
  allocation.destroyed?.should be_true
  allocation.finalize
  calls.should be_empty
end

it "defers an owned child's finalizer release to the thread that created it" do
  calls = [] of UInt64
  owner = Thread.current.object_id
  Vulkan.run_deferred_releases
  parent = LifetimeProbe.new(-> { nil })
  child = LifetimeProbe.new(-> { calls << Thread.current.object_id; nil }, parent)
  Thread.new { child.finalize }.join
  calls.should be_empty
  Vulkan.run_deferred_releases.should be >= 1
  calls.should eq([owner])
  child.destroyed?.should be_true
end

it "runs finalizer releases from a collection on another thread only on the creating thread" do
  calls = Atomic(Int32).new(0)
  parent = LifetimeProbe.new(-> { nil })
  make = ->{ 200.times { LifetimeProbe.new(-> { calls.add(1); nil }, parent) }; nil }
  make.call
  Thread.new { 3.times { GC.collect } }.join
  calls.get.should eq(0)
  Vulkan.run_deferred_releases.should be > 0
  calls.get.should be > 0
end

it "releases directly for a thread that retired" do
  calls = [] of String
  parent = LifetimeProbe.new(-> { nil })
  child = LifetimeProbe.new(-> { calls << "release"; nil }, parent)
  done = Atomic(Bool).new(false)
  Thread.new do
    retired_child = LifetimeProbe.new(-> { done.set(true); nil }, parent)
    Vulkan.retire_deferred_releases
    retired_child.finalize
  end.join
  done.get.should be_true
  child.release
  calls.should eq(["release"])
end
