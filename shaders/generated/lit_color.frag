#version 330 core
// Generated from Jai procedure lit_color_fragment_shader.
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
in vec3 passthrough_surface_normal;
in vec3 passthrough_tint;
layout(location=0) out vec4 gpu_rendering_pipeline_stage_attachment_color;
uniform vec3 light_direction;
uniform float ambient;

void main() {
    vec3 n = normalize(passthrough_surface_normal);
    vec3 l = normalize(light_direction);
    float diffuse = max(dot(n, l), 0.0);
    float intensity = clamp((ambient + (diffuse * (1.0 - ambient))), 0.0, 1.0);
    vec3 color = (passthrough_tint * intensity);
    gpu_rendering_pipeline_stage_attachment_color = vec4(color.x, color.y, color.z, 1.0);
}
