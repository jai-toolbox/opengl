#version 330 core
// Generated from Jai procedure skeletal_animation_lit_material_vertex_shader.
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
struct Lit_Material_Transform_Result {
    vec4 position;
    vec3 normal;
    vec3 tangent;
};
struct GLSL_Vertex_Shader_Input_Built_In_Variables {
    int vertex_index;
    int instance_index;
};
struct Lit_Material_Vertex {
    vec3 position;
    vec3 normal;
    vec3 tangent;
    vec2 uv;
    int material_index;
    uint local_to_world_index;
    GLSL_Vertex_Shader_Input_Built_In_Variables gpu;
};
struct Skeletal_Animation_Lit_Material_Vertex {
    Lit_Material_Vertex lit_material;
    uvec4 bone_indices;
    vec4 bone_weights;
};
in vec3 position;
in vec3 normal;
in vec3 tangent;
in vec2 uv;
in int material_index;
in uint local_to_world_index;
in uvec4 bone_indices;
in vec4 bone_weights;
out vec3 passthrough_world_position;
out vec3 passthrough_normal;
out vec3 passthrough_tangent;
out vec2 passthrough_uv;
flat out int passthrough_material_index;
uniform mat4 local_to_world_matrices[1024];
uniform mat4 world_to_camera;
uniform mat4 camera_to_clip;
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

Lit_Material_Transform_Result jai_skeletal_animation_lit_material_world_geometry(mat4 local_to_world, mat4 bone_transforms[100], Skeletal_Animation_Lit_Material_Vertex jai_var_input) {
    vec4 p = jai_lit_material_skeletal_animation(bone_transforms, jai_var_input.bone_indices, jai_var_input.bone_weights, vec4(jai_var_input.lit_material.position.x, jai_var_input.lit_material.position.y, jai_var_input.lit_material.position.z, 1.0));
    vec4 n = jai_lit_material_skeletal_animation(bone_transforms, jai_var_input.bone_indices, jai_var_input.bone_weights, vec4(jai_var_input.lit_material.normal.x, jai_var_input.lit_material.normal.y, jai_var_input.lit_material.normal.z, 0.0));
    vec4 t = jai_lit_material_skeletal_animation(bone_transforms, jai_var_input.bone_indices, jai_var_input.bone_weights, vec4(jai_var_input.lit_material.tangent.x, jai_var_input.lit_material.tangent.y, jai_var_input.lit_material.tangent.z, 0.0));
    p.w = 1.0;
    p = (local_to_world * p);
    n = (local_to_world * n);
    t = (local_to_world * t);
    return Lit_Material_Transform_Result(p, normalize(vec3(n.x, n.y, n.z)), normalize(vec3(t.x, t.y, t.z)));
}

void main() {
    Skeletal_Animation_Lit_Material_Vertex jai_var_input;
    jai_var_input.lit_material.position = position;
    jai_var_input.lit_material.normal = normal;
    jai_var_input.lit_material.tangent = tangent;
    jai_var_input.lit_material.uv = uv;
    jai_var_input.lit_material.material_index = material_index;
    jai_var_input.lit_material.local_to_world_index = local_to_world_index;
    jai_var_input.lit_material.gpu.vertex_index = gl_VertexID;
    jai_var_input.lit_material.gpu.instance_index = gl_InstanceID;
    jai_var_input.bone_indices = bone_indices;
    jai_var_input.bone_weights = bone_weights;
    Lit_Material_Transform_Result world = jai_skeletal_animation_lit_material_world_geometry(local_to_world_matrices[jai_var_input.lit_material.local_to_world_index], bone_transforms, jai_var_input);
    gl_Position = ((camera_to_clip * world_to_camera) * world.position);
    passthrough_world_position = vec3(world.position.x, world.position.y, world.position.z);
    passthrough_normal = world.normal;
    passthrough_tangent = world.tangent;
    passthrough_uv = jai_var_input.lit_material.uv;
    passthrough_material_index = jai_var_input.lit_material.material_index;
}
