#version 330 core
// Generated from Jai procedure deferred_geometry_fragment_shader.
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
in vec3 passthrough_world_space_position;
in vec3 passthrough_tint_rgb;
in vec3 passthrough_surface_normal;
layout(location=0) out vec3 gpu_rendering_pipeline_stage_attachment_position_texture;
layout(location=1) out vec3 gpu_rendering_pipeline_stage_attachment_normal_texture;
layout(location=2) out vec4 gpu_rendering_pipeline_stage_attachment_color_texture;

void main() {
    gpu_rendering_pipeline_stage_attachment_position_texture = passthrough_world_space_position;
    gpu_rendering_pipeline_stage_attachment_normal_texture = normalize(passthrough_surface_normal);
    gpu_rendering_pipeline_stage_attachment_color_texture = vec4(passthrough_tint_rgb.x, passthrough_tint_rgb.y, passthrough_tint_rgb.z, 1.0);
}
