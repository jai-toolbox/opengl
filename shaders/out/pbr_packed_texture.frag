#version 330 core
// Begin include: ../../../virtual_gpu_rendering/glsl/better_api.glsl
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
// End include: ../../../virtual_gpu_rendering/glsl/better_api.glsl

// Begin include: packed_color_sampling.glsl
// Begin include: packed_texture_sampling.glsl
// Begin include: ../../../virtual_gpu_rendering/glsl/better_api.glsl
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
// End include: ../../../virtual_gpu_rendering/glsl/better_api.glsl
// Resource contract:
// packed_textures is an OpenGL 3.3 bindless-texture workaround. It is a texture
// array whose layers are power-of-two container textures. Each container layer
// may itself hold many smaller source textures packed into rectangular regions.
// The runtime texture packer owns creating and uploading this array.
//
// Geometry does not bind a different texture per object. Instead, vertex
// attributes carry integer indices that select a packed container layer and a
// bounding-box entry. This lets many objects draw together without one draw call
// per texture bind.
uniform TextureUnitSampler2DArray packed_textures;

// the next lines are really bad and cause stuff to break 
// because running out of uniform space, instead 
// use a texture thing: https://stackoverflow.com/questions/51781227/estimate-number-of-registers-required-in-glsl-shader

// packed_texture_bounding_boxes stores vec4 entries in the form:
//   x = top-left u, y = top-left v, z = width, w = height
// Each entry describes the sub-rectangle for one packed source texture inside a
// container layer of packed_textures. Vertex attributes choose which entry to
// use for each object/material channel.
uniform TextureUnitSampler1D packed_texture_bounding_boxes;
//
// note that before we used to do this, but it caused an array about using up too many constant registers
// which come from using too many uniforms, so we no longer do the below, but instead the above.
// 
#define MAX_NUM_TEXTURES 1024
// uniform vec4 packed_texture_bounding_boxes[MAX_NUM_TEXTURES];


vec4 get_bounding_box(int index) {
    // this is the definition of how bounding boxes are stored in textures, as vector4s
    return texture( packed_texture_bounding_boxes, float(index) / float(MAX_NUM_TEXTURES));
}

/*

Wraps a texture coordinate (tc) to stay within the given bounding box. 

We assume that the tc is in the packed texture space (not local uvs)

 */
vec2 wrap_texture_coordinate(vec2 tc, vec4 bbox) {
    float tlx = bbox.x;      // top-left x
    float tly = bbox.y;      // top-left y
    float width = bbox.z;    
    float height = bbox.w;   

    // calculate deltas from the top-left corner
    float dx = tc.x - tlx;
    float dy = tc.y - tly;

    // wrap the coordinates using modulo and shift back into the bounding box
    float wrapped_x = mod(dx, width) + tlx;
    float wrapped_y = mod(dy, height) + tly;

    return vec2(wrapped_x, wrapped_y);
}

/**
 * @brief Samples from a 2D texture array.
 * 
 * @param texture_array The sampler2DArray containing the packed textures.
 * @param tex_coord The 2D texture coordinates for sampling.
 * @param texture_index The index of the texture in the array.
 * @param bounding_boxes The array of bounding boxes for the textures.
 * @param bounding_box_index The index of the bounding box for the current texture.
 * @return vec4 The sampled color from the texture.
 */
vec4 sample_packed_texture(
    TextureUnitSampler2DArray texture_array,
    vec2 tex_coord,
    int texture_index,
    int bounding_box_index
) {
    vec4 bbox = get_bounding_box(bounding_box_index);
    return texture(texture_array, vec3(wrap_texture_coordinate(tex_coord, bbox), texture_index));
}
// End include: packed_texture_sampling.glsl
uniform float packed_texture_max_mip_level = 0.0;

float requested_mip_level(
    vec2 normalized_gradient_x,
    vec2 normalized_gradient_y,
    vec2 texture_size_pixels
) {
    vec2 pixel_gradient_x = normalized_gradient_x * texture_size_pixels;
    vec2 pixel_gradient_y = normalized_gradient_y * texture_size_pixels;
    float footprint_squared = max(
        dot(pixel_gradient_x, pixel_gradient_x),
        dot(pixel_gradient_y, pixel_gradient_y)
    );
    return max(0.0, 0.5 * log2(max(footprint_squared, 1.0)));
}

