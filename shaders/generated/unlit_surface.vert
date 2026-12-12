#version 330 core
// Generated from Jai procedure unlit_vertex_shader.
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
in vec2 passthrough_uv;
in vec4 passthrough_base_color_factor;
in vec4 passthrough_alpha_parameters;
in ivec2 passthrough_texture_binding;
in uint local_to_world_index;
out vec2 passthrough_surface_uv;
flat out vec4 passthrough_base_factor;
flat out vec2 passthrough_alpha_settings;
flat out ivec2 passthrough_binding;
uniform mat4 camera_to_clip;
uniform mat4 world_to_camera;
uniform mat4 local_to_world_matrices[1024];

vec4 jai_camera_object_clip_position(mat4 camera_to_clip, mat4 world_to_camera, mat4 local_to_world, vec3 position) {
    return (((camera_to_clip * world_to_camera) * local_to_world) * vec4(position.x, position.y, position.z, 1.0));
}

void main() {
    gl_Position = jai_camera_object_clip_position(camera_to_clip, world_to_camera, local_to_world_matrices[local_to_world_index], position);
    passthrough_surface_uv = passthrough_uv;
    passthrough_base_factor = passthrough_base_color_factor;
    passthrough_alpha_settings = passthrough_alpha_parameters.xy;
    passthrough_binding = passthrough_texture_binding;
}
