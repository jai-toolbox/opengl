#version 330 core
// Generated from Jai procedure light_baked_depth_fragment_shader.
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
in vec3 passthrough_world_position;
in vec3 passthrough_world_normal;
in vec4 passthrough_world_tangent;
in vec2 passthrough_base_uv;
in vec2 passthrough_normal_uv;
in vec2 passthrough_metallic_uv;
in vec2 passthrough_occlusion_uv;
in vec2 passthrough_emission_uv;
in vec2 passthrough_lightmap_uv;
flat in vec4 passthrough_base_factor;
flat in vec4 passthrough_material_values;
flat in vec3 passthrough_emission_factor;
flat in vec2 passthrough_alpha_settings;
flat in uint passthrough_base_page;
flat in uint passthrough_base_bounds;
flat in uint passthrough_normal_page;
flat in uint passthrough_normal_bounds;
flat in uint passthrough_metallic_page;
flat in uint passthrough_metallic_bounds;
flat in uint passthrough_occlusion_page;
flat in uint passthrough_occlusion_bounds;
flat in uint passthrough_emission_page;
flat in uint passthrough_emission_bounds;
flat in uint passthrough_lightmap_atlas;
uniform TextureUnitSampler2DArray packed_textures;
uniform TextureUnitSampler1D packed_texture_bounding_boxes;
uniform float packed_texture_max_mip_level;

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

vec4 jai_light_baked_texture(TextureUnitSampler2DArray textures, TextureUnitSampler1D boxes, float max_mip, Shader_Vector2_Gradient uv, uint page, uint bounds, vec4 fallback) {
    if (((page == 0xffffffffu) || (bounds == 0xffffffffu))) {
        return fallback;
    }
    return jai_sample_packed_color(textures, boxes, max_mip, uv, int(page), int(bounds), fallback);
}

void main() {
    Shader_Vector2_Gradient gradient_base_uv = Shader_Vector2_Gradient(passthrough_base_uv, dFdx(passthrough_base_uv), dFdy(passthrough_base_uv));
    Shader_Vector2_Gradient gradient_normal_uv = Shader_Vector2_Gradient(passthrough_normal_uv, dFdx(passthrough_normal_uv), dFdy(passthrough_normal_uv));
    Shader_Vector2_Gradient gradient_metallic_uv = Shader_Vector2_Gradient(passthrough_metallic_uv, dFdx(passthrough_metallic_uv), dFdy(passthrough_metallic_uv));
    Shader_Vector2_Gradient gradient_occlusion_uv = Shader_Vector2_Gradient(passthrough_occlusion_uv, dFdx(passthrough_occlusion_uv), dFdy(passthrough_occlusion_uv));
    Shader_Vector2_Gradient gradient_emission_uv = Shader_Vector2_Gradient(passthrough_emission_uv, dFdx(passthrough_emission_uv), dFdy(passthrough_emission_uv));
    bool jai_fragment_discarded = false;
    if ((passthrough_alpha_settings.x != 1.0)) {
        if (jai_fragment_discarded) discard;
        return;
    }
    vec4 base = jai_light_baked_texture(packed_textures, packed_texture_bounding_boxes, packed_texture_max_mip_level, gradient_base_uv, passthrough_base_page, passthrough_base_bounds, vec4(1.0, 1.0, 1.0, 1.0));
    if (((base.w * passthrough_base_factor.w) < passthrough_alpha_settings.y)) {
        jai_fragment_discarded = true;
    }
    if (jai_fragment_discarded) discard;
}
