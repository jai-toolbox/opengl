#version 330 core
// Generated from Jai procedure lit_color_vertex_shader.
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
in vec3 color;
out vec3 passthrough_surface_normal;
out vec3 passthrough_tint;
uniform float angle;

vec3 jai_rotate_lit_color(vec3 p, float angle) {
    float cy = cos(angle);
    float sy = sin(angle);
    float cx = cos((angle * 0.63));
    float sx = sin((angle * 0.63));
    vec3 xz = vec3(((p.x * cy) + (p.z * sy)), p.y, ((-(p.x) * sy) + (p.z * cy)));
    return vec3(xz.x, ((xz.y * cx) - (xz.z * sx)), ((xz.y * sx) + (xz.z * cx)));
}

void main() {
    vec3 p = jai_rotate_lit_color(position, angle);
    p.z += 4.0;
    gl_Position = vec4((p.x / p.z), (p.y / p.z), (p.z / 100.0), 1.0);
    passthrough_surface_normal = normalize(jai_rotate_lit_color(normal, angle));
    passthrough_tint = color;
}
