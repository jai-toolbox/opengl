#version 330 core
// Generated from Jai procedure skybox_vertex_shader.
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
out vec3 passthrough_cubemap_direction;
uniform mat4 world_to_camera;
uniform mat4 camera_to_clip;

void main() {
    vec4 clip = ((camera_to_clip * world_to_camera) * vec4(position.x, position.y, position.z, 1.0));
    gl_Position = vec4(clip.x, clip.y, clip.w, clip.w);
    passthrough_cubemap_direction = position;
}
