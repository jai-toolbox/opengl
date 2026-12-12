#version 330 core
// Generated from Jai procedure skeletal_pbr_packed_vertex_shader.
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
struct GLSL_Vertex_Shader_Input_Built_In_Variables {
    int vertex_index;
    int instance_index;
};
struct PBR_Packed_Vertex {
    GLSL_Vertex_Shader_Input_Built_In_Variables gpu;
    vec3 position;
    vec3 passthrough_normal;
    vec4 passthrough_tangent;
    vec4 passthrough_texture_coordinate_0;
    vec4 passthrough_texture_coordinate_1;
    vec4 passthrough_base_color_factor;
    vec4 passthrough_material_parameters;
    vec4 passthrough_alpha_parameters;
    vec4 passthrough_specular_parameters;
    ivec2 passthrough_base_color_texture_binding;
    ivec2 passthrough_normal_texture_binding;
    ivec2 passthrough_metallic_roughness_texture_binding;
    ivec2 passthrough_ambient_occlusion_texture_binding;
    uint local_to_world_index;
};
struct GLSL_Vertex_Shader_Output_Built_In_Variables {
    vec4 position;
};
struct GLSL_Flat_Interpolation_Fields {
    int jai_empty_marker;
};
struct PBR_Packed_Material_Varyings {
    GLSL_Flat_Interpolation_Fields interpolation;
    vec4 base_factor;
    vec4 material_values;
    vec4 specular_values;
    vec2 alpha_settings;
    ivec2 base_binding;
    ivec2 normal_binding;
    ivec2 metallic_binding;
    ivec2 occlusion_binding;
    int material_slot;
};
struct PBR_Packed_Vertex_Output {
    GLSL_Vertex_Shader_Output_Built_In_Variables gpu;
    vec3 world_position;
    vec3 world_normal;
    vec4 world_tangent;
    vec4 combined_uv0;
    vec4 combined_uv1;
    vec2 specular_uv;
    vec4 light_clip_position;
    PBR_Packed_Material_Varyings material;
};
struct Skeletal_PBR_Packed_Vertex {
    PBR_Packed_Vertex mesh;
    ivec4 bone_transform_indices;
    vec4 bone_weights;
};
in vec3 position;
in vec3 passthrough_normal;
in vec4 passthrough_tangent;
in vec4 passthrough_texture_coordinate_0;
in vec4 passthrough_texture_coordinate_1;
in vec4 passthrough_base_color_factor;
in vec4 passthrough_material_parameters;
in vec4 passthrough_alpha_parameters;
in vec4 passthrough_specular_parameters;
in ivec2 passthrough_base_color_texture_binding;
in ivec2 passthrough_normal_texture_binding;
in ivec2 passthrough_metallic_roughness_texture_binding;
in ivec2 passthrough_ambient_occlusion_texture_binding;
in uint local_to_world_index;
in ivec4 bone_transform_indices;
in vec4 bone_weights;
out vec3 passthrough_world_position;
out vec3 passthrough_world_normal;
out vec4 passthrough_world_tangent;
out vec4 passthrough_combined_uv0;
out vec4 passthrough_combined_uv1;
out vec2 passthrough_specular_uv;
out vec4 passthrough_light_clip_position;
flat out vec4 passthrough_base_factor;
flat out vec4 passthrough_material_values;
flat out vec4 passthrough_specular_values;
flat out vec2 passthrough_alpha_settings;
flat out ivec2 passthrough_base_binding;
flat out ivec2 passthrough_normal_binding;
flat out ivec2 passthrough_metallic_binding;
flat out ivec2 passthrough_occlusion_binding;
flat out int passthrough_material_slot;
uniform mat4 camera_to_clip;
uniform mat4 world_to_camera;
uniform mat4 world_to_light_clip;
uniform mat4 local_to_world_matrices[1024];
uniform mat4 bone_animation_transforms[100];

mat4 jai_pbr_bone_matrix(mat4 table[100], int index, float weight) {
    if ((((index < 0) || (index >= 100)) || (weight <= 0.0))) {
        return mat4(0.0);
    }
    return (table[index] * weight);
}

mat4 jai_pbr_animation_matrix(mat4 table[100], ivec4 ids, vec4 weights) {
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
    if ((total <= 0.0)) {
        return mat4(1.0);
    }
    return (((jai_pbr_bone_matrix(table, ids.x, weights.x) + jai_pbr_bone_matrix(table, ids.y, weights.y)) + jai_pbr_bone_matrix(table, ids.z, weights.z)) + jai_pbr_bone_matrix(table, ids.w, weights.w));
}

