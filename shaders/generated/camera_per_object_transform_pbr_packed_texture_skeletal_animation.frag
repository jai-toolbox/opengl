#version 330 core
// Generated from Jai procedure packed_pbr_fragment_shader.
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
struct Packed_PBR_Direct {
    vec3 diffuse;
    vec3 specular;
};
struct Packed_PBR_Point_Light {
    vec3 position;
    vec3 color;
    float intensity;
    float range;
    bool enabled;
};
struct Packed_PBR_Spot_Light {
    vec3 position;
    vec3 direction;
    vec3 color;
    float intensity;
    float inner_cos;
    float outer_cos;
    float range;
    bool enabled;
};
struct Packed_PBR_Directional_Light {
    vec3 direction;
    vec3 color;
    float intensity;
    bool enabled;
};
struct Shader_Vector4_Gradient {
    vec4 value;
    vec4 dx;
    vec4 dy;
};
in vec3 passthrough_world_position;
in vec3 passthrough_world_normal;
in vec4 passthrough_world_tangent;
in vec4 passthrough_combined_uv0;
in vec4 passthrough_combined_uv1;
in vec2 passthrough_specular_uv;
in vec4 passthrough_light_clip_position;
flat in vec4 passthrough_base_factor;
flat in vec4 passthrough_material_values;
flat in vec4 passthrough_specular_values;
flat in vec2 passthrough_alpha_settings;
flat in ivec2 passthrough_base_binding;
flat in ivec2 passthrough_normal_binding;
flat in ivec2 passthrough_metallic_binding;
flat in ivec2 passthrough_occlusion_binding;
flat in int passthrough_material_slot;
layout(location=0) out vec4 gpu_rendering_pipeline_stage_attachment_color;
uniform TextureUnitSampler2DArray packed_textures;
uniform TextureUnitSampler1D packed_texture_bounding_boxes;
uniform float packed_texture_max_mip_level;
uniform TextureUnitSamplerBuffer surface_materials;
uniform Packed_PBR_Point_Light lights[16];
uniform int num_active_lights;
uniform Packed_PBR_Spot_Light spot_lights[16];
uniform int num_active_spot_lights;
uniform vec3 camera_position;
uniform TextureUnitSamplerCube reflection_cubemap;
uniform bool use_reflection_cubemap;
uniform float reflection_strength = 1.0;
uniform float reflection_max_mip_level;
uniform TextureUnitSampler2D environment_brdf;
uniform bool use_environment_brdf;
uniform TextureUnitSamplerCube diffuse_irradiance_cubemap;
uniform bool use_diffuse_irradiance_cubemap;
uniform bool skylight_enabled;
uniform vec3 skylight_color = vec3(1.0, 1.0, 1.0);
uniform float skylight_intensity = 1.0;
uniform vec3 skylight_fallback_radiance = vec3(0.03, 0.03, 0.03);
uniform float ambient_strength = 0.03;
uniform TextureUnitSampler2D directional_shadow_map;
uniform bool use_directional_shadow_map;
uniform bool debug_render_normals;
uniform int pbr_transparency_pass;
uniform Packed_PBR_Directional_Light directional_light;
uniform float default_ambient_occlusion = 1.0;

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

float jai_packed_pbr_component(vec4 value, int index) {
    if ((index == 0)) {
        return value.x;
    }
    if ((index == 1)) {
        return value.y;
    }
    if ((index == 2)) {
        return value.z;
    }
    return value.w;
}

vec3 jai_light_baked_normal(vec3 sampled, vec3 world_normal, vec4 world_tangent, float scale) {
    vec3 normal = normalize(world_normal);
    vec3 tangent = normalize((world_tangent.xyz - (normal * dot(normal, world_tangent.xyz))));
    vec3 bitangent = (normalize(cross(normal, tangent)) * world_tangent.w);
    vec3 mapped = ((sampled * 2.0) - vec3(1.0, 1.0, 1.0));
    mapped.x *= scale;
    mapped.y *= scale;
    return normalize((((tangent * mapped.x) + (bitangent * mapped.y)) + (normal * mapped.z)));
}

