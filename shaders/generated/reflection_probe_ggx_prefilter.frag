#version 330 core
// Generated from Jai procedure ggx_prefilter_fragment_shader.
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
layout(location=0) out vec4 gpu_rendering_pipeline_stage_attachment_color;
uniform TextureUnitSamplerCube source_cubemap;
uniform int cube_face;
uniform float roughness;
uniform float mip_size;
uniform float source_resolution;
uniform int sample_count = 64;

vec3 jai_cubemap_direction(vec2 uv, int face) {
    if ((face == 0)) {
        return vec3(1.0, -(uv.y), -(uv.x));
    }
    if ((face == 1)) {
        return vec3(-(1.0), -(uv.y), uv.x);
    }
    if ((face == 2)) {
        return vec3(uv.x, 1.0, uv.y);
    }
    if ((face == 3)) {
        return vec3(uv.x, -(1.0), -(uv.y));
    }
    if ((face == 4)) {
        return vec3(uv.x, -(uv.y), 1.0);
    }
    return vec3(-(uv.x), -(uv.y), -(1.0));
}

float jai_radical_inverse_vdc(uint bits) {
    bits = ((bits << 16u) | (bits >> 16u));
    bits = (((bits & 0x55555555u) << 1u) | ((bits & 0xaaaaaaaau) >> 1u));
    bits = (((bits & 0x33333333u) << 2u) | ((bits & 0xccccccccu) >> 2u));
    bits = (((bits & 0x0f0f0f0fu) << 4u) | ((bits & 0xf0f0f0f0u) >> 4u));
    bits = (((bits & 0x00ff00ffu) << 8u) | ((bits & 0xff00ff00u) >> 8u));
    return (float(bits) * float(2.3283064365386963e-10));
}

vec3 jai_importance_sample_ggx(vec2 sample_point, vec3 normal, float roughness) {
    float pi = 3.1415927;
    float alpha = (roughness * roughness);
    float alpha_squared = (alpha * alpha);
    float phi = ((2.0 * pi) * sample_point.x);
    float cosine = sqrt(((1.0 - sample_point.y) / (1.0 + ((alpha_squared - 1.0) * sample_point.y))));
    float sine = sqrt(max(float(0.0), float((1.0 - (cosine * cosine)))));
    vec3 halfway = vec3((sine * cos(phi)), (sine * sin(phi)), cosine);
    if ((cosine == 1.0)) {
        halfway.x = 0.0;
        halfway.y = 0.0;
    }
    vec3 helper = vec3(1.0, 0.0, 0.0);
    if ((abs(normal.z) < 0.999)) {
        helper = vec3(0.0, 0.0, 1.0);
    }
    vec3 tangent = normalize(cross(helper, normal));
    vec3 bitangent = cross(normal, tangent);
    return normalize((((tangent * halfway.x) + (bitangent * halfway.y)) + (normal * halfway.z)));
}

float jai_environment_distribution_ggx(float normal_dot_halfway, float alpha_squared) {
    float pi = 3.1415927;
    float denominator = (((normal_dot_halfway * normal_dot_halfway) * (alpha_squared - 1.0)) + 1.0);
    return (alpha_squared / max(float(((pi * denominator) * denominator)), float(0.0000001)));
}

void main() {
    float pi = 3.1415927;
    vec2 uv = (gl_FragCoord.xy / mip_size);
    vec3 normal = normalize(jai_cubemap_direction(((uv * 2.0) - vec2(1.0, 1.0)), cube_face));
    if ((roughness <= 0.0001)) {
        vec3 color = max(textureLod(source_cubemap, normal, 0.0).xyz, vec3(0.0));
        gpu_rendering_pipeline_stage_attachment_color = vec4(color.x, color.y, color.z, 1.0);
        return;
    }
    vec3 filtered = vec3(0.0);
    float total_weight = 0.0;
    float texel_angle = ((4.0 * pi) / ((6.0 * source_resolution) * source_resolution));
    float alpha = (roughness * roughness);
    for (int sample_index = 0, jai_glsl_range_end_0 = (sample_count - 1); sample_index <= jai_glsl_range_end_0; ++sample_index) {
        vec2 point = vec2((float(sample_index) / float(sample_count)), jai_radical_inverse_vdc(uint(sample_index)));
        vec3 halfway = jai_importance_sample_ggx(point, normal, roughness);
        vec3 light = normalize(((halfway * (2.0 * dot(normal, halfway))) - normal));
        float no_l = max(float(dot(normal, light)), float(0));
        if ((no_l <= 0.0)) {
            continue;
        }
        float no_h = max(float(dot(normal, halfway)), float(0));
        float ho_v = max(float(dot(halfway, normal)), float(0.0001));
        float density = jai_environment_distribution_ggx(no_h, (alpha * alpha));
        float probability = max(float(((density * no_h) / (4.0 * ho_v))), float(0.000001));
        float sample_angle = (1.0 / (float(sample_count) * probability));
        float mip = max(float(0.0), float((0.5 * log2((sample_angle / texel_angle)))));
        filtered += (textureLod(source_cubemap, light, mip).xyz * no_l);
        total_weight += no_l;
    }
    if ((total_weight > 0.0)) {
        filtered /= total_weight;
    } else {
        filtered = textureLod(source_cubemap, normal, 0.0).xyz;
    }
    filtered = max(filtered, vec3(0.0));
    gpu_rendering_pipeline_stage_attachment_color = vec4(filtered.x, filtered.y, filtered.z, 1.0);
}
