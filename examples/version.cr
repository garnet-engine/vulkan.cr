# Prints the Vulkan loader's instance version. Needs only the loader, no device.
require "../src/vulkan"

version = Vulkan.enumerate_instance_version
major = version >> 22 & 0x7f
minor = version >> 12 & 0x3ff
patch = version & 0xfff
puts "Vulkan instance version #{major}.#{minor}.#{patch}"
