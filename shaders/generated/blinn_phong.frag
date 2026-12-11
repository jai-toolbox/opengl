#version 330 core
// Generated from Jai procedure blinn_phong_fragment_shader.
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
struct Packed_Material_Textures {
    TextureUnitSampler2DArray textures;
    TextureUnitSampler1D bounding_boxes;
    TextureUnitSampler1D materials;
};
struct Blinn_Phong_Surface {
    vec3 diffuse;
    vec3 specular;
    vec3 normal;
    float alpha;
    float shininess;
};
struct Lit_Material_Directional_Light {
    vec3 direction;
    vec3 color;
    float intensity;
    bool enabled;
};
struct Lit_Material_Point_Light {
    vec3 position;
    vec3 color;
    float intensity;
    float range;
    bool enabled;
};
struct Lit_Material_Spot_Light {
    vec3 position;
    vec3 direction;
    vec3 color;
    float intensity;
    float range;
    float inner_cos;
    float outer_cos;
    bool enabled;
};
struct Lit_Material_Lights {
    int directional_count;
    int point_count;
    int spot_count;
    Lit_Material_Directional_Light directional[4];
    Lit_Material_Point_Light point[16];
    Lit_Material_Spot_Light spot[16];
};
in vec3 passthrough_world_position;
in vec3 passthrough_normal;
in vec3 passthrough_tangent;
in vec2 passthrough_uv;
flat in int passthrough_material_index;
layout(location=0) out vec4 gpu_rendering_pipeline_stage_attachment_color;
uniform Packed_Material_Textures packed_material_textures;
uniform vec3 camera_position;
uniform vec3 fallback_light_direction;
uniform float ambient;
uniform float specular_strength;
uniform Lit_Material_Lights lights;

vec4 jai_packed_material_sample(Packed_Material_Textures resources, vec2 uv, float layer, float box_index, vec4 fallback) {
    if (((layer < 0.0) || (box_index < 0.0))) {
        return fallback;
    }
    vec4 box = texelFetch(resources.bounding_boxes, int(box_index), 0);
    return texture(resources.textures, vec3((box.x + (fract(uv.x) * box.z)), (box.y + (fract(uv.y) * box.w)), layer));
}

vec3 jai_lit_material_normal_map(vec3 normal, vec3 tangent, vec4 sample, float scale) {
    vec3 n = normalize(normal);
    vec3 t = normalize((tangent - (n * dot(n, tangent))));
    vec3 b = normalize(cross(n, t));
    return normalize((((t * (((sample.x * 2.0) - 1.0) * scale)) + (b * (((sample.y * 2.0) - 1.0) * scale))) + (n * ((sample.z * 2.0) - 1.0))));
}

vec3 jai_lit_material_multiply(vec3 a, vec3 b) {
    return vec3((a.x * b.x), (a.y * b.y), (a.z * b.z));
}

vec3 jai_blinn_phong_light(Blinn_Phong_Surface surface, vec3 direction_to_camera, vec3 direction_to_light, vec3 light_radiance, float specular_strength) {
    float diffuse_weight = max(dot(surface.normal, direction_to_light), 0.0);
    vec3 halfway_direction = normalize((direction_to_light + direction_to_camera));
    float specular_weight = (pow(max(dot(surface.normal, halfway_direction), 0.0), surface.shininess) * specular_strength);
    return jai_lit_material_multiply(((surface.diffuse * diffuse_weight) + (surface.specular * specular_weight)), light_radiance);
}

