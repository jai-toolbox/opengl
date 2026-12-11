#version 330 core
// Generated from Jai procedure skeletal_animation_shadow_depth_vertex_shader.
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
in vec3 position;
in vec3 normal;
in vec3 tangent;
in vec2 uv;
in int material_index;
in uint local_to_world_index;
in uvec4 bone_indices;
in vec4 bone_weights;
uniform mat4 local_to_world_matrices[1024];
uniform mat4 world_to_light_clip;
uniform mat4 bone_transforms[100];

vec4 jai_lit_material_bone_transform(mat4 table[100], int index, vec4 value) {
    return (table[index] * value);
}

vec4 jai_lit_material_skeletal_animation_contribution(mat4 table[100], uint index, float weight, vec4 value) {
    if (((index >= 100u) || (weight <= 0.0))) {
        return vec4(0.0);
    }
    return (jai_lit_material_bone_transform(table, int(index), value) * weight);
}

vec4 jai_lit_material_skeletal_animation(mat4 table[100], uvec4 indices, vec4 weights, vec4 value) {
    float total = 0.0;
    if (((indices.x < 100u) && (weights.x > 0.0))) {
        total += weights.x;
    }
    if (((indices.y < 100u) && (weights.y > 0.0))) {
        total += weights.y;
    }
    if (((indices.z < 100u) && (weights.z > 0.0))) {
        total += weights.z;
    }
    if (((indices.w < 100u) && (weights.w > 0.0))) {
        total += weights.w;
    }
    if ((total <= 0.0)) {
        return value;
    }
    return (((jai_lit_material_skeletal_animation_contribution(table, indices.x, weights.x, value) + jai_lit_material_skeletal_animation_contribution(table, indices.y, weights.y, value)) + jai_lit_material_skeletal_animation_contribution(table, indices.z, weights.z, value)) + jai_lit_material_skeletal_animation_contribution(table, indices.w, weights.w, value));
}

void main() {
    vec4 local = jai_lit_material_skeletal_animation(bone_transforms, bone_indices, bone_weights, vec4(position.x, position.y, position.z, 1.0));
    local.w = 1.0;
    vec4 world = (local_to_world_matrices[local_to_world_index] * local);
    gl_Position = (world_to_light_clip * world);
}
