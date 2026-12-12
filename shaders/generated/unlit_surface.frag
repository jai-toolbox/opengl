#version 330 core
// Generated from Jai procedure unlit_fragment_shader.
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
struct Shader_Vector2_Gradient {
    vec2 value;
    vec2 dx;
    vec2 dy;
};
in vec2 passthrough_surface_uv;
flat in vec4 passthrough_base_factor;
flat in vec2 passthrough_alpha_settings;
flat in ivec2 passthrough_binding;
layout(location=0) out vec4 gpu_rendering_pipeline_stage_attachment_color;
uniform TextureUnitSampler2DArray packed_textures;
uniform TextureUnitSampler1D packed_texture_bounding_boxes;
uniform float packed_texture_max_mip_level;
uniform int coverage_pass;
uniform bool legacy_display;
uniform vec3 legacy_emission;

vec4 jai_sample_packed_color(TextureUnitSampler2DArray textures, TextureUnitSampler1D boxes, float max_mip, Shader_Vector2_Gradient tc, int page, int box, vec4 fallback) {
    if (((page < 0) || (box < 0))) {
        return fallback;
    }
    vec4 bounds = texture(boxes, (float(box) / 1024.0));
    ivec3 size = textureSize(textures, 0);
    vec2 atlas = vec2(float(size.x), float(size.y));
    vec2 gx = (tc.dx * bounds.zw);
    vec2 gy = (tc.dy * bounds.zw);
    vec2 px = (gx * atlas);
    vec2 py = (gy * atlas);
    float footprint = max(dot(px, px), dot(py, py));
    float requested = max(float((0.5 * log2(max(footprint, 1.0)))), 0.0);
    vec2 source_size = max((bounds.zw * atlas), vec2(1.0, 1.0));
    float region_mip = floor(log2(min(source_size.x, source_size.y)));
    float mip = min(ceil(requested), min(region_mip, max_mip));
    vec2 packed_uv = (bounds.xy + (fract(tc.value) * bounds.zw));
    vec2 inset = ((vec2(0.5, 0.5) * exp2(mip)) / atlas);
    packed_uv = clamp(packed_uv, (bounds.xy + inset), ((bounds.xy + bounds.zw) - inset));
    float scale = exp2(min(float((mip - requested)), 0.0));
    return textureGrad(textures, vec3(packed_uv.x, packed_uv.y, float(page)), (gx * scale), (gy * scale));
}

float jai_srgb_decode_component(float encoded) {
    if ((encoded <= 0.04045)) {
        return (encoded / 12.92);
    }
    return pow(((encoded + 0.055) / 1.055), 2.4);
}

vec3 jai_srgb_to_linear(vec3 value) {
    return vec3(jai_srgb_decode_component(value.x), jai_srgb_decode_component(value.y), jai_srgb_decode_component(value.z));
}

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
    Shader_Vector2_Gradient gradient_surface_uv = Shader_Vector2_Gradient(passthrough_surface_uv, dFdx(passthrough_surface_uv), dFdy(passthrough_surface_uv));
    bool jai_fragment_discarded = false;
    vec4 image = jai_sample_packed_color(packed_textures, packed_texture_bounding_boxes, packed_texture_max_mip_level, gradient_surface_uv, passthrough_binding.x, passthrough_binding.y, vec4(1.0, 1.0, 1.0, 1.0));
    float alpha = (image.w * passthrough_base_factor.w);
    if (((passthrough_alpha_settings.x == 1.0) && (alpha < passthrough_alpha_settings.y))) {
        jai_fragment_discarded = true;
        if (jai_fragment_discarded) discard;
        return;
    }
    float coverage = 1.0;
    if ((passthrough_alpha_settings.x == 2.0)) {
        coverage = clamp(alpha, 0.0, 1.0);
    }
    if (((coverage_pass == 1) && (coverage < 1.0))) {
        jai_fragment_discarded = true;
        if (jai_fragment_discarded) discard;
        return;
    }
    if (((coverage_pass == 2) && ((coverage <= 0.0) || (coverage >= 1.0)))) {
        jai_fragment_discarded = true;
        if (jai_fragment_discarded) discard;
        return;
    }
    if (((passthrough_alpha_settings.x == 2.0) && (coverage <= 0.0))) {
        jai_fragment_discarded = true;
        if (jai_fragment_discarded) discard;
        return;
    }
    vec3 linear = image.xyz;
    if ((passthrough_binding.x >= 0)) {
        linear = jai_srgb_to_linear(linear);
    }
    linear = max((linear * passthrough_base_factor.xyz), vec3(0.0));
    if (legacy_display) {
        linear = jai_tone_map_aces_to_srgb((linear + legacy_emission));
    } else {
        linear = jai_linear_to_srgb(linear);
    }
    gpu_rendering_pipeline_stage_attachment_color = vec4(linear.x, linear.y, linear.z, coverage);
    if (jai_fragment_discarded) discard;
}
