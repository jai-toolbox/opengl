#version 330 core
// Generated from Jai procedure hdr_tone_fragment_shader.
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
layout(location=0) out vec4 gpu_rendering_pipeline_stage_attachment_color;
uniform TextureUnitSampler2D hdr_scene_texture;
uniform TextureUnitSampler2D bloom_texture;
uniform bool enable_bloom;
uniform float bloom_strength;
uniform float exposure;
uniform int output_mode;

float jai_srgb_encode_component(float linear) {
    if ((linear <= 0.0031308)) {
        return (linear * 12.92);
    }
    return ((1.055 * pow(linear, (1.0 / 2.4))) - 0.055);
}

vec3 jai_linear_to_srgb(vec3 value) {
    return vec3(jai_srgb_encode_component(value.x), jai_srgb_encode_component(value.y), jai_srgb_encode_component(value.z));
}

void main() {
    vec3 color = texture(hdr_scene_texture, passthrough_uv).xyz;
    if (enable_bloom) {
        color += (texture(bloom_texture, passthrough_uv).xyz * bloom_strength);
    }
    color = max((color * exposure), vec3(0.0));
    if ((output_mode == 0)) {
        color = (vec3(1.0, 1.0, 1.0) - exp(-(color)));
    }
    color = jai_linear_to_srgb(color);
    gpu_rendering_pipeline_stage_attachment_color = vec4(color.x, color.y, color.z, 1.0);
}
