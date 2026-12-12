#version 330 core
// Generated from Jai procedure deferred_lighting_vertex_shader.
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
in vec4 passthrough_rgba_color;
in vec2 passthrough_texture_coordinate;
out vec2 passthrough_uv;
out vec4 passthrough_tint_rgba;
uniform vec2 aspect_ratio;

vec4 jai_ui_aspect_corrected_position(vec3 position, vec2 aspect_ratio) {
    float aspect = (aspect_ratio.x / aspect_ratio.y);
    vec4 result = vec4(position.x, position.y, position.z, 1.0);
    if ((aspect > 1.0)) {
        result.x /= aspect;
    } else {
        result.y *= aspect;
    }
    return result;
}

void main() {
    gl_Position = jai_ui_aspect_corrected_position(position, aspect_ratio);
    passthrough_uv = passthrough_texture_coordinate;
    passthrough_tint_rgba = passthrough_rgba_color;
}
