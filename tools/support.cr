require "json"
require "set"

module GeneratorSupport
  alias Node = JSON::Any

  def str(node : Node, key : String, default = "") : String
    node[key]?.try(&.as_s?) || default
  end

  def children(node : Node) : Array(Node)
    node["inner"]?.try(&.as_a) || [] of Node
  end

  def snake(value : String) : String
    value.gsub(/(.)([A-Z][a-z]+)/, "\\1_\\2").gsub(/([a-z0-9])([A-Z])/, "\\1_\\2").downcase
  end

  def run(command : String, args : Array(String))
    status = Process.run(command, args, output: STDOUT, error: STDERR)
    raise "#{command} failed: #{status}" unless status.success?
  end

  def capture(command : String, args : Array(String), env = nil) : String
    output = IO::Memory.new
    status = Process.run(command, args, env: env, output: output, error: STDERR)
    raise "#{command} failed: #{status}" unless status.success?
    output.to_s
  end
end
