# Optimized because conservative GC can retain dead stack slots in debug builds.
require "vulkan"

class ReleaseLog
  getter events = StaticArray(Int32, 3).new(0)
  @size = 0

  def record(value)
    @events[@size] = value
    @size += 1
  end
end

class LifetimeProbe < Vulkan::Resource
  def initialize(log : ReleaseLog, id : Int32, owner : Vulkan::Resource? = nil)
    initialize_resource(owner, nil, -> { log.record(id); nil })
  end
end

@[NoInline]
def abandon(log)
  parent = LifetimeProbe.new(log, 3)
  buffer = LifetimeProbe.new(log, 2, parent)
  command = LifetimeProbe.new(log, 1, parent)
  command.retain(buffer)
  nil
end

log = ReleaseLog.new
abandon(log)
20.times { GC.collect }
raise "Incorrect finalization order: #{log.events}" unless log.events == StaticArray[1, 2, 3]
20.times { GC.collect }
raise "Repeated release" unless log.events == StaticArray[1, 2, 3]
puts "GC: command, bound resource, and parent finalized directly in ownership order"
