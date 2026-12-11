#version 330 core
// Generated from Jai procedure ui_image_vertex_shader.
// GLSL source 1 is tbx/virtual_gpu_rendering/glsl/better_api.glsl.
#line 1 1
// These macros give the native GLSL sampler types more descriptive names.
// They are naming aliases. A sampler uniform holds a texture-unit index,
// and its sampler type selects the matching target binding on that unit.
#ifndef TBX_BETTER_API_GLSL
#define TBX_BETTER_API_GLSL
#define TextureUnitSampler1D sampler1D
#define TextureUnitSampler2D sampler2D
#define TextureUnitSampler3D sampler3D
#define TextureUnitSampler2DArray sampler2DArray
#define TextureUnitSamplerCube samplerCube
#define TextureUnitSamplerCubeArray samplerCubeArray
#define TextureUnitSamplerBuffer samplerBuffer
#endif

#line 3 0
in vec3 position;
in vec4 passthrough_rgba_color;
in vec2 passthrough_texture_coordinate;
out vec4 passthrough_tint;
out vec2 passthrough_uv;

void main() {
    gl_Position = vec4(position.x, position.y, 0.0, 1.0);
    passthrough_tint = passthrough_rgba_color;
    passthrough_uv = passthrough_texture_coordinate;
}
