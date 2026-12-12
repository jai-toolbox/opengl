#version 330 core
// Generated from Jai procedure light_baked_capture_fragment_shader.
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
struct Light_Baked_Surface {
    vec3 base_color;
    vec3 emissive;
    float alpha;
    float alpha_mode;
    float alpha_cutoff;
    float metallic;
    float roughness;
    float ambient_occlusion;
};
struct GLSL_Fragment_Shader_Input_Built_In_Variables {
    vec4 fragment_coord;
    bool front_facing;
    vec2 point_coord;
};
struct Shader_Vector2_Gradient {
    vec2 value;
    vec2 dx;
    vec2 dy;
};
struct GLSL_Flat_Interpolation_Fields {
    int jai_empty_marker;
};
struct Light_Baked_Material_Varyings {
    GLSL_Flat_Interpolation_Fields interpolation;
    vec4 base_factor;
    vec4 material_values;
    vec3 emission_factor;
    vec2 alpha_settings;
    uint base_page;
    uint base_bounds;
    uint normal_page;
    uint normal_bounds;
    uint metallic_page;
    uint metallic_bounds;
    uint occlusion_page;
    uint occlusion_bounds;
    uint emission_page;
    uint emission_bounds;
    uint lightmap_atlas;
};
struct Light_Baked_Fragment_Input {
    GLSL_Fragment_Shader_Input_Built_In_Variables gpu;
    vec3 world_position;
    vec3 world_normal;
    vec4 world_tangent;
    Shader_Vector2_Gradient base_uv;
    Shader_Vector2_Gradient normal_uv;
    Shader_Vector2_Gradient metallic_uv;
    Shader_Vector2_Gradient occlusion_uv;
    Shader_Vector2_Gradient emission_uv;
    vec2 lightmap_uv;
    Light_Baked_Material_Varyings material;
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
layout(location=0) out vec4 gpu_rendering_pipeline_stage_attachment_color;
uniform TextureUnitSampler2DArray packed_textures;
uniform TextureUnitSampler1D packed_texture_bounding_boxes;
uniform float packed_texture_max_mip_level;
uniform TextureUnitSampler2DArray lightmap_textures;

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

float jai_srgb_decode_component(float encoded) {
    if ((encoded <= 0.04045)) {
        return (encoded / 12.92);
    }
    return pow(((encoded + 0.055) / 1.055), 2.4);
}

vec3 jai_srgb_to_linear(vec3 value) {
    return vec3(jai_srgb_decode_component(value.x), jai_srgb_decode_component(value.y), jai_srgb_decode_component(value.z));
}

Light_Baked_Surface jai_sample_light_baked_surface(TextureUnitSampler2DArray textures, TextureUnitSampler1D boxes, float max_mip, Light_Baked_Fragment_Input jai_var_input) {
    vec4 base = jai_light_baked_texture(textures, boxes, max_mip, jai_var_input.base_uv, jai_var_input.material.base_page, jai_var_input.material.base_bounds, vec4(1.0, 1.0, 1.0, 1.0));
    vec4 metallic = jai_light_baked_texture(textures, boxes, max_mip, jai_var_input.metallic_uv, jai_var_input.material.metallic_page, jai_var_input.material.metallic_bounds, vec4(1.0, 1.0, 1.0, 1.0));
    vec4 occlusion = jai_light_baked_texture(textures, boxes, max_mip, jai_var_input.occlusion_uv, jai_var_input.material.occlusion_page, jai_var_input.material.occlusion_bounds, vec4(1.0, 1.0, 1.0, 1.0));
    vec4 emission = jai_light_baked_texture(textures, boxes, max_mip, jai_var_input.emission_uv, jai_var_input.material.emission_page, jai_var_input.material.emission_bounds, vec4(1.0, 1.0, 1.0, 1.0));
    Light_Baked_Surface result;
    result.base_color = jai_var_input.material.base_factor.xyz;
    if ((jai_var_input.material.base_page != 0xffffffffu)) {
        result.base_color = (jai_srgb_to_linear(base.xyz) * jai_var_input.material.base_factor.xyz);
    }
    result.emissive = jai_var_input.material.emission_factor;
    if ((jai_var_input.material.emission_page != 0xffffffffu)) {
        result.emissive = (jai_srgb_to_linear(emission.xyz) * jai_var_input.material.emission_factor);
    }
    result.alpha = (base.w * jai_var_input.material.base_factor.w);
    result.alpha_mode = jai_var_input.material.alpha_settings.x;
    result.alpha_cutoff = jai_var_input.material.alpha_settings.y;
    result.metallic = clamp((metallic.z * jai_var_input.material.material_values.x), 0.0, 1.0);
    result.roughness = clamp((metallic.y * jai_var_input.material.material_values.y), 0.04, 1.0);
    result.ambient_occlusion = mix(1.0, clamp(occlusion.x, 0.0, 1.0), clamp(jai_var_input.material.material_values.w, 0.0, 1.0));
    return result;
}

vec3 jai_sample_lightmap_irradiance(TextureUnitSampler2DArray lightmaps, vec2 uv, uint atlas) {
    vec2 coordinate = clamp(uv, 0.0, 1.0);
    return max(texture(lightmaps, vec3(coordinate.x, coordinate.y, float(atlas))).xyz, vec3(0.0));
}

void main() {
    Shader_Vector2_Gradient gradient_base_uv = Shader_Vector2_Gradient(passthrough_base_uv, dFdx(passthrough_base_uv), dFdy(passthrough_base_uv));
    Shader_Vector2_Gradient gradient_normal_uv = Shader_Vector2_Gradient(passthrough_normal_uv, dFdx(passthrough_normal_uv), dFdy(passthrough_normal_uv));
    Shader_Vector2_Gradient gradient_metallic_uv = Shader_Vector2_Gradient(passthrough_metallic_uv, dFdx(passthrough_metallic_uv), dFdy(passthrough_metallic_uv));
    Shader_Vector2_Gradient gradient_occlusion_uv = Shader_Vector2_Gradient(passthrough_occlusion_uv, dFdx(passthrough_occlusion_uv), dFdy(passthrough_occlusion_uv));
    Shader_Vector2_Gradient gradient_emission_uv = Shader_Vector2_Gradient(passthrough_emission_uv, dFdx(passthrough_emission_uv), dFdy(passthrough_emission_uv));
    bool jai_fragment_discarded = false;
    Light_Baked_Fragment_Input jai_var_input;
    jai_var_input.gpu.fragment_coord = gl_FragCoord;
    jai_var_input.gpu.front_facing = gl_FrontFacing;
    jai_var_input.gpu.point_coord = gl_PointCoord;
    jai_var_input.world_position = passthrough_world_position;
    jai_var_input.world_normal = passthrough_world_normal;
    jai_var_input.world_tangent = passthrough_world_tangent;
    jai_var_input.base_uv = gradient_base_uv;
    jai_var_input.normal_uv = gradient_normal_uv;
    jai_var_input.metallic_uv = gradient_metallic_uv;
    jai_var_input.occlusion_uv = gradient_occlusion_uv;
    jai_var_input.emission_uv = gradient_emission_uv;
    jai_var_input.lightmap_uv = passthrough_lightmap_uv;
    jai_var_input.material.base_factor = passthrough_base_factor;
    jai_var_input.material.material_values = passthrough_material_values;
    jai_var_input.material.emission_factor = passthrough_emission_factor;
    jai_var_input.material.alpha_settings = passthrough_alpha_settings;
    jai_var_input.material.base_page = passthrough_base_page;
    jai_var_input.material.base_bounds = passthrough_base_bounds;
    jai_var_input.material.normal_page = passthrough_normal_page;
    jai_var_input.material.normal_bounds = passthrough_normal_bounds;
    jai_var_input.material.metallic_page = passthrough_metallic_page;
    jai_var_input.material.metallic_bounds = passthrough_metallic_bounds;
    jai_var_input.material.occlusion_page = passthrough_occlusion_page;
    jai_var_input.material.occlusion_bounds = passthrough_occlusion_bounds;
    jai_var_input.material.emission_page = passthrough_emission_page;
    jai_var_input.material.emission_bounds = passthrough_emission_bounds;
    jai_var_input.material.lightmap_atlas = passthrough_lightmap_atlas;
    jai_var_input.material.interpolation.jai_empty_marker = 0;
    Light_Baked_Surface surface = jai_sample_light_baked_surface(packed_textures, packed_texture_bounding_boxes, packed_texture_max_mip_level, jai_var_input);
    if (((surface.alpha_mode == 1.0) && (surface.alpha < surface.alpha_cutoff))) {
        jai_fragment_discarded = true;
        if (jai_fragment_discarded) discard;
        return;
    }
    vec3 diffuse = (surface.base_color * (1.0 - surface.metallic));
    vec3 specular = mix(vec3(0.04, 0.04, 0.04), surface.base_color, surface.metallic);
    vec3 capture = (diffuse + (specular * 0.45));
    vec3 hdr = (((jai_sample_lightmap_irradiance(lightmap_textures, jai_var_input.lightmap_uv, jai_var_input.material.lightmap_atlas) * capture) * surface.ambient_occlusion) + surface.emissive);
    hdr = max(hdr, vec3(0.0));
    gpu_rendering_pipeline_stage_attachment_color = vec4(hdr.x, hdr.y, hdr.z, surface.alpha);
    if (jai_fragment_discarded) discard;
}
