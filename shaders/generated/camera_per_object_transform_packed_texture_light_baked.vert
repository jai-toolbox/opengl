#version 330 core
// Generated from Jai procedure light_baked_vertex_shader.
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
in vec3 position;
in vec3 passthrough_normal;
in vec4 passthrough_tangent;
in vec4 passthrough_base_color_and_normal_texture_coordinates;
in vec4 passthrough_metallic_roughness_and_ambient_occlusion_texture_coordinates;
in vec4 passthrough_emissive_and_lightmap_texture_coordinates;
in vec4 passthrough_base_color_factor;
in vec4 passthrough_material_parameters;
in vec3 passthrough_emissive_factor;
in vec2 passthrough_alpha_parameters;
in uvec4 passthrough_base_color_and_normal_texture_indices;
in uvec4 passthrough_metallic_roughness_and_ambient_occlusion_texture_indices;
in uvec4 passthrough_emissive_and_lightmap_texture_indices;
in uint local_to_world_index;
out vec3 passthrough_world_position;
out vec3 passthrough_world_normal;
out vec4 passthrough_world_tangent;
out vec2 passthrough_base_uv;
out vec2 passthrough_normal_uv;
out vec2 passthrough_metallic_uv;
out vec2 passthrough_occlusion_uv;
out vec2 passthrough_emission_uv;
out vec2 passthrough_lightmap_uv;
flat out vec4 passthrough_base_factor;
flat out vec4 passthrough_material_values;
flat out vec3 passthrough_emission_factor;
flat out vec2 passthrough_alpha_settings;
flat out uint passthrough_base_page;
flat out uint passthrough_base_bounds;
flat out uint passthrough_normal_page;
flat out uint passthrough_normal_bounds;
flat out uint passthrough_metallic_page;
flat out uint passthrough_metallic_bounds;
flat out uint passthrough_occlusion_page;
flat out uint passthrough_occlusion_bounds;
flat out uint passthrough_emission_page;
flat out uint passthrough_emission_bounds;
flat out uint passthrough_lightmap_atlas;
uniform mat4 camera_to_clip;
uniform mat4 world_to_camera;
uniform mat4 local_to_world_matrices[1024];

void main() {
    mat4 matrix = local_to_world_matrices[local_to_world_index];
    vec4 local_position = (matrix * vec4(position.x, position.y, position.z, 1.0));
    vec4 normal = (matrix * vec4(passthrough_normal.x, passthrough_normal.y, passthrough_normal.z, 0.0));
    vec4 tangent = (matrix * vec4(passthrough_tangent.x, passthrough_tangent.y, passthrough_tangent.z, 0.0));
    vec3 tangent3 = normalize(tangent.xyz);
    gl_Position = ((camera_to_clip * world_to_camera) * local_position);
    passthrough_world_position = local_position.xyz;
    passthrough_world_normal = normalize(normal.xyz);
    passthrough_world_tangent = vec4(tangent3.x, tangent3.y, tangent3.z, passthrough_tangent.w);
    passthrough_base_uv = passthrough_base_color_and_normal_texture_coordinates.xy;
    passthrough_normal_uv = passthrough_base_color_and_normal_texture_coordinates.zw;
    passthrough_metallic_uv = passthrough_metallic_roughness_and_ambient_occlusion_texture_coordinates.xy;
    passthrough_occlusion_uv = passthrough_metallic_roughness_and_ambient_occlusion_texture_coordinates.zw;
    passthrough_emission_uv = passthrough_emissive_and_lightmap_texture_coordinates.xy;
    passthrough_lightmap_uv = passthrough_emissive_and_lightmap_texture_coordinates.zw;
    passthrough_base_factor = passthrough_base_color_factor;
    passthrough_material_values = passthrough_material_parameters;
    passthrough_emission_factor = passthrough_emissive_factor;
    passthrough_alpha_settings = passthrough_alpha_parameters;
    passthrough_base_page = passthrough_base_color_and_normal_texture_indices.x;
    passthrough_base_bounds = passthrough_base_color_and_normal_texture_indices.y;
    passthrough_normal_page = passthrough_base_color_and_normal_texture_indices.z;
    passthrough_normal_bounds = passthrough_base_color_and_normal_texture_indices.w;
    passthrough_metallic_page = passthrough_metallic_roughness_and_ambient_occlusion_texture_indices.x;
    passthrough_metallic_bounds = passthrough_metallic_roughness_and_ambient_occlusion_texture_indices.y;
    passthrough_occlusion_page = passthrough_metallic_roughness_and_ambient_occlusion_texture_indices.z;
    passthrough_occlusion_bounds = passthrough_metallic_roughness_and_ambient_occlusion_texture_indices.w;
    passthrough_emission_page = passthrough_emissive_and_lightmap_texture_indices.x;
    passthrough_emission_bounds = passthrough_emissive_and_lightmap_texture_indices.y;
    passthrough_lightmap_atlas = passthrough_emissive_and_lightmap_texture_indices.z;
}
