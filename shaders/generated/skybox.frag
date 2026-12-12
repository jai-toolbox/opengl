#version 330 core
// Generated from Jai procedure skybox_fragment_shader.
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
in vec3 passthrough_cubemap_direction;
layout(location=0) out vec4 gpu_rendering_pipeline_stage_attachment_color;
uniform TextureUnitSamplerCube skybox_cubemap;
uniform float exposure;

float jai_srgb_encode_component(float linear) {
    if ((linear <= 0.0031308)) {
        return (linear * 12.92);
    }
    return ((1.055 * pow(linear, (1.0 / 2.4))) - 0.055);
}

vec3 jai_linear_to_srgb(vec3 value) {
    return vec3(jai_srgb_encode_component(value.x), jai_srgb_encode_component(value.y), jai_srgb_encode_component(value.z));
}

vec3 jai_aces_fitted(vec3 value) {
    vec3 color = max(value, vec3(0.0));
    vec3 working = vec3(dot(vec3(0.59719, 0.35458, 0.04823), color), dot(vec3(0.07600, 0.90834, 0.01566), color), dot(vec3(0.02840, 0.13383, 0.83777), color));
    vec3 numerator = ((working * (working + vec3(0.0245786, 0.0245786, 0.0245786))) - vec3(0.000090537, 0.000090537, 0.000090537));
    vec3 denominator = ((working * ((working * 0.983729) + vec3(0.4329510, 0.4329510, 0.4329510))) + vec3(0.238081, 0.238081, 0.238081));
    vec3 fitted = (numerator / denominator);
    vec3 display = vec3(dot(vec3(1.60475, -(0.53108), -(0.07367)), fitted), dot(vec3(-(0.10208), 1.10813, -(0.00605)), fitted), dot(vec3(-(0.00327), -(0.07276), 1.07602), fitted));
    return clamp(display, 0.0, 1.0);
}

vec3 jai_tone_map_aces_to_srgb(vec3 value) {
    return jai_linear_to_srgb(jai_aces_fitted(value));
}

void main() {
    vec3 color = max(texture(skybox_cubemap, passthrough_cubemap_direction).xyz, vec3(0.0));
    color = jai_tone_map_aces_to_srgb((color * exposure));
    gpu_rendering_pipeline_stage_attachment_color = vec4(color.x, color.y, color.z, 1.0);
}