float jai_packed_pbr_range_fade(float distance, float range) {
    if ((range <= 0.0)) {
        return 1.0;
    }
    float fade = (1.0 - pow((distance / range), 4.0));
    return clamp(fade, 0.0, 1.0);
}

float jai_environment_distribution_ggx(float normal_dot_halfway, float alpha_squared) {
    float pi = 3.1415927;
    float denominator = (((normal_dot_halfway * normal_dot_halfway) * (alpha_squared - 1.0)) + 1.0);
    return (alpha_squared / max(float(((pi * denominator) * denominator)), float(0.0000001)));
}

float jai_packed_pbr_geometry(float no_direction, float roughness) {
    float r = (roughness + 1.0);
    float k = ((r * r) / 8.0);
    return (no_direction / ((no_direction * (1.0 - k)) + k));
}

vec3 jai_packed_pbr_fresnel(float cosine, vec3 f0, vec3 f90) {
    float remaining = (1.0 - cosine);
    remaining = clamp(remaining, 0.0, 1.0);
    return (f0 + ((f90 - f0) * pow(remaining, 5.0)));
}

vec3 jai_packed_pbr_legacy_specular(int model, vec3 normal, vec3 view, vec3 light, vec3 color, float exponent) {
    if (((model == 4) || (dot(normal, light) <= 0.0))) {
        return vec3(0.0);
    }
    float angle = max(dot(normal, normalize((view + light))), 0.0);
    if ((model == 3)) {
        angle = max(dot(((normal * (2.0 * dot(normal, light))) - light), view), 0.0);
    }
    return (color * pow(angle, max(exponent, 0.0001)));
}

Packed_PBR_Direct jai_packed_pbr_direct(vec3 normal, vec3 view, vec3 light, vec3 radiance, vec3 base, vec3 specular_color, float shininess, float metallic, float roughness, vec3 f0, vec3 f90, int model) {
    float pi = 3.1415927;
    vec3 halfway = normalize((view + light));
    float no_view = max(dot(normal, view), 0.0);
    float no_light = max(dot(normal, light), 0.0);
    float no_halfway = max(dot(normal, halfway), 0.0);
    float alpha = (roughness * roughness);
    float distribution = jai_environment_distribution_ggx(no_halfway, (alpha * alpha));
    float geometry = (jai_packed_pbr_geometry(no_view, roughness) * jai_packed_pbr_geometry(no_light, roughness));
    vec3 fresnel = jai_packed_pbr_fresnel(max(dot(halfway, view), 0.0), f0, f90);
    float denominator = (((4.0 * no_view) * no_light) + 0.0001);
    vec3 specular = (fresnel * ((distribution * geometry) / denominator));
    vec3 diffuse = (((vec3(1.0, 1.0, 1.0) - fresnel) * base) * ((1.0 - metallic) / pi));
    float specular_factor = no_light;
    if ((model >= 2)) {
        diffuse = base;
        specular = jai_packed_pbr_legacy_specular(model, normal, view, light, specular_color, shininess);
        specular_factor = 1.0;
    }
    return Packed_PBR_Direct(((diffuse * radiance) * no_light), ((specular * radiance) * specular_factor));
}

