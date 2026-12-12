#version 330 core
// Generated from Jai procedure text_fragment_shader.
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
in vec2 passthrough_uv;
in vec4 passthrough_tint_rgba;
layout(location=0) out vec4 gpu_rendering_pipeline_stage_attachment_color;
uniform TextureUnitSampler2D texture_sampler;
uniform float screen_pixels_per_distance_range;

void main() {
    vec4 texel = texture(texture_sampler, passthrough_uv);
    float distance = max(min(texel.x, texel.y), min(max(texel.x, texel.y), texel.z));
    float coverage = clamp(((screen_pixels_per_distance_range * (distance - 0.5)) + 0.5), 0.0, 1.0);
    gpu_rendering_pipeline_stage_attachment_color = vec4(passthrough_tint_rgba.x, passthrough_tint_rgba.y, passthrough_tint_rgba.z, (passthrough_tint_rgba.w * coverage));
}