vec4 sample_channel(vec2 tc, int tex_idx, int bb_idx, vec4 fallback) {
    if (tex_idx < 0 || bb_idx < 0) return fallback;

    vec4 bounds = get_bounding_box(bb_idx);
    vec2 atlas_size = vec2(textureSize(packed_textures, 0).xy);
    vec2 packed_gradient_x = dFdx(tc) * bounds.zw;
    vec2 packed_gradient_y = dFdy(tc) * bounds.zw;
    float normally_requested_mip = requested_mip_level(
        packed_gradient_x,
        packed_gradient_y,
        atlas_size
    );

    vec2 source_size = max(bounds.zw * atlas_size, vec2(1.0));
    float maximum_region_mip = floor(log2(min(source_size.x, source_size.y)));
    float sampled_mip = min(
        ceil(normally_requested_mip),
        min(maximum_region_mip, packed_texture_max_mip_level)
    );

    vec2 packed_tc = bounds.xy + fract(tc) * bounds.zw;

    /*
    filtering occurs in the selected mip level, so its inset must grow with
    that level to keep bilinear taps inside this material's packed rectangle.
    explicit gradients avoid false coarse mip requests at fract wrap boundaries.
    */
    vec2 half_mip_texel = 0.5 * exp2(sampled_mip) / atlas_size;
    packed_tc = clamp(
        packed_tc,
        bounds.xy + half_mip_texel,
        bounds.xy + bounds.zw - half_mip_texel
    );

    /*
    every array mip retains every page layer, so OpenGL cannot infer the last
    valid mip of an individual packed region. scale the gradients only when the
    requested mip exceeds that region's last valid level.
    */
    float gradient_scale = exp2(min(0.0, sampled_mip - normally_requested_mip));
    return textureGrad(
        packed_textures,
        vec3(packed_tc, float(tex_idx)),
        packed_gradient_x * gradient_scale,
        packed_gradient_y * gradient_scale
    );
}

// End include: packed_color_sampling.glsl
// Begin include: tone_mapping.glsl
/*
Stephen Hill's ACES RRT/ODT fit, adapted to GLSL from BakingLab/ACES.hlsl:
https://github.com/TheRealMJP/BakingLab/blob/master/BakingLab/ACES.hlsl
This is a real-time approximation of the ACES 1 display transform for linear
sRGB input, not the complete ACES reference color-management pipeline.

MIT License
Copyright (c) 2016 MJP

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:
The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.
THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
*/

// Returns display-linear RGB. Apply the sRGB transfer function exactly once
// afterward, or let an sRGB framebuffer encode it (never both).
vec3 aces_fitted(vec3 scene_linear_rgb) {
    vec3 color = max(scene_linear_rgb, vec3(0.0));
    // Explicit row dot-products avoid HLSL/GLSL matrix-layout ambiguity.
    vec3 working = vec3(
        dot(vec3(0.59719, 0.35458, 0.04823), color),
        dot(vec3(0.07600, 0.90834, 0.01566), color),
        dot(vec3(0.02840, 0.13383, 0.83777), color)
    );
    vec3 numerator = working * (working + 0.0245786) - 0.000090537;
    vec3 denominator = working * (0.983729 * working + 0.4329510) + 0.238081;
    vec3 fitted = numerator / denominator;
    vec3 display_linear = vec3(
        dot(vec3(1.60475, -0.53108, -0.07367), fitted),
        dot(vec3(-0.10208, 1.10813, -0.00605), fitted),
        dot(vec3(-0.00327, -0.07276, 1.07602), fitted)
    );
    return clamp(display_linear, 0.0, 1.0);
}

vec3 tone_map_aces_to_srgb(vec3 scene_linear_rgb) {
    vec3 linear = aces_fitted(scene_linear_rgb);
    vec3 low = 12.92 * linear;
    vec3 high = 1.055 * pow(linear, vec3(1.0 / 2.4)) - 0.055;
    return mix(high, low, lessThanEqual(linear, vec3(0.0031308)));
}
// End include: tone_mapping.glsl

in vec3 world_position;
flat in int surface_material_index;
uniform TextureUnitSamplerBuffer surface_materials;
in vec3 world_normal;
in vec4 world_tangent;
in vec4 texture_coordinate_0;
in vec4 texture_coordinate_1;
flat in vec4 base_color_factor;
flat in vec4 material_parameters;
flat in vec2 alpha_parameters;
in vec2 specular_texture_coordinate;
flat in vec4 specular_parameters;
in vec4 light_clip_position;

