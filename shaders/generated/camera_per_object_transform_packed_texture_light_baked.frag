#version 330 core
// Generated from Jai procedure light_baked_fragment_shader.
#extension GL_ARB_texture_cube_map_array : require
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

#line 4 0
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
struct Light_Baked_Point_Light {
    vec3 position;
    vec3 color;
    float intensity;
    float range;
};
struct Light_Baked_Reflection_Probe {
    vec3 position;
    float influence_radius;
    float average_brightness;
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
uniform TextureUnitSamplerCubeArray reflection_probe_cubemaps;
uniform Light_Baked_Reflection_Probe reflection_probes[64];
uniform int reflection_probe_count;
uniform float reflection_probe_max_mip;
uniform Light_Baked_Point_Light dynamic_point_lights[16];
uniform int dynamic_point_light_count;
uniform vec3 camera_position;
uniform float exposure;
uniform bool use_light_volume;
uniform vec3 light_volume_coefficients[9];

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

vec3 jai_light_baked_normal(vec3 sampled, vec3 world_normal, vec4 world_tangent, float scale) {
    vec3 normal = normalize(world_normal);
    vec3 tangent = normalize((world_tangent.xyz - (normal * dot(normal, world_tangent.xyz))));
    vec3 bitangent = (normalize(cross(normal, tangent)) * world_tangent.w);
    vec3 mapped = ((sampled * 2.0) - vec3(1.0, 1.0, 1.0));
    mapped.x *= scale;
    mapped.y *= scale;
    return normalize((((tangent * mapped.x) + (bitangent * mapped.y)) + (normal * mapped.z)));
}

float jai_light_baked_geometry(float no_direction, float k) {
    float denominator = ((no_direction * (1.0 - k)) + k);
    return (no_direction / max(denominator, 0.0001));
}

vec3 jai_sample_lightmap_irradiance(TextureUnitSampler2DArray lightmaps, vec2 uv, uint atlas) {
    vec2 coordinate = clamp(uv, 0.0, 1.0);
    return max(texture(lightmaps, vec3(coordinate.x, coordinate.y, float(atlas))).xyz, vec3(0.0));
}

vec3 jai_light_volume_irradiance(vec3 coefficients[9], vec3 given_normal) {
    float pi = 3.1415927;
    vec3 n = normalize(given_normal);
    float basis[9];
    basis[0] = 0.282095;
    basis[1] = (0.488603 * n.y);
    basis[2] = (0.488603 * n.z);
    basis[3] = (0.488603 * n.x);
    basis[4] = ((1.092548 * n.x) * n.y);
    basis[5] = ((1.092548 * n.y) * n.z);
    basis[6] = (0.315392 * (((3.0 * n.z) * n.z) - 1.0));
    basis[7] = ((1.092548 * n.x) * n.z);
    basis[8] = (0.546274 * ((n.x * n.x) - (n.y * n.y)));
    vec3 result = (coefficients[0] * (basis[0] * pi));
    for (int i = 1, jai_glsl_range_end_1 = 3; i <= jai_glsl_range_end_1; ++i) {
        result += (coefficients[i] * (basis[i] * ((2.0 * pi) / 3.0)));
    }
    for (int i = 4, jai_glsl_range_end_2 = 8; i <= jai_glsl_range_end_2; ++i) {
        result += (coefficients[i] * (basis[i] * (pi / 4.0)));
    }
    return max(result, vec3(0.0));
}

vec3 jai_light_baked_fresnel(float cosine, vec3 f0) {
    float complement = (1.0 - cosine);
    complement = clamp(complement, 0.0, 1.0);
    float squared = (complement * complement);
    return (f0 + ((vec3(1.0, 1.0, 1.0) - f0) * ((squared * squared) * complement)));
}

float jai_environment_distribution_ggx(float normal_dot_halfway, float alpha_squared) {
    float pi = 3.1415927;
    float denominator = (((normal_dot_halfway * normal_dot_halfway) * (alpha_squared - 1.0)) + 1.0);
    return (alpha_squared / max(float(((pi * denominator) * denominator)), float(0.0000001)));
}

vec3 jai_light_baked_point_direct(Light_Baked_Point_Light light, vec3 position, vec3 normal, vec3 view, vec3 base, float metallic, vec3 f0, float no_view, float alpha_squared, float k, float geometry_view) {
    float pi = 3.1415927;
    vec3 to_light = (light.position - position);
    float distance_squared = dot(to_light, to_light);
    if ((distance_squared <= 0.00000001)) {
        return vec3(0.0);
    }
    float range_squared = (light.range * light.range);
    if ((distance_squared >= range_squared)) {
        return vec3(0.0);
    }
    vec3 direction = (to_light * inversesqrt(distance_squared));
    float no_light = max(dot(normal, direction), 0.0);
    if ((no_light <= 0.0)) {
        return vec3(0.0);
    }
    float relative = (distance_squared / range_squared);
    float fade = (1.0 - (relative * relative));
    fade *= fade;
    vec3 radiance = (light.color * ((light.intensity * fade) / (distance_squared + 0.0001)));
    float view_light = dot(view, direction);
    float halfway_length_squared = (2.0 + (2.0 * view_light));
    float inverse_halfway = inversesqrt(max(halfway_length_squared, 0.00000001));
    float no_halfway = ((no_view + no_light) * inverse_halfway);
    float halfway_view = ((1.0 + view_light) * inverse_halfway);
    no_halfway = max(no_halfway, 0.0);
    halfway_view = max(halfway_view, 0.0);
    vec3 fresnel = jai_light_baked_fresnel(halfway_view, f0);
    vec3 diffuse = (((vec3(1.0, 1.0, 1.0) - fresnel) * base) * ((1.0 - metallic) / pi));
    float distribution = jai_environment_distribution_ggx(no_halfway, alpha_squared);
    float geometry = (geometry_view * jai_light_baked_geometry(no_light, k));
    float denominator = (((4.0 * no_view) * no_light) + 0.0001);
    vec3 specular = (fresnel * ((distribution * geometry) / denominator));
    return (((diffuse + specular) * radiance) * no_light);
}

vec3 jai_light_baked_environment_brdf(vec3 f0, float roughness, float no_view) {
    vec4 r = ((vec4(-(1.0), -(0.0275), -(0.572), 0.022) * roughness) + vec4(1.0, 0.0425, 1.04, -(0.04)));
    float a004 = ((min((r.x * r.x), exp2((-(9.28) * no_view))) * r.x) + r.y);
    vec2 ab = ((vec2(-(1.04), 1.04) * a004) + r.zw);
    float f90 = clamp((50.0 * f0.y), 0.0, 1.0);
    float bias = (f90 * ab.y);
    return ((f0 * ab.x) + vec3(bias, bias, bias));
}

vec3 jai_light_baked_probe_specular(Light_Baked_Reflection_Probe probes[64], TextureUnitSamplerCubeArray cubemaps, int count, float max_mip, vec3 position, vec3 normal, vec3 view, vec3 f0, float roughness, float occlusion, vec3 irradiance) {
    if ((count <= 0)) {
        return vec3(0.0);
    }
    float alpha = (roughness * roughness);
    vec3 reflected = ((normal * (2.0 * dot(view, normal))) - view);
    vec3 direction = mix(normal, reflected, ((1.0 - alpha) * (sqrt((1.0 - alpha)) + alpha)));
    float level = (1.0 - (1.2 * log2(max(roughness, 0.001))));
    float mip_request = ((max_mip - 1.0) - level);
    float mip = clamp(mip_request, 0.0, max_mip);
    vec3 weighted = vec3(0.0);
    float brightness = 0.0;
    float weight_sum = 0.0;
    float coverage_sum = 0.0;
    float no_view = max(dot(normal, view), 0.001);
    float specular_weight = ((pow((no_view + occlusion), alpha) - 1.0) + occlusion);
    specular_weight = clamp(specular_weight, 0.0, 1.0);
    for (int i = 0, jai_glsl_range_end_3 = 63; i <= jai_glsl_range_end_3; ++i) {
        if ((i >= count)) {
            break;
        }
        Light_Baked_Reflection_Probe probe = probes[i];
        vec3 local = (position - probe.position);
        float relative = (length(local) / max(probe.influence_radius, 0.0001));
        if ((relative >= 1.0)) {
            continue;
        }
        float proximity_value = (1.0 - relative);
        float proximity = max(proximity_value, 0.0);
        float squared = (proximity * proximity);
        float weight = (squared * squared);
        float coverage = (1.0 - smoothstep(0.9, 1.0, relative));
        float projection = dot(direction, local);
        float sphere = (dot(local, local) - (probe.influence_radius * probe.influence_radius));
        float determinant = ((projection * projection) - sphere);
        if ((determinant < 0.0)) {
            continue;
        }
        float distance = (sqrt(determinant) - projection);
        vec3 lookup = (local + (direction * distance));
        weighted += (textureLod(cubemaps, vec4(lookup.x, lookup.y, lookup.z, float(i)), mip).xyz * weight);
        brightness += (probe.average_brightness * weight);
        weight_sum += weight;
        coverage_sum = max(coverage_sum, coverage);
    }
    if ((weight_sum <= 0.000000000001)) {
        return vec3(0.0);
    }
    vec3 accumulated = ((weighted / weight_sum) * (coverage_sum * specular_weight));
    float average = ((brightness / weight_sum) * coverage_sum);
    float luminance = dot(max(irradiance, vec3(0.0)), vec3(0.2126, 0.7152, 0.0722));
    float mix_value = ((roughness * 5.0) - 0.5);
    float mix_alpha = smoothstep(0.0, 1.0, clamp(mix_value, 0.0, 1.0));
    float mix_weight = min((luminance / max(average, 0.0001)), 10000.0);
    accumulated *= mix(1.0, mix_weight, mix_alpha);
    return (accumulated * jai_light_baked_environment_brdf(f0, roughness, no_view));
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
    vec4 sampled_normal = jai_light_baked_texture(packed_textures, packed_texture_bounding_boxes, packed_texture_max_mip_level, jai_var_input.normal_uv, jai_var_input.material.normal_page, jai_var_input.material.normal_bounds, vec4(0.5, 0.5, 1.0, 1.0));
    vec3 normal = jai_light_baked_normal(sampled_normal.xyz, jai_var_input.world_normal, jai_var_input.world_tangent, jai_var_input.material.material_values.z);
    vec3 view = normalize((camera_position - jai_var_input.world_position));
    vec3 f0 = mix(vec3(0.04, 0.04, 0.04), surface.base_color, surface.metallic);
    float no_view = max(dot(normal, view), 0.0);
    float alpha = (surface.roughness * surface.roughness);
    float one_plus = (surface.roughness + 1.0);
    float k = ((one_plus * one_plus) / 8.0);
    float geometry = jai_light_baked_geometry(no_view, k);
    vec3 irradiance = jai_sample_lightmap_irradiance(lightmap_textures, jai_var_input.lightmap_uv, jai_var_input.material.lightmap_atlas);
    if (use_light_volume) {
        irradiance = jai_light_volume_irradiance(light_volume_coefficients, normal);
    }
    vec3 baked = ((irradiance * surface.base_color) * ((1.0 - surface.metallic) * surface.ambient_occlusion));
    vec3 direct = vec3(0.0);
    for (int i = 0, jai_glsl_range_end_0 = 15; i <= jai_glsl_range_end_0; ++i) {
        if ((i >= dynamic_point_light_count)) {
            break;
        }
        direct += jai_light_baked_point_direct(dynamic_point_lights[i], jai_var_input.world_position, normal, view, surface.base_color, surface.metallic, f0, no_view, (alpha * alpha), k, geometry);
    }
    vec3 specular = jai_light_baked_probe_specular(reflection_probes, reflection_probe_cubemaps, reflection_probe_count, reflection_probe_max_mip, jai_var_input.world_position, normal, view, f0, surface.roughness, surface.ambient_occlusion, irradiance);
    vec3 hdr = max((((baked + direct) + specular) + surface.emissive), vec3(0.0));
    vec3 mapped = (vec3(1.0, 1.0, 1.0) - exp((hdr * -(exposure))));
    vec3 display = jai_linear_to_srgb(max(mapped, vec3(0.0)));
    gpu_rendering_pipeline_stage_attachment_color = vec4(display.x, display.y, display.z, surface.alpha);
    if (jai_fragment_discarded) discard;
}
