all: compute.spv
compute.spv: compute.comp
	glslangValidator -V --target-env vulkan1.1 -o $@ $<