flat in ivec2 base_color_texture_binding;
flat in ivec2 normal_texture_binding;
flat in ivec2 metallic_roughness_texture_binding;
flat in ivec2 ambient_occlusion_texture_binding;

#define MAX_LIGHTS 16
#define MAX_SPOT_LIGHTS 16

struct Light {
    vec3 position;
    vec3 color;
    float intensity;
    float range;
    bool enabled;
};

struct SpotLight {
    vec3 position;
    vec3 direction;
    vec3 color;
    float intensity;
    float inner_cos;
    float outer_cos;
    float range;
    bool enabled;
};

uniform Light lights[MAX_LIGHTS];
uniform int num_active_lights;
uniform SpotLight spot_lights[MAX_SPOT_LIGHTS];
uniform int num_active_spot_lights;

uniform vec3 camera_position;
uniform TextureUnitSamplerCube reflection_cubemap;
uniform bool use_reflection_cubemap = false;
uniform float reflection_strength = 1.0;
uniform float reflection_max_mip_level = 0.0;
uniform TextureUnitSampler2D environment_brdf;
uniform bool use_environment_brdf = false;
uniform TextureUnitSamplerCube diffuse_irradiance_cubemap;
uniform bool use_diffuse_irradiance_cubemap = false;
uniform bool skylight_enabled = false;
uniform vec3 skylight_color = vec3(1.0);
uniform float skylight_intensity = 1.0;
uniform vec3 skylight_fallback_radiance = vec3(0.03);
uniform float ambient_strength = 0.03;
uniform TextureUnitSampler2D directional_shadow_map;
uniform bool use_directional_shadow_map = false;
uniform bool debug_render_normals = false;
// 0: ordinary draw, 1: opaque coverage, 2: fractional coverage,
// 3: transmission materials (which never enter the opaque coverage pass).
uniform int pbr_transparency_pass = 0;

struct DirectionalLight {
    vec3 direction;
    vec3 color;
    float intensity;
    bool enabled;
};

uniform DirectionalLight directional_light;

uniform vec3  default_base_color        = vec3(0.8, 0.8, 0.8);
uniform float default_metallic          = 0.0;
uniform float default_roughness         = 0.5;
uniform float default_ambient_occlusion = 1.0;

out vec4 frag_color;

const float PI = 3.14159265359;
const float ALPHA_MODE_OPAQUE = 0.0;
const float ALPHA_MODE_MASK = 1.0;
const float ALPHA_MODE_BLEND = 2.0;

vec3 srgb_to_linear(vec3 value) {
    return mix(value / 12.92, pow((value + 0.055) / 1.055, vec3(2.4)),
        step(vec3(0.04045), value));
}

vec3 legacy_specular(int model, vec3 N, vec3 V, vec3 L, vec3 color, float exponent) {
    if (model == 4 || dot(N, L) <= 0.0) return vec3(0.0);
    float angle = model == 3 ? max(dot(reflect(-L, N), V), 0.0)
        : max(dot(N, normalize(V + L)), 0.0);
    return color * pow(angle, max(exponent, 0.0001));
}

// potentially we can move these out of here in the future

float distribution_ggx(vec3 N, vec3 H, float roughness) {
    float a  = roughness * roughness;
    float a2 = a * a;
    float NdotH  = max(dot(N, H), 0.0);
    float NdotH2 = NdotH * NdotH;

    float denom = (NdotH2 * (a2 - 1.0) + 1.0);
    denom = PI * denom * denom;

    return a2 / max(denom, 0.0000001);
}

float geometry_schlick_ggx(float NdotV, float roughness) {
    float r = roughness + 1.0;
    float k = (r * r) / 8.0;
    return NdotV / (NdotV * (1.0 - k) + k);
}

float geometry_smith(vec3 N, vec3 V, vec3 L, float roughness) {
    float NdotV = max(dot(N, V), 0.0);
    float NdotL = max(dot(N, L), 0.0);
    return geometry_schlick_ggx(NdotV, roughness) * geometry_schlick_ggx(NdotL, roughness);
}

vec3 fresnel_schlick(float cos_theta, vec3 F0, vec3 F90) {
    return F0 + (F90 - F0) * pow(clamp(1.0 - cos_theta, 0.0, 1.0), 5.0);
}