void jai_pbr_packed_vertex_values(mat4 camera_to_clip, mat4 world_to_camera, mat4 world_to_light_clip, mat4 local_to_world, mat4 animation, PBR_Packed_Vertex jai_var_input, out PBR_Packed_Vertex_Output jai_var_output) {
    vec4 p = (local_to_world * (animation * vec4(jai_var_input.position.x, jai_var_input.position.y, jai_var_input.position.z, 1.0)));
    mat3 tangent_matrix = (mat3(local_to_world) * mat3(animation));
    mat3 normal_matrix = transpose(inverse(tangent_matrix));
    float handedness = 1.0;
    if ((determinant(tangent_matrix) < 0.0)) {
        handedness = -(1.0);
    }
    vec3 tangent = normalize((tangent_matrix * jai_var_input.passthrough_tangent.xyz));
    jai_var_output.gpu.position = ((camera_to_clip * world_to_camera) * p);
    jai_var_output.world_position = p.xyz;
    jai_var_output.world_normal = normalize((normal_matrix * jai_var_input.passthrough_normal));
    jai_var_output.world_tangent = vec4(tangent.x, tangent.y, tangent.z, (jai_var_input.passthrough_tangent.w * handedness));
    jai_var_output.combined_uv0 = jai_var_input.passthrough_texture_coordinate_0;
    jai_var_output.combined_uv1 = jai_var_input.passthrough_texture_coordinate_1;
    jai_var_output.specular_uv = jai_var_input.passthrough_alpha_parameters.zw;
    jai_var_output.light_clip_position = (world_to_light_clip * p);
    jai_var_output.material.base_factor = jai_var_input.passthrough_base_color_factor;
    jai_var_output.material.material_values = jai_var_input.passthrough_material_parameters;
    jai_var_output.material.alpha_settings = jai_var_input.passthrough_alpha_parameters.xy;
    jai_var_output.material.specular_values = jai_var_input.passthrough_specular_parameters;
    jai_var_output.material.base_binding = jai_var_input.passthrough_base_color_texture_binding;
    jai_var_output.material.normal_binding = jai_var_input.passthrough_normal_texture_binding;
    jai_var_output.material.metallic_binding = jai_var_input.passthrough_metallic_roughness_texture_binding;
    jai_var_output.material.occlusion_binding = jai_var_input.passthrough_ambient_occlusion_texture_binding;
    jai_var_output.material.material_slot = int(jai_var_input.local_to_world_index);
}

void main() {
    Skeletal_PBR_Packed_Vertex jai_var_input;
    jai_var_input.mesh.gpu.vertex_index = gl_VertexID;
    jai_var_input.mesh.gpu.instance_index = gl_InstanceID;
    jai_var_input.mesh.position = position;
    jai_var_input.mesh.passthrough_normal = passthrough_normal;
    jai_var_input.mesh.passthrough_tangent = passthrough_tangent;
    jai_var_input.mesh.passthrough_texture_coordinate_0 = passthrough_texture_coordinate_0;
    jai_var_input.mesh.passthrough_texture_coordinate_1 = passthrough_texture_coordinate_1;
    jai_var_input.mesh.passthrough_base_color_factor = passthrough_base_color_factor;
    jai_var_input.mesh.passthrough_material_parameters = passthrough_material_parameters;
    jai_var_input.mesh.passthrough_alpha_parameters = passthrough_alpha_parameters;
    jai_var_input.mesh.passthrough_specular_parameters = passthrough_specular_parameters;
    jai_var_input.mesh.passthrough_base_color_texture_binding = passthrough_base_color_texture_binding;
    jai_var_input.mesh.passthrough_normal_texture_binding = passthrough_normal_texture_binding;
    jai_var_input.mesh.passthrough_metallic_roughness_texture_binding = passthrough_metallic_roughness_texture_binding;
    jai_var_input.mesh.passthrough_ambient_occlusion_texture_binding = passthrough_ambient_occlusion_texture_binding;
    jai_var_input.mesh.local_to_world_index = local_to_world_index;
    jai_var_input.bone_transform_indices = bone_transform_indices;
    jai_var_input.bone_weights = bone_weights;
    PBR_Packed_Vertex_Output jai_var_output;
    mat4 animation = jai_pbr_animation_matrix(bone_animation_transforms, jai_var_input.bone_transform_indices, jai_var_input.bone_weights);
    jai_pbr_packed_vertex_values(camera_to_clip, world_to_camera, world_to_light_clip, local_to_world_matrices[jai_var_input.mesh.local_to_world_index], animation, jai_var_input.mesh, jai_var_output);
    gl_Position = jai_var_output.gpu.position;
    passthrough_world_position = jai_var_output.world_position;
    passthrough_world_normal = jai_var_output.world_normal;
    passthrough_world_tangent = jai_var_output.world_tangent;
    passthrough_combined_uv0 = jai_var_output.combined_uv0;
    passthrough_combined_uv1 = jai_var_output.combined_uv1;
    passthrough_specular_uv = jai_var_output.specular_uv;
    passthrough_light_clip_position = jai_var_output.light_clip_position;
    passthrough_base_factor = jai_var_output.material.base_factor;
    passthrough_material_values = jai_var_output.material.material_values;
    passthrough_specular_values = jai_var_output.material.specular_values;
    passthrough_alpha_settings = jai_var_output.material.alpha_settings;
    passthrough_base_binding = jai_var_output.material.base_binding;
    passthrough_normal_binding = jai_var_output.material.normal_binding;
    passthrough_metallic_binding = jai_var_output.material.metallic_binding;
    passthrough_occlusion_binding = jai_var_output.material.occlusion_binding;
    passthrough_material_slot = jai_var_output.material.material_slot;
}