void main() {
    int first_material_texel = (passthrough_material_index * 5);
    vec4 diffuse_texture_reference = texelFetch(packed_material_textures.materials, first_material_texel, 0);
    vec4 diffuse_color_factor = texelFetch(packed_material_textures.materials, (first_material_texel + 1), 0);
    vec4 normal_texture_reference = texelFetch(packed_material_textures.materials, (first_material_texel + 2), 0);
    vec4 specular_glossiness_texture_reference = texelFetch(packed_material_textures.materials, (first_material_texel + 3), 0);
    vec4 specular_color_factor = texelFetch(packed_material_textures.materials, (first_material_texel + 4), 0);
    vec4 sampled_diffuse_color = jai_packed_material_sample(packed_material_textures, passthrough_uv, diffuse_texture_reference.x, diffuse_texture_reference.y, vec4(1.0, 1.0, 1.0, 1.0));
    vec4 sampled_specular_glossiness = jai_packed_material_sample(packed_material_textures, passthrough_uv, specular_glossiness_texture_reference.x, specular_glossiness_texture_reference.y, vec4(1.0, 1.0, 1.0, 1.0));
    vec3 surface_normal = normalize(passthrough_normal);
    if (((normal_texture_reference.x >= 0.0) && (normal_texture_reference.y >= 0.0))) {
        vec4 sampled_normal_map = jai_packed_material_sample(packed_material_textures, passthrough_uv, normal_texture_reference.x, normal_texture_reference.y, vec4(0.5, 0.5, 1.0, 1.0));
        surface_normal = jai_lit_material_normal_map(surface_normal, passthrough_tangent, sampled_normal_map, normal_texture_reference.z);
    }
    float sampled_glossiness = sampled_specular_glossiness.w;
    float glossiness_factor = specular_glossiness_texture_reference.z;
    float glossiness = clamp((sampled_glossiness * glossiness_factor), 0.0, 1.0);
    vec3 diffuse_color = vec3((sampled_diffuse_color.x * diffuse_color_factor.x), (sampled_diffuse_color.y * diffuse_color_factor.y), (sampled_diffuse_color.z * diffuse_color_factor.z));
    vec3 specular_color = vec3((sampled_specular_glossiness.x * specular_color_factor.x), (sampled_specular_glossiness.y * specular_color_factor.y), (sampled_specular_glossiness.z * specular_color_factor.z));
    float opacity = (sampled_diffuse_color.w * diffuse_color_factor.w);
    float shininess = (2.0 + ((glossiness * glossiness) * 254.0));
    Blinn_Phong_Surface surface = Blinn_Phong_Surface(diffuse_color, specular_color, surface_normal, opacity, shininess);
    vec3 direction_to_camera = normalize((camera_position - passthrough_world_position));
    vec3 lit_color = (surface.diffuse * ambient);
    for (int light_index = 0, jai_glsl_range_end_0 = (clamp(lights.directional_count, 0, 4) - 1); light_index <= jai_glsl_range_end_0; ++light_index) {
        Lit_Material_Directional_Light directional_light = lights.directional[light_index];
        if (!(directional_light.enabled)) {
            continue;
        }
        lit_color += jai_blinn_phong_light(surface, direction_to_camera, normalize(directional_light.direction), (directional_light.color * directional_light.intensity), specular_strength);
    }
    for (int light_index = 0, jai_glsl_range_end_1 = (clamp(lights.point_count, 0, 16) - 1); light_index <= jai_glsl_range_end_1; ++light_index) {
        Lit_Material_Point_Light point_light = lights.point[light_index];
        if (!(point_light.enabled)) {
            continue;
        }
        vec3 offset_to_light = (point_light.position - passthrough_world_position);
        float distance_to_light = sqrt(max(dot(offset_to_light, offset_to_light), 0.0001));
        float range_fade = 1.0;
        if ((point_light.range > 0.0)) {
            range_fade = clamp((1.0 - (distance_to_light / point_light.range)), 0.0, 1.0);
        }
        lit_color += jai_blinn_phong_light(surface, direction_to_camera, (offset_to_light / distance_to_light), (point_light.color * ((point_light.intensity * range_fade) * range_fade)), specular_strength);
    }
    for (int light_index = 0, jai_glsl_range_end_2 = (clamp(lights.spot_count, 0, 16) - 1); light_index <= jai_glsl_range_end_2; ++light_index) {
        Lit_Material_Spot_Light spot_light = lights.spot[light_index];
        if (!(spot_light.enabled)) {
            continue;
        }
        vec3 offset_to_light = (spot_light.position - passthrough_world_position);
        float distance_to_light = sqrt(max(dot(offset_to_light, offset_to_light), 0.0001));
        vec3 direction_to_light = (offset_to_light / distance_to_light);
        float spot_angle_cosine = dot(normalize(spot_light.direction), -(direction_to_light));
        float cone_fade = clamp(((spot_angle_cosine - spot_light.outer_cos) / max((spot_light.inner_cos - spot_light.outer_cos), 0.0001)), 0.0, 1.0);
        float range_fade = 1.0;
        if ((spot_light.range > 0.0)) {
            range_fade = clamp((1.0 - (distance_to_light / spot_light.range)), 0.0, 1.0);
        }
        lit_color += jai_blinn_phong_light(surface, direction_to_camera, direction_to_light, (spot_light.color * (((spot_light.intensity * cone_fade) * range_fade) * range_fade)), specular_strength);
    }
    if ((((lights.directional_count == 0) && (lights.point_count == 0)) && (lights.spot_count == 0))) {
        lit_color += jai_blinn_phong_light(surface, direction_to_camera, normalize(fallback_light_direction), vec3(1.0, 1.0, 1.0), specular_strength);
    }
    gpu_rendering_pipeline_stage_attachment_color = vec4(clamp(lit_color.x, 0.0, 1.0), clamp(lit_color.y, 0.0, 1.0), clamp(lit_color.z, 0.0, 1.0), surface.alpha);
}