float sample_directional_shadow(vec4 light_clip, vec3 N, vec3 L) {
    if (!use_directional_shadow_map) return 1.0;

    vec3 proj = light_clip.xyz / light_clip.w;
    proj = proj * 0.5 + 0.5;

    if (proj.x < 0.0 || proj.x > 1.0 || proj.y < 0.0 || proj.y > 1.0 || proj.z > 1.0) {
        return 1.0;
    }

    float bias = max(0.0015 * (1.0 - dot(N, L)), 0.0004);
    vec2 texel_size = 1.0 / textureSize(directional_shadow_map, 0);
    float visibility = 0.0;

    for (int x = -1; x <= 1; x++) {
        for (int y = -1; y <= 1; y++) {
            float closest_depth = texture(directional_shadow_map, proj.xy + vec2(x, y) * texel_size).r;
            visibility += (proj.z - bias <= closest_depth) ? 1.0 : 0.0;
        }
    }

    return visibility / 9.0;
}

vec3 get_normal_from_map(vec3 sampled_normal, float normal_scale) {
    vec3 N = normalize(world_normal);
    vec3 T = normalize(world_tangent.xyz - dot(world_tangent.xyz, N) * N);
    vec3 B = normalize(cross(N, T)) * world_tangent.w;
    mat3 TBN = mat3(T, B, N);

    vec3 tangent_normal = sampled_normal * 2.0 - 1.0;
    tangent_normal.xy *= normal_scale;
    return normalize(TBN * tangent_normal);
}

