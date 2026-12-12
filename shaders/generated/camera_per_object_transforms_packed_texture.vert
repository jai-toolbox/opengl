#version 330 core
// Generated from Jai procedure packed_vertex_shader.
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
in vec2 passthrough_texture_coordinate;
in int passthrough_packed_texture_index;
in int passthrough_packed_texture_bounding_box_index;
in uint local_to_world_index;
out vec2 passthrough_uv;
flat out int passthrough_page;
flat out int passthrough_bounds_index;
uniform mat4 camera_to_clip;
uniform mat4 world_to_camera;
uniform mat4 local_to_world_matrices[1024];

vec4 jai_camera_object_clip_position(mat4 camera_to_clip, mat4 world_to_camera, mat4 local_to_world, vec3 position) {
    return (((camera_to_clip * world_to_camera) * local_to_world) * vec4(position.x, position.y, position.z, 1.0));
}

void main() {
    gl_Position = jai_camera_object_clip_position(camera_to_clip, world_to_camera, local_to_world_matrices[local_to_world_index], position);
    passthrough_uv = passthrough_texture_coordinate;
    passthrough_page = passthrough_packed_texture_index;
    passthrough_bounds_index = passthrough_packed_texture_bounding_box_index;
}
