#version 330 core
// Generated from Jai procedure skeletal_color_vertex_shader.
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
in vec3 passthrough_rgb_color;
in ivec4 bone_transform_indices;
in vec4 bone_weights;
in uint local_to_world_index;
out vec3 passthrough_tint_rgb;
uniform mat4 camera_to_clip;
uniform mat4 world_to_camera;
uniform mat4 local_to_world_matrices[1024];
uniform mat4 bone_animation_transforms[100];

vec4 jai_bone_color_contribution(mat4 table[100], int index, float weight, vec4 position) {
    if ((((index < 0) || (index >= 100)) || (weight <= 0.0))) {
        return vec4(0.0);
    }
    return ((table[index] * position) * weight);
}

void main() {
    vec4 p = vec4(position.x, position.y, position.z, 1.0);
    ivec4 ids = bone_transform_indices;
    vec4 weights = bone_weights;
    float total = 0.0;
    if ((((ids.x >= 0) && (ids.x < 100)) && (weights.x > 0.0))) {
        total += weights.x;
    }
    if ((((ids.y >= 0) && (ids.y < 100)) && (weights.y > 0.0))) {
        total += weights.y;
    }
    if ((((ids.z >= 0) && (ids.z < 100)) && (weights.z > 0.0))) {
        total += weights.z;
    }
    if ((((ids.w >= 0) && (ids.w < 100)) && (weights.w > 0.0))) {
        total += weights.w;
    }
    if ((total > 0.0)) {
        p = (((jai_bone_color_contribution(bone_animation_transforms, ids.x, weights.x, p) + jai_bone_color_contribution(bone_animation_transforms, ids.y, weights.y, p)) + jai_bone_color_contribution(bone_animation_transforms, ids.z, weights.z, p)) + jai_bone_color_contribution(bone_animation_transforms, ids.w, weights.w, p));
    }
    gl_Position = (((camera_to_clip * world_to_camera) * local_to_world_matrices[local_to_world_index]) * p);
    passthrough_tint_rgb = passthrough_rgb_color;
}