float jai_packed_pbr_shadow(bool enabled, TextureUnitSampler2D shadow, vec4 clip, vec3 normal, vec3 light) {
    if (!(enabled)) {
        return 1.0;
    }
    vec3 projected = (((clip.xyz / clip.w) * 0.5) + vec3(0.5, 0.5, 0.5));
    if ((((((projected.x < 0.0) || (projected.x > 1.0)) || (projected.y < 0.0)) || (projected.y > 1.0)) || (projected.z > 1.0))) {
        return 1.0;
    }
    float bias_value = (0.0015 * (1.0 - dot(normal, light)));
    float bias = max(bias_value, 0.0004);
    ivec2 size = textureSize(shadow, 0);
    vec2 texel = vec2((1.0 / float(size.x)), (1.0 / float(size.y)));
    float visibility = 0.0;
    for (int x = -(1), jai_glsl_range_end_2 = 1; x <= jai_glsl_range_end_2; ++x) {
        for (int y = -(1), jai_glsl_range_end_3 = 1; y <= jai_glsl_range_end_3; ++y) {
            vec2 coordinate = (projected.xy + (vec2(float(x), float(y)) * texel));
            float closest = texture(shadow, coordinate).x;
            if (((projected.z - bias) <= closest)) {
                visibility += 1.0;
            }
        }
    }
    return (visibility / 9.0);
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
    Shader_Vector4_Gradient gradient_combined_uv0 = Shader_Vector4_Gradient(passthrough_combined_uv0, dFdx(passthrough_combined_uv0), dFdy(passthrough_combined_uv0));
    Shader_Vector4_Gradient gradient_combined_uv1 = Shader_Vector4_Gradient(passthrough_combined_uv1, dFdx(passthrough_combined_uv1), dFdy(passthrough_combined_uv1));
    Shader_Vector2_Gradient gradient_specular_uv = Shader_Vector2_Gradient(passthrough_specular_uv, dFdx(passthrough_specular_uv), dFdy(passthrough_specular_uv));
    bool jai_fragment_discarded = false;
    vec4 surface = texelFetch(surface_materials, (passthrough_material_slot * 3));
    vec4 legacy = texelFetch(surface_materials, ((passthrough_material_slot * 3) + 1));
    vec4 emission = texelFetch(surface_materials, ((passthrough_material_slot * 3) + 2));
    int model = int(surface.w);
    Shader_Vector2_Gradient base_uv = Shader_Vector2_Gradient(gradient_combined_uv0.value.xy, gradient_combined_uv0.dx.xy, gradient_combined_uv0.dy.xy);
    Shader_Vector2_Gradient normal_uv = Shader_Vector2_Gradient(gradient_combined_uv0.value.zw, gradient_combined_uv0.dx.zw, gradient_combined_uv0.dy.zw);
    Shader_Vector2_Gradient metallic_uv = Shader_Vector2_Gradient(gradient_combined_uv1.value.xy, gradient_combined_uv1.dx.xy, gradient_combined_uv1.dy.xy);
    Shader_Vector2_Gradient occlusion_uv = Shader_Vector2_Gradient(gradient_combined_uv1.value.zw, gradient_combined_uv1.dx.zw, gradient_combined_uv1.dy.zw);
    vec4 base_sample = jai_sample_packed_color(packed_textures, packed_texture_bounding_boxes, packed_texture_max_mip_level, base_uv, passthrough_base_binding.x, passthrough_base_binding.y, vec4(1.0, 1.0, 1.0, 1.0));
    vec4 normal_sample = jai_sample_packed_color(packed_textures, packed_texture_bounding_boxes, packed_texture_max_mip_level, normal_uv, passthrough_normal_binding.x, passthrough_normal_binding.y, vec4(0.5, 0.5, 1.0, 1.0));
    vec4 mr = jai_sample_packed_color(packed_textures, packed_texture_bounding_boxes, packed_texture_max_mip_level, metallic_uv, passthrough_metallic_binding.x, passthrough_metallic_binding.y, vec4(1.0, 1.0, 1.0, 1.0));
    float default_ao = default_ambient_occlusion;
    vec4 ao_sample = jai_sample_packed_color(packed_textures, packed_texture_bounding_boxes, packed_texture_max_mip_level, occlusion_uv, passthrough_occlusion_binding.x, passthrough_occlusion_binding.y, vec4(default_ao, default_ao, default_ao, default_ao));
    vec3 decoded_base = base_sample.xyz;
    if ((passthrough_base_binding.x >= 0)) {
        decoded_base = jai_srgb_to_linear(decoded_base);
    }
    vec3 base = (decoded_base * passthrough_base_factor.xyz);
    float alpha = (base_sample.w * passthrough_base_factor.w);
    float metallic = clamp((mr.z * passthrough_material_values.x), 0.0, 1.0);
    float roughness = clamp((mr.y * passthrough_material_values.y), 0.04, 1.0);
    float ao = mix(1.0, ao_sample.x, clamp(passthrough_material_values.w, 0.0, 1.0));
    if ((model == 1)) {
        metallic = 0.0;
        float gloss = (jai_packed_pbr_component(mr, clamp(int(emission.w), 0, 3)) * passthrough_material_values.y);
        float inverse_gloss = (1.0 - gloss);
        roughness = clamp(inverse_gloss, 0.04, 1.0);
    }
    if (((passthrough_alpha_settings.x == 1.0) && (alpha < passthrough_alpha_settings.y))) {
        jai_fragment_discarded = true;
        if (jai_fragment_discarded) discard;
        return;
    }
    float coverage = 1.0;
    if ((passthrough_alpha_settings.x == 2.0)) {
        coverage = clamp(alpha, 0.0, 1.0);
    }
    if (((pbr_transparency_pass == 1) && (coverage < 1.0))) {
        jai_fragment_discarded = true;
        if (jai_fragment_discarded) discard;
        return;
    }
    if (((pbr_transparency_pass == 2) && ((coverage <= 0.0) || (coverage >= 1.0)))) {
        jai_fragment_discarded = true;
        if (jai_fragment_discarded) discard;
        return;
    }
    if ((((passthrough_alpha_settings.x == 2.0) && (coverage <= 0.0)) && (pbr_transparency_pass != 3))) {
        jai_fragment_discarded = true;
        if (jai_fragment_discarded) discard;
        return;
    }
    vec3 normal = jai_light_baked_normal(normal_sample.xyz, passthrough_world_normal, passthrough_world_tangent, passthrough_material_values.z);
    if (debug_render_normals) {
        vec3 color = ((normal * 0.5) + vec3(0.5, 0.5, 0.5));
        gpu_rendering_pipeline_stage_attachment_color = vec4(color.x, color.y, color.z, 1.0);
        if (jai_fragment_discarded) discard;
        return;
    }
    vec3 view = normalize((camera_position - passthrough_world_position));
    vec4 specular_sample = jai_sample_packed_color(packed_textures, packed_texture_bounding_boxes, packed_texture_max_mip_level, gradient_specular_uv, int(passthrough_specular_values.z), int(passthrough_specular_values.w), vec4(1.0, 1.0, 1.0, 1.0));
    int channel = clamp(int(passthrough_specular_values.y), 0, 3);
    float strength = clamp((passthrough_specular_values.x * jai_packed_pbr_component(specular_sample, channel)), 0.0, 1.0);
    float dielectric = (0.04 * strength);
    vec3 f0 = mix(vec3(dielectric, dielectric, dielectric), base, metallic);
    float grazing = mix(strength, 1.0, metallic);
    vec3 f90 = vec3(grazing, grazing, grazing);
    vec3 decoded_specular = specular_sample.xyz;
    if ((int(passthrough_specular_values.z) >= 0)) {
        decoded_specular = jai_srgb_to_linear(decoded_specular);
    }
    vec3 specular_color = (surface.xyz * decoded_specular);
    float shininess = (legacy.w * mr.y);
    if ((model == 1)) {
        f0 = clamp(specular_color, 0.0, 1.0);
        f90 = vec3(1.0, 1.0, 1.0);
        base *= (1.0 - max(f0.x, max(f0.y, f0.z)));
    }
    vec3 diffuse = vec3(0.0);
    vec3 specular = vec3(0.0);
    for (int i = 0, jai_glsl_range_end_0 = 15; i <= jai_glsl_range_end_0; ++i) {
        if ((i >= num_active_lights)) {
            break;
        }
        Packed_PBR_Point_Light light = lights[i];
        if (!(light.enabled)) {
            continue;
        }
        vec3 offset = (light.position - passthrough_world_position);
        float distance = length(offset);
        vec3 direction = (offset / max(distance, 0.0001));
        float attenuation_value = (distance * distance);
        float attenuation = (1.0 / max(attenuation_value, 0.0001));
        vec3 radiance = (light.color * ((light.intensity * attenuation) * jai_packed_pbr_range_fade(distance, light.range)));
        Packed_PBR_Direct contribution = jai_packed_pbr_direct(normal, view, direction, radiance, base, specular_color, shininess, metallic, roughness, f0, f90, model);
        diffuse += contribution.diffuse;
        specular += contribution.specular;
    }
    for (int i = 0, jai_glsl_range_end_1 = 15; i <= jai_glsl_range_end_1; ++i) {
        if ((i >= num_active_spot_lights)) {
            break;
        }
        Packed_PBR_Spot_Light light = spot_lights[i];
        if (!(light.enabled)) {
            continue;
        }
        vec3 offset = (light.position - passthrough_world_position);
        float distance = length(offset);
        vec3 direction = (offset / max(distance, 0.0001));
        float cosine = dot(normalize(light.direction), -(direction));
        float cone_width = (light.inner_cos - light.outer_cos);
        float fade = clamp(((cosine - light.outer_cos) / max(cone_width, 0.0001)), 0.0, 1.0);
        float attenuation_value = (distance * distance);
        float attenuation = (1.0 / max(attenuation_value, 0.0001));
        vec3 radiance = (light.color * (((light.intensity * attenuation) * fade) * jai_packed_pbr_range_fade(distance, light.range)));
        Packed_PBR_Direct contribution = jai_packed_pbr_direct(normal, view, direction, radiance, base, specular_color, shininess, metallic, roughness, f0, f90, model);
        diffuse += contribution.diffuse;
        specular += contribution.specular;
    }
    if (directional_light.enabled) {
        Packed_PBR_Directional_Light light = directional_light;
        vec3 direction = normalize(-(light.direction));
        float visibility = jai_packed_pbr_shadow(use_directional_shadow_map, directional_shadow_map, passthrough_light_clip_position, normal, direction);
        Packed_PBR_Direct contribution = jai_packed_pbr_direct(normal, view, direction, (light.color * light.intensity), base, specular_color, shininess, metallic, roughness, f0, f90, model);
        diffuse += (contribution.diffuse * visibility);
        specular += (contribution.specular * visibility);
    }
    vec3 ambient = (base * (ambient_strength * ao));
    if (skylight_enabled) {
        vec3 environment = skylight_fallback_radiance;
        if (use_diffuse_irradiance_cubemap) {
            environment = texture(diffuse_irradiance_cubemap, normal).xyz;
        }
        vec3 fresnel = jai_packed_pbr_fresnel(max(dot(normal, view), 0.0), f0, f90);
        ambient = (((((vec3(1.0, 1.0, 1.0) - fresnel) * base) * environment) * skylight_color) * (((1.0 - metallic) * skylight_intensity) * ao));
    }
    if ((model >= 2)) {
        ambient = (legacy.xyz * (ambient_strength * ao));
    }
    vec3 environment_specular = vec3(0.0);
    if ((use_reflection_cubemap && (model < 2))) {
        vec3 reflected = ((normal * (2.0 * dot(normal, view))) - view);
        vec3 environment = textureLod(reflection_cubemap, reflected, (roughness * reflection_max_mip_level)).xyz;
        float no_view = max(dot(normal, view), 0.0);
        vec2 brdf;
        if (use_environment_brdf) {
            brdf = texture(environment_brdf, vec2(no_view, roughness)).xy;
        } else {
            vec4 r = ((vec4(-(1.0), -(0.0275), -(0.572), 0.022) * roughness) + vec4(1.0, 0.0425, 1.04, -(0.04)));
            float a = ((min((r.x * r.x), exp2((-(9.28) * no_view))) * r.x) + r.y);
            brdf = ((vec2(-(1.04), 1.04) * a) + r.zw);
        }
        environment_specular = ((environment * max(((f0 * brdf.x) + (f90 * brdf.y)), vec3(0.0))) * (reflection_strength * ao));
    }
    float output_alpha = coverage;
    if ((pbr_transparency_pass == 3)) {
        vec3 fresnel = jai_packed_pbr_fresnel(max(dot(normal, view), 0.0), f0, f90);
        float fresnel_alpha = clamp((max(max(fresnel.x, fresnel.y), fresnel.z) * 0.35), 0.0, 0.35);
        output_alpha = clamp(max(alpha, fresnel_alpha), 0.0, 0.95);
    }
    vec3 color = ((((ambient + diffuse) + specular) + environment_specular) + emission.xyz);
    if ((model == 5)) {
        color = (base + emission.xyz);
    }
    color = jai_tone_map_aces_to_srgb(color);
    gpu_rendering_pipeline_stage_attachment_color = vec4(color.x, color.y, color.z, output_alpha);
    if (jai_fragment_discarded) discard;
}