void main() {
    vec4 surface = texelFetch(surface_materials, surface_material_index * 3);
    vec4 legacy = texelFetch(surface_materials, surface_material_index * 3 + 1);
    vec4 emission_and_gloss = texelFetch(surface_materials, surface_material_index * 3 + 2);
    int shading_model = int(surface.w);
    bool legacy_model = shading_model >= 2;

    vec4 base_color_sample = sample_channel(
        texture_coordinate_0.xy,
        base_color_texture_binding.x,
        base_color_texture_binding.y,
        vec4(1.0)
    );

    vec4 normal_sample = sample_channel(
        texture_coordinate_0.zw,
        normal_texture_binding.x,
        normal_texture_binding.y,
        vec4(0.5, 0.5, 1.0, 1.0)
    );

    // glTF metallicRoughness: G = roughness, B = metallic
    vec4 mr_sample = sample_channel(
        texture_coordinate_1.xy,
        metallic_roughness_texture_binding.x,
        metallic_roughness_texture_binding.y,
        vec4(1.0)
    );

    vec4 ao_sample = sample_channel(
        texture_coordinate_1.zw,
        ambient_occlusion_texture_binding.x,
        ambient_occlusion_texture_binding.y,
        vec4(default_ambient_occlusion)
    );

    vec3 decoded_base = base_color_texture_binding.x >= 0
        ? srgb_to_linear(base_color_sample.rgb) : base_color_sample.rgb;
    vec3  base_color = decoded_base * base_color_factor.rgb;
    float alpha      = base_color_sample.a * base_color_factor.a;
    float alpha_mode = alpha_parameters.x;
    float alpha_cutoff = alpha_parameters.y;
    float metallic   = clamp(mr_sample.b * material_parameters.x, 0.0, 1.0);
    float roughness  = clamp(mr_sample.g * material_parameters.y, 0.04, 1.0);
    float ao         = mix(1.0, ao_sample.r, clamp(material_parameters.w, 0.0, 1.0));
    if (shading_model == 1) {
        metallic = 0.0;
        float gloss = mr_sample[clamp(int(emission_and_gloss.w), 0, 3)] * material_parameters.y;
        roughness = clamp(1.0 - gloss, 0.04, 1.0);
    }

    if (alpha_mode == ALPHA_MODE_MASK && alpha < alpha_cutoff) {
        discard;
    }

    float coverage = alpha_mode == ALPHA_MODE_BLEND ? clamp(alpha, 0.0, 1.0) : 1.0;
    if (pbr_transparency_pass == 1 && coverage < 1.0) discard;
    if (pbr_transparency_pass == 2 && (coverage <= 0.0 || coverage >= 1.0)) discard;
    if (alpha_mode == ALPHA_MODE_BLEND && coverage <= 0.0 && pbr_transparency_pass != 3) discard;

    vec3 N = get_normal_from_map(normal_sample.rgb, material_parameters.z);
    if (debug_render_normals) {
        /*
        display the final mapped world-space normal without any lighting,
        shadows, tone mapping, or gamma correction.
        */
        frag_color = vec4(N * 0.5 + 0.5, 1.0);
        return;
    }
    vec3 V = normalize(camera_position - world_position);

    vec4 specular_sample = sample_channel(specular_texture_coordinate,
        int(specular_parameters.z), int(specular_parameters.w), vec4(1.0));
    int specular_channel = clamp(int(specular_parameters.y), 0, 3);
    float specular_strength = clamp(specular_parameters.x * specular_sample[specular_channel], 0.0, 1.0);
    // KHR_materials_specular weights the dielectric lobe, including grazing
    // reflectance. Metallic reflection stays independent of this strength.
    vec3 F0 = mix(vec3(0.04 * specular_strength), base_color, metallic);
    vec3 F90 = vec3(mix(specular_strength, 1.0, metallic));
    vec3 decoded_specular = int(specular_parameters.z) >= 0
        ? srgb_to_linear(specular_sample.rgb) : specular_sample.rgb;
    vec3 specular_color = surface.rgb * decoded_specular;
    float shininess = legacy.w * mr_sample.g;
    if (shading_model == 1) {
        F0 = clamp(specular_color, 0.0, 1.0);
        F90 = vec3(1.0);
        base_color *= 1.0 - max(F0.r, max(F0.g, F0.b));
    }

    vec3 diffuse_lighting = vec3(0.0);
    vec3 specular_lighting = vec3(0.0);

    for (int i = 0; i < MAX_LIGHTS; i++) {
        if (i >= num_active_lights) break;
        if (!lights[i].enabled) continue;

        vec3 L_unorm = lights[i].position - world_position;
        float distance = length(L_unorm);
        vec3 L = L_unorm / max(distance, 0.0001);
        vec3 H = normalize(V + L);

        float attenuation = 1.0 / max(distance * distance, 0.0001);
        float range_fade = 1.0;
        if (lights[i].range > 0.0) {
            range_fade = clamp(1.0 - pow(distance / lights[i].range, 4.0), 0.0, 1.0);
        }
        vec3 radiance = lights[i].color * lights[i].intensity * attenuation * range_fade;

        float D = distribution_ggx(N, H, roughness);
        float G = geometry_smith(N, V, L, roughness);
        vec3  F = fresnel_schlick(max(dot(H, V), 0.0), F0, F90);

        vec3  numerator   = D * G * F;
        float denominator = 4.0 * max(dot(N, V), 0.0) * max(dot(N, L), 0.0) + 0.0001;
        vec3  specular    = numerator / denominator;

        vec3 kS = F;
        vec3 kD = (vec3(1.0) - kS) * (1.0 - metallic);

        float NdotL = max(dot(N, L), 0.0);

        vec3 diffuse = kD * base_color / PI;
        if (legacy_model) {
            diffuse = base_color;
            specular = legacy_specular(shading_model, N, V, L, specular_color, shininess);
        }
        diffuse_lighting += diffuse * radiance * NdotL;
        specular_lighting += specular * radiance * (legacy_model ? 1.0 : NdotL);
    }

    for (int i = 0; i < MAX_SPOT_LIGHTS; i++) {
        if (i >= num_active_spot_lights) break;
        if (!spot_lights[i].enabled) continue;

        vec3 L_unorm = spot_lights[i].position - world_position;
        float distance = length(L_unorm);
        vec3 L = L_unorm / max(distance, 0.0001);

        float spot_cos = dot(normalize(spot_lights[i].direction), -L);
        float spot_fade = clamp((spot_cos - spot_lights[i].outer_cos) / max(spot_lights[i].inner_cos - spot_lights[i].outer_cos, 0.0001), 0.0, 1.0);

        float range_fade = 1.0;
        if (spot_lights[i].range > 0.0) {
            range_fade = clamp(1.0 - pow(distance / spot_lights[i].range, 4.0), 0.0, 1.0);
        }

        vec3 H = normalize(V + L);
        float D = distribution_ggx(N, H, roughness);
        float G = geometry_smith(N, V, L, roughness);
        vec3  F = fresnel_schlick(max(dot(H, V), 0.0), F0, F90);

        vec3  numerator   = D * G * F;
        float denominator = 4.0 * max(dot(N, V), 0.0) * max(dot(N, L), 0.0) + 0.0001;
        vec3  specular    = numerator / denominator;

        vec3 kS = F;
        vec3 kD = (vec3(1.0) - kS) * (1.0 - metallic);

        float attenuation = 1.0 / max(distance * distance, 0.0001);
        vec3 radiance = spot_lights[i].color * spot_lights[i].intensity * attenuation * spot_fade * range_fade;
        float NdotL = max(dot(N, L), 0.0);

        vec3 diffuse = kD * base_color / PI;
        if (legacy_model) {
            diffuse = base_color;
            specular = legacy_specular(shading_model, N, V, L, specular_color, shininess);
        }
        diffuse_lighting += diffuse * radiance * NdotL;
        specular_lighting += specular * radiance * (legacy_model ? 1.0 : NdotL);
    }

    if (directional_light.enabled) {
        vec3 L = normalize(-directional_light.direction);
        vec3 H = normalize(V + L);

        float D = distribution_ggx(N, H, roughness);
        float G = geometry_smith(N, V, L, roughness);
        vec3  F = fresnel_schlick(max(dot(H, V), 0.0), F0, F90);

        vec3  numerator   = D * G * F;
        float denominator = 4.0 * max(dot(N, V), 0.0) * max(dot(N, L), 0.0) + 0.0001;
        vec3  specular    = numerator / denominator;

        vec3 kS = F;
        vec3 kD = (vec3(1.0) - kS) * (1.0 - metallic);

        float NdotL = max(dot(N, L), 0.0);
        float shadow_visibility = sample_directional_shadow(light_clip_position, N, L);
        vec3 radiance = directional_light.color * directional_light.intensity;

        vec3 diffuse = kD * base_color / PI;
        if (legacy_model) {
            diffuse = base_color;
            specular = legacy_specular(shading_model, N, V, L, specular_color, shininess);
        }
        diffuse_lighting += diffuse * radiance * NdotL * shadow_visibility;
        specular_lighting += specular * radiance * (legacy_model ? 1.0 : NdotL) * shadow_visibility;
    }

    vec3 ambient;
    if (skylight_enabled) {
        vec3 diffuse_environment = skylight_fallback_radiance;
        if (use_diffuse_irradiance_cubemap) {
            diffuse_environment = texture(diffuse_irradiance_cubemap, N).rgb;
        }
        vec3 environment_fresnel = fresnel_schlick(max(dot(N, V), 0.0), F0, F90);
        vec3 environment_kD = (vec3(1.0) - environment_fresnel) * (1.0 - metallic);
        ambient = environment_kD * base_color * diffuse_environment
            * skylight_color * skylight_intensity * ao;
    } else {
        // Preserve the legacy scene appearance until a Skylight is added.
        ambient = vec3(ambient_strength) * base_color * ao;
    }
    vec3 env_specular = vec3(0.0);
    if (legacy_model) ambient = ambient_strength * legacy.rgb * ao;

    if (use_reflection_cubemap && !legacy_model) {
        vec3 R = reflect(-V, N);
        vec3 env_color = textureLod(reflection_cubemap, R, roughness * reflection_max_mip_level).rgb;
        float NoV = max(dot(N, V), 0.0);
        vec2 brdf;
        if (use_environment_brdf) {
            brdf = texture(environment_brdf, vec2(NoV, roughness)).rg;
        } else {
            // Karis' analytic split-sum fallback for cubemap-only callers:
            // unrealengine.com/blog/physically-based-shading-on-mobile
            vec4 r = roughness * vec4(-1.0, -0.0275, -0.572, 0.022)
                + vec4(1.0, 0.0425, 1.04, -0.04);
            float a = min(r.x * r.x, exp2(-9.28 * NoV)) * r.x + r.y;
            brdf = vec2(-1.04, 1.04) * a + r.zw;
        }
        env_specular = env_color * max(F0 * brdf.x + F90 * brdf.y, vec3(0.0)) * reflection_strength * ao;
    }

    vec3 color;
    float output_alpha = alpha;
    if (pbr_transparency_pass == 3) {
        // Retain the existing glass approximation only for explicit
        // transmission materials. BLEND alone describes coverage, not glass.
        vec3 F = fresnel_schlick(max(dot(N, V), 0.0), F0, F90);
        float fresnel_alpha = clamp(max(max(F.r, F.g), F.b) * 0.35, 0.0, 0.35);
        output_alpha = clamp(max(alpha, fresnel_alpha), 0.0, 0.95);
    } else {
        output_alpha = coverage;
    }
    // Straight-alpha color: the blend state applies coverage exactly once.
    color = ambient + diffuse_lighting + specular_lighting + env_specular + emission_and_gloss.rgb;
    if (shading_model == 5) color = base_color + emission_and_gloss.rgb;

    color = tone_map_aces_to_srgb(color);

    frag_color = vec4(color, output_alpha);
}
