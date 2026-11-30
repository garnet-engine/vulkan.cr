# Compare sizes, alignments and every field offset with Vulkan C headers.
# CC and CPPFLAGS select the C compiler and SDK include paths.
require "./support"
require "file_utils"
include GeneratorSupport

base = Path[__DIR__].parent
source = File.read(base / "src/lib_vulkan.cr")
records = source.scan(/  (?:struct|union) (\w+)\n(.*?)\n  end/m).map { |m| m[1] }
c = ["#include <vulkan/vulkan.h>", "#include <stdio.h>", "#include <stddef.h>", "int main(void) {"]
crystal = ["require \"lib_vulkan\""]
records.each do |name|
  c << "printf(\"#{name} %zu %zu\\n\",sizeof(Vk#{name}),_Alignof(Vk#{name}));"
  crystal << "puts \"#{name} \#{sizeof(LibVulkan::#{name})} \#{alignof(LibVulkan::#{name})}\""
end
temp = Path[File.tempname("vulkan-abi-", nil)]
Dir.mkdir(temp)
begin
  header = temp / "headers.c"
  File.write(header, "#include <vulkan/vulkan.h>\n")
  compiler = Process.parse_arguments(ENV["CC"]? || "clang")
  flags = Process.parse_arguments(ENV["CPPFLAGS"]? || "-I/usr/local/include -I/opt/homebrew/include")
  ast = JSON.parse(capture(compiler[0], compiler[1..] + flags + ["-Xclang", "-ast-dump=json", "-fsyntax-only", header.to_s]))
  declarations = {} of String => Node
  ast["inner"].as_a.each do |node|
    if str(node, "kind") == "RecordDecl" && node["completeDefinition"]?.try(&.as_bool)
      declarations[str(node, "name")] = node
    end
  end
  records.each do |name|
    children(declarations["Vk" + name]).each do |field|
      next unless str(field, "kind") == "FieldDecl"
      spelling = str(field, "name")
      key = "#{name}.#{spelling}"
      c << "printf(\"#{key} %zu\\n\",offsetof(Vk#{name},#{spelling}));"
      crystal << "puts \"#{key} \#{offsetof(LibVulkan::#{name}, @#{snake(spelling)})}\""
    end
  end
  c << "return 0; }"
  File.write(temp / "probe.c", c.join("\n"))
  File.write(temp / "probe.cr", crystal.join("\n"))
  run(compiler[0], compiler[1..] + flags + [(temp / "probe.c").to_s, "-o", (temp / "c").to_s])
  env = {"CRYSTAL_PATH"      => capture("crystal", ["env", "CRYSTAL_PATH"]).strip + ":" + (base / "src").to_s,
         "CRYSTAL_CACHE_DIR" => (temp / "cache").to_s}
  args = ["build", (temp / "probe.cr").to_s, "-o", (temp / "cr").to_s,
          "--link-flags=-L/usr/local/lib -L/opt/homebrew/lib -Wl,-rpath,/usr/local/lib"]
  capture("crystal", args, env)
  expected = capture((temp / "c").to_s, [] of String)
  actual = capture((temp / "cr").to_s, [] of String)
  unless expected == actual
    STDERR.puts "Vulkan ABI mismatch. C SDK:\n#{expected}\nCrystal:\n#{actual}"
    exit 1
  end
  puts "#{records.size} Vulkan records: sizes, alignments and all field offsets match the C SDK"
ensure
  FileUtils.rm_rf(temp)
end
