# Generate direct C bindings from a Vulkan SDK Clang JSON AST.
require "./support"

LINK_ANNOTATIONS = <<-CRYSTAL
  # Windows links the loader's import library, vulkan-1.lib, from the LunarG
  # Vulkan SDK (found through VULKAN_SDK) or from CRYSTAL_LIBRARY_PATH; the
  # loader DLL, vulkan-1.dll, ships with GPU drivers.
  {% if flag?(:win32) %}
    {% if sdk = env("VULKAN_SDK") %}
      @[Link(ldflags: {{ "/LIBPATH:\\"" + sdk + "\\\\Lib\\"" }})]
    {% end %}
    @[Link("vulkan-1", dll: "vulkan-1.dll")]
  {% else %}
    @[Link("vulkan")]
  {% end %}
  CRYSTAL

class VulkanBindingsGenerator
  include GeneratorSupport
  @base = Path[__DIR__].parent
  @nodes : Array(Node)
  @records = {} of String => Node
  @typedefs = {} of String => Node
  @enums = {} of String => Node
  @funcs = {} of String => Node
  @used = Set(String).new
  @declarations = [] of String
  DISPATCH  = %w(VkInstance VkPhysicalDevice VkDevice VkQueue VkCommandBuffer)
  PRIMITIVE = {"void" => "Void", "char" => "UInt8", "float" => "Float32", "double" => "Float64", "uint32_t" => "UInt32", "int32_t" => "Int32", "uint64_t" => "UInt64", "uint8_t" => "UInt8", "size_t" => "LibC::SizeT", "int" => "Int32", "unsigned int" => "UInt32", "unsigned long" => "UInt64"}

  def initialize(path : String)
    @nodes = JSON.parse(File.read(path))["inner"].as_a
    @nodes.each do |node|
      name = str(node, "name")
      case str(node, "kind")
      when "RecordDecl"
        @records[name] = node if node["completeDefinition"]?.try(&.as_bool) && !name.empty?
      when "TypedefDecl"  then @typedefs[name] = node
      when "EnumDecl"     then @enums[name] = node unless name.empty?
      when "FunctionDecl" then @funcs[name] = node
      end
    end
  end

  def typ(value : String) : String
    value = value.gsub(/\b(const|struct|union|enum)\s*/, "").strip
    if array = value.match(/(.+)\[(\d+)\]$/)
      return "#{typ(array[1])}[#{array[2]}]"
    end
    return typ(value.rchop('*').strip) + "*" if value.ends_with?('*')
    if primitive = PRIMITIVE[value]?
      return primitive
    end
    declare(value)
    value.lchop("Vk")
  end

  def declare(name : String)
    return if @used.includes?(name)
    @used << name
    short = name.lchop("Vk")
    if name.starts_with?("PFN_")
      signature = @typedefs[name]["type"]["qualType"].as_s
      match = signature.match(/(.+?)\s*\(\*\)\((.*)\)$/) || raise signature
      args = match[2] == "void" ? [] of String : match[2].split(',').map { |arg| typ(arg.strip) }
      @declarations << "  alias #{short} = (#{args.join(", ")}#{args.empty? ? "" : " "}-> #{typ(match[1])})"
    elsif record = @records[name]?
      fields = children(record).select { |f| str(f, "kind") == "FieldDecl" }.map do |f|
        "    #{snake(str(f, "name"))} : #{typ(f["type"]["qualType"].as_s)}"
      end
      @declarations << "  #{str(record, "tagUsed")} #{short}\n#{fields.join("\n")}\n  end"
    elsif @enums.has_key?(name)
      @declarations << "  alias #{short} = #{name.includes?("FlagBits") ? "UInt32" : "Int32"}"
    else
      qualified = @typedefs[name]["type"]["qualType"].as_s
      target = if qualified.matches?(/struct Vk\w+_T \*$/)
                 DISPATCH.includes?(name) ? "Void*" : "UInt64"
               else
                 typ(qualified)
               end
      @declarations << "  alias #{short} = #{target}"
    end
  end

  def value(node : Node) : String?
    if %w(ConstantExpr IntegerLiteral).includes?(str(node, "kind")) && node["value"]?
      return node["value"].as_s
    end
    children(node).each do |child|
      if found = value(child)
        return found
      end
    end
    nil
  end

  def generate
    functions = File.read(@base / "tools/functions.txt").split.map do |name|
      node = @funcs[name]
      params = [] of String
      children(node).each_with_index do |param, index|
        params << "arg#{index} : #{typ(param["type"]["qualType"].as_s)}" if str(param, "kind") == "ParmVarDecl"
      end
      result = typ(node["type"]["qualType"].as_s.split(" (")[0])
      "  fun #{snake(name[2..])} = #{name}(#{params.join(", ")}) : #{result}"
    end
    constants = {"VK_TRUE" => {"1", "u32"}, "VK_FALSE" => {"0", "u32"}, "VK_QUEUE_FAMILY_IGNORED" => {"4294967295", "u32"}, "VK_SUBPASS_EXTERNAL" => {"4294967295", "u32"}}
    @enums.each do |name, enum_node|
      children(enum_node).each do |entry|
        next unless str(entry, "kind") == "EnumConstantDecl"
        if v = value(entry)
          constants[str(entry, "name")] = {v, name.includes?("FlagBits") ? "u32" : "i32"}
        end
      end
    end
    @nodes.each do |node|
      if str(node, "kind") == "VarDecl" && str(node, "name").starts_with?("VK_")
        if v = value(node)
          constants[str(node, "name")] = {v, "u64"}
        end
      end
    end
    lines = ["# Generated from Vulkan C headers by tools/generate.cr; edit the manifests to extend.", "# No initialization or platform libraries beyond the Vulkan loader.", LINK_ANNOTATIONS, "lib LibVulkan"]
    emit = ->(name : String) do
      v, suffix = constants[name]
      lines << "  #{name[3..]} = #{v}_#{suffix}"
    end
    manifest = File.read(@base / "tools/constants.txt").split
    manifest.each { |name| emit.call(name) }
    exported = manifest.to_set
    @used.each do |enum_name|
      [enum_name, enum_name.gsub("Flags", "FlagBits")].each do |name|
        next unless node = @enums[name]?
        children(node).each do |entry|
          key = str(entry, "name")
          if constants.has_key?(key) && !exported.includes?(key)
            emit.call(key)
            exported << key
          end
        end
      end
    end
    @nodes.each do |node|
      name = str(node, "name")
      next unless str(node, "kind") == "VarDecl" && constants.has_key?(name) && !exported.includes?(name)
      type = node["type"]["qualType"].as_s.gsub("const ", "")
      emit.call(name) if @used.includes?(type) || @used.includes?(type.gsub("FlagBits", "Flags"))
    end
    lines.concat(@declarations).concat(functions) << "end\n"
    File.write(@base / "src/lib_vulkan.cr", lines.join("\n\n"))
    File.write(@base / "tools/records.txt", @used.select { |n| @records.has_key?(n) && n != "VkAllocationCallbacks" }.sort.join("\n") + "\n")
  end
end

VulkanBindingsGenerator.new(ARGV[0]? || abort("Usage: crystal run tools/generate.cr -- AST.json")).generate
