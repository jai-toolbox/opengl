#version 330 core
// Generated from Jai procedure deferred_geometry_vertex_shader.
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
in vec3 passthrough_normal;
in uint local_to_world_index;
out vec3 passthrough_world_space_position;
out vec3 passthrough_tint_rgb;
out vec3 passthrough_surface_normal;
uniform mat4 camera_to_clip;
uniform mat4 world_to_camera;
uniform mat4 local_to_world_matrices[1024];

void main() {
    vec4 p = (local_to_world_matrices[local_to_world_index] * vec4(position.x, position.y, position.z, 1.0));
    gl_Position = ((camera_to_clip * world_to_camera) * p);
    passthrough_world_space_position = p.xyz;
    passthrough_tint_rgb = passthrough_rgb_color;
    passthrough_surface_normal = passthrough_normal;
}
