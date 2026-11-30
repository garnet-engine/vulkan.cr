# Generate value-oriented Vulkan APIs using Clang types and registry semantics.
require "./support"
require "xml"

class VulkanAPI
  include GeneratorSupport
  @base = Path[__DIR__].parent
  @records = {} of String => Array(Tuple(String, String))
  @kinds = {} of String => String
  @handles = [] of String
  @aliases = [] of String
  @members = {} of String => Hash(String, XML::Node)
  @commands = {} of String => XML::Node
  @source : String
  @checks = [] of String

  def initialize(path : String)
    @source = File.read(@base / "src/lib_vulkan.cr")
    nodes = JSON.parse(File.read(path))["inner"].as_a
    nodes.each do |node|
      name = str(node, "name")
      if str(node, "kind") == "TypedefDecl" && node["type"]["qualType"].as_s.matches?(/struct Vk\w+_T \*$/) && @source.includes?("  alias #{name[2..]} = ")
        @handles << name[2..]
      end
    end
    @source.scan(/  (struct|union) (\w+)\n(.*?)\n  end/m).each do |match|
      @kinds[match[2]] = match[1]
      @records[match[2]] = match[3].lines.compact_map { |line| line.match(/    (\w+) : (.+)/).try { |f| {f[1], f[2]} } }
    end
    @source.scan(/  alias (\w+) = (.+)/).each do |match|
      @aliases << match[1] unless @handles.includes?(match[1]) || match[1].starts_with?("PFN_") || match[2].includes?('*')
    end
    xml = XML.parse(File.read(@base / "tools/registry/vk.xml"))
    xml.xpath_nodes("/registry/types/type[@category='struct' or @category='union']").each do |type|
      name = (type["name"]? || "").lchop("Vk")
      @members[name] = type.xpath_nodes("member").to_h { |m| {snake(m.xpath_string("string(name)")), m} }
    end
    xml.xpath_nodes("/registry/commands/command[proto]").each do |command|
      @commands[command.xpath_string("string(proto/name)")] ||= command
    end
  end

  def public_name(name : String) : String
    name.lchop("pp_").lchop("p_")
  end

  def member(record, field)
    @members[record]?.try(&.[field]?)
  end

  def length(record, field) : String
    member(record, field).try(&.["len"]?) || ""
  end

  def element(type : String) : String
    type.rstrip('*').sub(/\[\d+\]$/, "")
  end

  def public_type(record : String, field : String, type : String) : String
    return "Record?" if field == "p_next"
    return "HostAllocator?" if record == "AllocationCallbacks"
    if fixed = type.match(/(.+)\[(\d+)\]/)
      return "String" if fixed[1] == "UInt8" && member(record, field).try { |m| m.xpath_string("string(type)") == "char" }
      return "Array(#{fixed[1]})"
    end
    if type.ends_with?('*')
      return "String" if type == "UInt8*" && length(record, field).includes?("null-terminated")
      return "Bytes" if type == "Void*"
      return "Array(String)" if type == "UInt8**"
      return "Array(#{element(type)})" unless length(record, field).empty?
      return "#{element(type)}?"
    end
    @handles.includes?(type) ? "#{type}?" : type
  end

  def default(type : String) : String
    return "nil" if type.ends_with?('?')
    return "\"\"" if type == "String"
    return "Bytes.empty" if type == "Bytes"
    return "#{type}.new" if type.starts_with?("Array(")
    return "::Vulkan::#{type}.new" if @records.has_key?(type)
    "#{native_type(type)}.new(0)"
  end

  def native_type(type : String) : String
    if @aliases.includes?(element(type)) || @records.has_key?(element(type)) || @handles.includes?(element(type))
      "VK::#{type}"
    else
      type
    end
  end

  def converted(value : String, type : String) : String
    return "#{value}.to_unsafe.value" if @records.has_key?(type)
    return "#{value}.to_unsafe" if @handles.includes?(type) || type == "String"
    value
  end

  def constructed(value : String, type : String, owner = "owner") : String
    return "#{type}.new(#{value}, #{owner})" if @records.has_key?(type) || @handles.includes?(type)
    value
  end

  def generate_records : String
    lines = ["# Generated descriptors own their native layouts and backing allocations.", "module Vulkan"]
    @aliases.each { |name| lines << "  alias #{name} = VK::#{name}" }
    @records.each do |name, fields|
      next if name == "AllocationCallbacks"
      union = @kinds[name] == "union"
      lines << "  class #{name} < Record"
      lines << "    @native = VK::#{name}.new"
      lines << "    getter selected_member : Symbol = :#{public_name(fields.first[0])}" if union
      fields.each do |field, type|
        next if field == "s_type"
        fn = public_name(field)
        pt = public_type(name, field, type)
        initial = default(pt)
        if fixed = type.match(/(.+)\[(\d+)\]/)
          initial = @handles.includes?(fixed[1]) ? "Array(#{fixed[1]}).new" : "Array(#{fixed[1]}).new(#{fixed[2]}) { #{default(fixed[1])} }" unless pt == "String"
        end
        if union
          lines << "    getter #{fn} : #{pt} = #{initial}"
          lines << "    def #{fn}=(value : #{pt})\n      @selected_member = :#{fn}\n      @#{fn} = value\n    end"
        else
          lines << "    property #{fn} : #{pt} = #{initial}"
        end
        if type.ends_with?('*') && pt.starts_with?("Array(")
          item = type == "UInt8**" ? "UInt8*" : element(type)
          lines << "    @backing_#{fn} = [] of #{native_type(item)}"
        elsif type.ends_with?('*') && pt.ends_with?('?') && field != "p_next" && !@records.has_key?(element(type))
          lines << "    @backing_#{fn} = #{native_type(element(type))}.new(0_u64)"
        end
      end
      lines << "    def initialize(**fields : **T) forall T\n      super(**fields)\n    end"
      lines << "    def initialize(native : VK::#{name}, owner : Resource? = nil)\n      read_native(native, owner)\n    end"
      lines << "    def to_unsafe : VK::#{name}*"
      fields.select { |f| f[1].ends_with?('*') && public_type(name, f[0], f[1]).starts_with?("Array(") }.group_by { |f| length(name, f[0]).split(',')[0] }.each do |len, group|
        next if group.size < 2 || len.empty?
        if name == "WriteDescriptorSet"
          sizes = group.map { |f| "#{public_name(f[0])}.size" }.join(", ")
          lines << "      raise ArgumentError.new(\"Descriptor write payloads are alternatives\") if [#{sizes}].count { |size| size > 0 } > 1"
          next
        end
        sizes = group.map do |f|
          size = "#{public_name(f[0])}.size"
          optional = member(name, f[0]).try(&.["optional"]?).try(&.split(',').first) == "true"
          optional ? "(#{size}.zero? ? nil : #{size})" : size
        end.join(", ")
        lines << "      raise ArgumentError.new(\"#{name}: arrays sharing #{len} must have matching lengths\") if [#{sizes}].compact.uniq.size > 1"
      end
      fields.each do |field, type|
        fn = public_name(field)
        pt = public_type(name, field, type)
        lines << "      if selected_member == :#{fn}" if union
        expr = if field == "s_type"
                 "VK::#{member(name, field).not_nil!["values"].lchop("VK_")}"
               elsif field == "p_next"
                 "Pointer(Void).new(self.#{fn}.try(&.to_unsafe.address) || 0_u64)"
               elsif fixed = type.match(/(.+)\[(\d+)\]/)
                 if pt == "String"
                   "StaticArray(UInt8, #{fixed[2]}).new { |i| i < #{fn}.bytesize ? #{fn}.byte_at(i) : 0_u8 }"
                 elsif @handles.includes?(fixed[1])
                   "StaticArray(#{native_type(fixed[1])}, #{fixed[2]}).new { |i| #{fn}[i]?.try(&.to_unsafe) || #{native_type(fixed[1])}.new(0_u64) }"
                 else
                   "StaticArray(#{native_type(fixed[1])}, #{fixed[2]}).new { |i| #{converted("#{fn}[i]", fixed[1])} }"
                 end
               elsif type.ends_with?('*')
                 if pt.starts_with?("Array(")
                   item = type == "UInt8**" ? "String" : element(type)
                   lines << "      raise ArgumentError.new(\"Sample mask length does not match rasterization_samples\") unless sample_mask.empty? || sample_mask.size == (rasterization_samples.to_i + 31) // 32" if name == "PipelineMultisampleStateCreateInfo" && field == "p_sample_mask"
                   lines << "      converted_#{fn} = #{fn}.map { |v| #{converted("v", item)} }"
                   lines << "      @backing_#{fn} = converted_#{fn} unless @backing_#{fn} == converted_#{fn}"
                   "@backing_#{fn}.empty? ? Pointer(#{native_type(type.rchop('*'))}).null : @backing_#{fn}.to_unsafe"
                 elsif pt == "String" || pt == "Bytes"
                   "#{fn}.to_unsafe.as(#{native_type(type)})"
                 elsif @records.has_key?(element(type))
                   "self.#{fn}.try(&.to_unsafe) || Pointer(#{native_type(element(type))}).null"
                 else
                   lines << "      @backing_#{fn} = #{converted("#{fn}.not_nil!", element(type))} if #{fn}"
                   "#{fn} ? pointerof(@backing_#{fn}) : Pointer(#{native_type(element(type))}).null"
                 end
               elsif @handles.includes?(type)
                 "self.#{fn}.try(&.to_unsafe) || #{native_type(type)}.new(0_u64)"
               else
                 converted(fn, type)
               end
        lines << "      @native.#{field} = #{expr}"
        lines << "      end" if union
      end
      fields.each do |field, type|
        next unless type.ends_with?('*') && field != "p_next"
        factor = name == "ShaderModuleCreateInfo" && field == "p_code" ? 4 : 1
        count = factor == 4 ? "code_size" : snake(length(name, field).split(',')[0])
        next unless fields.any? { |f| f[0] == count }
        lines << "      @native.#{count} = (#{public_name(field)}.size * #{factor}).to_#{count.ends_with?("size") ? "u64" : "u32"} unless #{public_name(field)}.empty?"
      end
      lines << "      pointerof(@native)\n    end"
      lines << "    # :nodoc:\n    def read_native(native : VK::#{name} = @native, owner : Resource? = nil) : self"
      fields.each do |field, type|
        next if field == "s_type" || field == "p_next"
        fn = public_name(field)
        pt = public_type(name, field, type)
        expr = if fixed = type.match(/(.+)\[(\d+)\]/)
                 pt == "String" ? "String.new(native.#{field}.to_slice.to_unsafe)" : "native.#{field}.to_a.map { |v| #{constructed("v", fixed[1])} }"
               elsif type.ends_with?('*')
                 count = snake(length(name, field).split(',')[0])
                 count = "code_size" if name == "ShaderModuleCreateInfo" && field == "p_code"
                 if pt == "String"
                   "native.#{field}.null? ? \"\" : String.new(native.#{field})"
                 elsif name == "PipelineMultisampleStateCreateInfo" && field == "p_sample_mask"
                   "native.#{field}.null? ? [] of SampleMask : native.#{field}.to_slice((native.rasterization_samples.to_i + 31) // 32).to_a"
                 elsif fields.any? { |f| f[0] == count }
                   len = "native.#{count}.to_i"
                   len += " // 4" if name == "ShaderModuleCreateInfo" && field == "p_code"
                   if pt == "Bytes"
                     "native.#{field}.null? ? Bytes.empty : native.#{field}.as(UInt8*).to_slice(#{len}).dup"
                   elsif pt == "Array(String)"
                     "native.#{field}.null? ? [] of String : Array(String).new(#{len}) { |i| String.new(native.#{field}[i]) }"
                   else
                     "native.#{field}.null? ? [] of #{element(type)} : Array(#{element(type)}).new(#{len}) { |i| #{constructed("native.#{field}[i]", element(type))} }"
                   end
                 elsif pt.ends_with?('?')
                   "native.#{field}.null? ? nil : #{constructed("native.#{field}.value", element(type))}"
                 else
                   next
                 end
               elsif @handles.includes?(type)
                 "native.#{field} == #{native_type(type)}.new(0_u64) ? nil : #{constructed("native.#{field}", type)}"
               else
                 constructed("native.#{field}", type)
               end
        lines << "      self.#{fn} = #{expr}#{union ? " if selected_member == :#{fn}" : ""}"
      end
      lines << "      @native = native"
      lines << "      self.next.try(&.read_native)" if fields.any? { |f| f[0] == "p_next" }
      lines << "      self\n    end"
      lines << "    # :nodoc:\n    def resources : Array(Resource)\n      result = [] of Resource"
      fields.each do |field, type|
        next if field == "s_type"
        pt = public_type(name, field, type)
        if @handles.includes?(element(type)) || @records.has_key?(element(type)) || field == "p_next"
          lines << "      Native.references(self.#{public_name(field)}, result)"
        end
      end
      lines << "      result\n    end\n  end"
      if name == "PresentInfoKHR"
        lines << "  class PresentInfoKHR\n    # :nodoc:\n    def read_results\n      self.results = @native.p_results.to_slice(@native.swapchain_count.to_i).to_a unless @native.p_results.null?\n    end\n  end"
      end
    end
    lines << "end\n"
    lines.join("\n")
  end

  def operation_name(method : String, receiver : String?) : String
    return method unless receiver
    return method[4..] if receiver == "CommandBuffer" && method.starts_with?("cmd_")
    return {"begin_command_buffer" => "begin_recording", "end_command_buffer" => "end_recording", "reset_command_buffer" => "reset"}.fetch(method, method) if receiver == "CommandBuffer"
    method.sub(Regex.new("(^|_)#{snake(receiver)}(?=_|$)"), "\\1").strip('_').gsub("__", "_")
  end

  def result_object(value, type, command, receiver, names)
    return "queue_wrapper(#{value})" if type == "Queue" && receiver == "Device"
    return value unless @records.has_key?(type) || @handles.includes?(type)
    owner = receiver ? "self" : "nil"
    owner = "allocate_info.command_pool.not_nil!" if type == "CommandBuffer"
    owner = "allocate_info.descriptor_pool.not_nil!" if type == "DescriptorSet"
    owner = "swapchain" if command == "vkGetSwapchainImagesKHR"
    owned = command.starts_with?("vkCreate") || command.starts_with?("vkAllocate")
    allocator = names.includes?("allocator") ? "allocator" : "nil"
    expr = "#{type}.new(#{value}, #{owner}#{owned && @handles.includes?(type) ? ", #{allocator}, owned: true" : ""})"
    if owned
      if names.includes?("create_info")
        expr += ".tap { |resource| resource.retain(create_info) }"
      elsif names.includes?("create_infos")
        expr += ".tap { |resource| resource.retain(create_infos) }"
      end
      expr += ".tap { |pool| pool.individual_free = create_info.flags & VK::DESCRIPTOR_POOL_CREATE_FREE_DESCRIPTOR_SET_BIT != 0 }" if type == "DescriptorPool"
    end
    expr
  end

  def release_action(name)
    native_method = name == "DeviceMemory" ? "free_memory" : "destroy_#{snake(name)}"
    if %w(Instance Device).includes?(name)
      return "-> { VK.#{native_method}(native, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null)); nil }"
    elsif @source.includes?("fun #{native_method} = ")
      parent = name == "SurfaceKHR" ? "owner.not_nil!.as(Instance).to_unsafe" : "owner.not_nil!.device_owner.to_unsafe"
      return "parent = #{parent}\n      -> { VK.#{native_method}(parent, native, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null)); nil }"
    elsif name == "CommandBuffer"
      return "parent = owner.not_nil!.device_owner.to_unsafe\n      pool = owner.not_nil!.as(CommandPool).to_unsafe\n      -> { VK.free_command_buffers(parent, pool, 1_u32, pointerof(native)); nil }"
    elsif name == "DescriptorSet"
      return "return nil unless owner.not_nil!.as(DescriptorPool).individual_free?\n      parent = owner.not_nil!.device_owner.to_unsafe\n      pool = owner.not_nil!.as(DescriptorPool).to_unsafe\n      -> { Native.check(VK.free_descriptor_sets(parent, pool, 1_u32, pointerof(native)), \"vkFreeDescriptorSets\"); nil }"
    end
    "nil"
  end

  def generate_commands : String
    methods = @handles.to_h { |name| {name, [] of String} }
    globals = [] of String
    @source.each_line do |row|
      next unless match = row.match(/  fun (\w+) = (\w+)\((.*)\) : (.+)/)
      method, cname, signature, result = match[1], match[2], match[3], match[4]
      next if %w(vkMapMemory vkUnmapMemory).includes?(cname)
      types = signature.empty? ? [] of String : signature.split(", ").map { |p| p.split(" : ")[1] }
      xml = @commands[cname]
      params = xml.xpath_nodes("param").to_a.reject { |p| p["api"]? == "vulkansc" }
      raise "Parameter mismatch #{cname}: #{types.size} vs #{params.size}" unless types.size == params.size
      receiver = types.first?.try { |t| @handles.includes?(t) ? t : nil }
      public_method = operation_name(method, receiver)
      names = params.map { |p| public_name(snake(p.xpath_string("string(name)"))) }
      native_names = params.map { |p| p.xpath_string("string(name)") }
      outputs = types.each_index.to_a.select { |i| types[i].ends_with?('*') && !params[i].content.strip.starts_with?("const") && types[i] != "AllocationCallbacks*" }
      lengths = params.map { |p| p["len"]? || "" }
      count_indices = outputs.select { |i| lengths.includes?(native_names[i]) }
      output_indices = outputs - count_indices
      derived = {} of Int32 => String
      params.each_with_index do |p, i|
        next if outputs.includes?(i)
        if count_index = native_names.index(lengths[i])
          derived[count_index] = "#{names[i]}.size.to_#{types[count_index] == "LibC::SizeT" ? "u64" : "u32"}"
        end
      end
      declarations = [] of String
      optional = [] of String
      calls = [] of String
      before = receiver == "Queue" ? ["      poll"] : [] of String
      input_names = [] of String
      output_values = [] of String
      output_arrays = {} of Int32 => String
      params.each_with_index do |param, i|
        type = types[i]
        name = names[i]
        if receiver && i == 0
          calls << "to_unsafe"
          next
        end
        if expr = derived[i]?
          calls << expr
          next
        end
        if count_indices.includes?(i)
          before << "      count_#{i} = #{native_type(element(type))}.new(0)"
          calls << "pointerof(count_#{i})"
          next
        end
        if output_indices.includes?(i)
          item = element(type)
          item = "UInt8" if item == "Void"
          if !lengths[i].empty?
            count = if ci = native_names.index(lengths[i])
                      count_indices.includes?(ci) ? "count_#{ci}" : derived[ci]? || names[ci]
                    elsif parts = lengths[i].match(/(\w+)->(\w+)/)
                      "#{names[native_names.index(parts[1]).not_nil!]}.to_unsafe.value.#{snake(parts[2])}"
                    else
                      raise "Unhandled output length #{cname}: #{lengths[i]}"
                    end
            output_arrays[i] = count
            initial = @records.has_key?(item) ? "#{item}.new.to_unsafe.value" : "#{native_type(item)}.new(0_u64)"
            before << "      values_#{i} = Array(#{native_type(item)}).new(#{count}.to_i) { #{initial} }"
            calls << "values_#{i}.to_unsafe"
            output_values << (item == "UInt8" ? "Bytes.new(values_#{i}.size) { |j| values_#{i}[j] }" : "values_#{i}.map { |v| #{result_object("v", item, cname, receiver, names)} }")
          elsif @records.has_key?(item)
            optional << "#{name} : #{item} = #{item}.new"
            before << "      output_#{i} = #{name}.to_unsafe.value"
            calls << "pointerof(output_#{i})"
            output_values << "#{name}.read_native(output_#{i}, #{receiver ? "self" : "nil"})"
          else
            calls << "out output_#{i}"
            output_values << result_object("output_#{i}", item, cname, receiver, names) if @handles.includes?(item)
            output_values << "output_#{i}" unless @handles.includes?(item)
          end
          next
        end
        if type == "AllocationCallbacks*"
          optional << "allocator : HostAllocator? = nil"
          calls << "(allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null)"
          input_names << "allocator"
        elsif type.ends_with?('*')
          item = element(type)
          if fixed = param.content.match(/\[(\d+)\]/)
            pt = "StaticArray(#{item}, #{fixed[1]})"
          elsif type == "UInt8*" && lengths[i] == "null-terminated"
            pt = "String"
          elsif type == "Void*"
            pt = "Bytes"
          elsif !lengths[i].empty?
            pt = "Array(#{item})"
          else
            pt = item
          end
          nullable = (param["optional"]? || "").split(',')[0] == "true" && !pt.starts_with?("Array(") && pt != "Bytes"
          (nullable ? optional : declarations) << "#{name} : #{pt}#{nullable ? "? = nil" : ""}"
          input_names << name
          if pt.starts_with?("Array(") || pt.starts_with?("StaticArray(")
            before << "      native_#{name} = #{name}.map { |v| #{converted("v", item)} }"
            input_names << "native_#{name}"
            calls << "native_#{name}.to_unsafe"
          elsif @records.has_key?(item) || pt == "String" || pt == "Bytes"
            calls << (nullable ? "(#{name} ? #{name}.to_unsafe : Pointer(#{native_type(element(type))}).null)" : "#{name}.to_unsafe")
          else
            calls << "pointerof(#{name})"
          end
        elsif @handles.includes?(type)
          nullable = (param["optional"]? || "").split(',')[0] == "true"
          (nullable ? optional : declarations) << "#{name} : #{type}#{nullable ? "? = nil" : ""}"
          calls << (nullable ? "(#{name} ? #{name}.to_unsafe : #{native_type(type)}.new(0_u64))" : "#{name}.to_unsafe")
          input_names << name
        else
          declarations << "#{name} : #{type}"
          calls << name
        end
      end
      body = before
      lengths.each_with_index.group_by { |pair| pair[0] }.each do |len, group|
        inputs = group.map(&.[1]).reject { |i| outputs.includes?(i) }
        next if len.empty? || len == "null-terminated" || inputs.size < 2
        sizes = inputs.map { |i| "#{names[i]}.size" }.join(", ")
        body << "      raise ArgumentError.new(\"#{cname}: arrays sharing #{len} must have matching lengths\") unless [#{sizes}].uniq.size == 1"
      end
      call = "VK.#{method}(#{calls.join(", ")})"
      unless count_indices.empty?
        first_calls = calls.dup
        output_indices.each { |i| first_calls[i] = "nil" }
        # Calls retain native parameter order even when public arguments are derived.
        body = before.reject { |line| line.includes?("values_") }
        body << "      #{result == "Result" ? "Native.check(" : ""}VK.#{method}(#{first_calls.join(", ")})#{result == "Result" ? ", \"#{cname}\")" : ""}"
        body << "      loop do"
        before.select { |line| line.includes?("values_") }.each { |line| body << "  " + line }
      end
      if result == "Result"
        body << "      code = #{call}"
        unless count_indices.empty?
          body << "      if code == VK::INCOMPLETE"
          body << "        Native.check(VK.#{method}(#{calls.each_with_index.map { |v, i| output_indices.includes?(i) ? "nil" : v }.join(", ")}), \"#{cname}\")"
          body << "        next\n      end"
        end
        if %w(vkWaitForFences vkWaitSemaphores vkGetFenceStatus).includes?(cname)
          body << "      return WaitStatus::Timeout if code == VK::TIMEOUT\n      return WaitStatus::NotReady if code == VK::NOT_READY"
        end
        if cname == "vkGetEventStatus"
          body << "      return true if code == VK::EVENT_SET\n      return false if code == VK::EVENT_RESET"
        end
        if %w(vkAcquireNextImageKHR vkAcquireNextImage2KHR).includes?(cname)
          body << "      acquisition.submitted if code == VK::SUCCESS || code == VK::SUBOPTIMAL_KHR\n      return AcquiredImage.new(output_#{output_indices.first}, code == VK::SUBOPTIMAL_KHR) if code == VK::SUCCESS || code == VK::SUBOPTIMAL_KHR"
        end
        if cname == "vkQueuePresentKHR"
          body << "      retain_presentation(present_info)\n      present_info.read_results\n      return code == VK::SUBOPTIMAL_KHR if code == VK::SUCCESS || code == VK::SUBOPTIMAL_KHR"
        end
        if %w(vkCreateGraphicsPipelines vkCreateComputePipelines).includes?(cname)
          body << "      if code != VK::SUCCESS\n        values_#{output_indices.first}.each { |pipeline| VK.destroy_pipeline(to_unsafe, pipeline, (allocator ? allocator.to_unsafe : Pointer(VK::AllocationCallbacks).null)) unless pipeline == 0 }\n      end"
        end
        body << "      Native.check(code, \"#{cname}\")"
      elsif result == "Void"
        body << "      #{call}"
      else
        body << "      result = #{call}"
      end
      output_arrays.each do |i, count|
        body << "      values_#{i} = values_#{i}.first(#{count}.to_i)" unless count_indices.empty?
      end
      if cname.starts_with?("vkDestroy") || cname == "vkFreeMemory"
        target_index = types.each_index.to_a.select { |i| @handles.includes?(types[i]) }.last
        target = target_index == 0 && receiver ? "self" : names[target_index]
        body.unshift("      return if #{target}.try(&.destroyed?)")
        body.unshift("      allocator ||= #{target}.try(&.allocator)")
        body << "      #{target}.try(&.released!)"
      end
      if %w(vkFreeDescriptorSets vkFreeCommandBuffers).includes?(cname)
        body << "      #{names.last}.each(&.released!)"
      end
      returns = if cname == "vkAcquireNextImageKHR"
                  "raise Error.new(code, \"vkAcquireNextImageKHR\")"
                elsif output_values.size == 1
                  output_values[0]
                elsif output_values.size > 1
                  "{#{output_values.join(", ")}}"
                elsif %w(vkWaitForFences vkWaitSemaphores vkGetFenceStatus).includes?(cname)
                  "WaitStatus::Ready"
                elsif result == "Void" || result == "Result"
                  "nil"
                elsif result.starts_with?("PFN_")
                  "!result.pointer.null?"
                else
                  "result"
                end
      public_method = "supports_command?" if result.starts_with?("PFN_")
      body << "      #{count_indices.empty? ? "" : "return "}#{returns}"
      body << "      end" unless count_indices.empty?
      safe_args = (declarations + optional).map { |arg| arg.split(" : ")[0] }
      retained_args = safe_args.reject { |arg| arg == "allocator" }
      if receiver == "CommandBuffer" && cname.starts_with?("vkCmd")
        retained_args.reverse_each { |arg| body.unshift("      retain(#{arg})") }
      end
      if %w(vkBeginCommandBuffer vkResetCommandBuffer).includes?(cname)
        body.insert(body.size - 1, "      clear_references")
        body.insert(body.size - 1, "      retain(begin_info)") if cname == "vkBeginCommandBuffer"
      end
      body.insert(body.size - 1, "      descriptor_pool.invalidate_children") if cname == "vkResetDescriptorPool"
      if %w(vkBindBufferMemory vkBindImageMemory).includes?(cname)
        body.insert(body.size - 1, "      #{names[1]}.retain(memory)")
      end
      if %w(vkBindBufferMemory2 vkBindImageMemory2).includes?(cname)
        resource = cname == "vkBindBufferMemory2" ? "buffer" : "image"
        body.insert(body.size - 1, "      bind_infos.each { |info| info.#{resource}.not_nil!.retain(info.memory) }")
      end
      if cname == "vkUpdateDescriptorSets"
        body.insert(body.size - 1, "      descriptor_writes.each { |write| write.dst_set.not_nil!.retain(write) }\n      descriptor_copies.each { |copy| copy.dst_set.not_nil!.retain(copy.src_set) }")
      end
      pending = %w(vkQueueSubmit vkQueueSubmit2 vkQueueBindSparse).includes?(cname)
      if pending
        body.insert(1, "      pending = prepare_submission(#{cname == "vkQueueBindSparse" ? "bind_info" : "submits"}, fence)")
        body.map! { |line| line.gsub("(fence ? fence.to_unsafe : VK::Fence.new(0_u64))", "(fence ? fence.to_unsafe : pending.to_unsafe)") }
        check_index = body.index { |line| line == "      Native.check(code, \"#{cname}\")" }.not_nil!
        body.insert(check_index + 1, "      pending.submitted")
      end
      if %w(vkQueueWaitIdle vkDeviceWaitIdle).includes?(cname)
        body.insert(body.size - 1, "      #{receiver == "Queue" ? "completed!" : "queues_completed!"}")
      end
      if cname == "vkAcquireNextImageKHR"
        body.insert(0, "      acquisition = swapchain.prepare_acquisition(semaphore, fence)")
        body.map! { |line| line.gsub("(fence ? fence.to_unsafe : VK::Fence.new(0_u64))", "acquisition.to_unsafe") }
      end
      after = [] of String
      after << "      pending.try { |value| value.finish unless value.submitted? }" if pending
      after << "      acquisition.try { |value| value.finish unless value.submitted? }" if cname == "vkAcquireNextImageKHR"
      owners = (receiver ? ["self"] : [] of String) + safe_args + input_names.select(&.starts_with?("native_"))
      after << "      Native.keep_alive({#{owners.join(", ")}})" unless owners.empty?
      definition = "    # #{cname}\n    def #{receiver ? "" : "self."}#{public_method}(#{(declarations + optional).join(", ")})\n#{body.join("\n")}\n    ensure\n#{after.join("\n")}\n    end"
      @checks << "#{receiver ? "sample(#{receiver})" : "Vulkan"}.#{public_method}(#{declarations.map { |arg| "sample(#{arg.split(" : ")[1]})" }.join(", ")}) if ARGV.includes?(#{cname.inspect})"
      (receiver ? methods[receiver] : globals) << definition
    end
    lines = ["# Generated object methods. Native pointers are confined to implementation bodies.", "module Vulkan"]
    @handles.each do |name|
      lines << "  class #{name} < Resource\n    def initialize(@native : VK::#{name}, owner : Resource? = nil, allocator : HostAllocator? = nil, *, owned : Bool = false)\n      initialize_resource(owner, allocator, owned ? self.class.release_action(@native, owner, allocator) : nil)\n    end\n    def to_unsafe : VK::#{name}\n      ensure_alive!\n      @native\n    end\n    # :nodoc:\n    def self.release_action(native : VK::#{name}, owner : Resource?, allocator : HostAllocator?) : Proc(Nil)?\n      #{release_action(name)}\n    end"
      lines << "    # :nodoc:\n    property? individual_free = false" if name == "DescriptorPool"
      lines.concat(methods[name]) << "  end"
    end
    lines.concat(globals) << "end\n"
    lines.join("\n")
  end

  def generate
    File.write(@base / "src/vulkan/types.cr", generate_records)
    File.write(@base / "src/vulkan/api.cr", generate_commands)
    if check_path = ENV["VULKAN_TYPECHECK_OUTPUT"]?
      File.write(check_path, "require \"vulkan\"\nmodule Vulkan\n" + File.read(@base / "tools/typecheck_support.cr") + "\n" + @checks.join("\n") + "\nend\n")
    end
    run("crystal", ["tool", "format", (@base / "src/vulkan/types.cr").to_s, (@base / "src/vulkan/api.cr").to_s])
  end
end

VulkanAPI.new(ARGV[0]? || abort("Usage: crystal run tools/generate_api.cr -- AST.json")).generate
