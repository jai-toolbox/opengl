#version 330 core
// Generated from Jai procedure grid_vertex_shader.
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
out vec3 passthrough_world_position;
uniform mat4 camera_to_clip = mat4(1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1);
uniform mat4 world_to_camera = mat4(1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1);
uniform vec3 camera_position;
uniform float grid_size = 100.0;
uniform int grid_plane = 0;
uniform float grid_clip_depth_offset = 0.0;
uniform bool grid_at_far_depth = false;

void main() {
    int i = gl_VertexID;
    float u = -(grid_size);
    float v = -(grid_size);
    if ((((i == 1) || (i == 2)) || (i == 3))) {
        u = grid_size;
    }
    if ((((i == 1) || (i == 3)) || (i == 5))) {
        v = grid_size;
    }
    vec3 eye = camera_position;
    vec3 p;
    if ((grid_plane == 0)) {
        p = vec3((u + eye.x), 0.0, (v + eye.z));
    } else     if ((grid_plane == 1)) {
        p = vec3((u + eye.x), (v + eye.y), 0.0);
    } else {
        p = vec3(0.0, (u + eye.y), (v + eye.z));
    }
    passthrough_world_position = p;
    vec4 clip = ((camera_to_clip * world_to_camera) * vec4(p.x, p.y, p.z, 1.0));
    if (grid_at_far_depth) {
        clip.z = clip.w;
    } else {
        clip.z += grid_clip_depth_offset;
    }
    gl_Position = clip;
}
