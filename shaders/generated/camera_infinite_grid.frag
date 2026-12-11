#version 330 core
// Generated from Jai procedure grid_fragment_shader.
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
struct Shader_Vector3_Gradient {
    vec3 value;
    vec3 dx;
    vec3 dy;
};
in vec3 passthrough_world_position;
layout(location=0) out vec4 gpu_rendering_pipeline_stage_attachment_color;
uniform vec3 camera_position;
uniform float grid_size = 100.0;
uniform int grid_plane = 0;
uniform float min_pixels_between_cells = 2.0;
uniform float grid_cell_size = 0.01;
uniform vec4 grid_color_thick = vec4((104.0 / 255.0), (104.0 / 255.0), (104.0 / 255.0), 1.0);
uniform vec4 grid_color_thin = vec4((94.0 / 255.0), (94.0 / 255.0), (94.0 / 255.0), (128.0 / 255.0));
uniform float grid_pass_alpha = 1.0;

vec2 jai_grid_plane_coordinates(vec3 v, int plane) {
    if ((plane == 0)) {
        return vec2(v.x, v.z);
    }
    if ((plane == 1)) {
        return vec2(v.x, v.y);
    }
    return vec2(v.y, v.z);
}

float jai_grid_line_coverage(vec2 uv, float cell_size, vec2 filter_width) {
    vec2 offset = mod(uv, cell_size);
    vec2 normalized = vec2((offset.x / filter_width.x), (offset.y / filter_width.y));
    vec2 one = vec2(1.0, 1.0);
    vec2 coverage = (one - abs(((clamp(normalized, 0.0, 1.0) * 2.0) - one)));
    return max(coverage.x, coverage.y);
}

void main() {
    Shader_Vector3_Gradient gradient_world_position = Shader_Vector3_Gradient(passthrough_world_position, dFdx(passthrough_world_position), dFdy(passthrough_world_position));
    int plane = grid_plane;
    vec2 uv = jai_grid_plane_coordinates(gradient_world_position.value, plane);
    vec2 dx = jai_grid_plane_coordinates(gradient_world_position.dx, plane);
    vec2 dy = jai_grid_plane_coordinates(gradient_world_position.dy, plane);
    vec2 footprint = vec2(length(vec2(dx.x, dy.x)), length(vec2(dx.y, dy.y)));
    float cells = ((length(footprint) * min_pixels_between_cells) / grid_cell_size);
    float lod = max(0.0, ((log(cells) / log(10.0)) + 1.0));
    float fine = (grid_cell_size * pow(10.0, floor(lod)));
    float medium = (fine * 10.0);
    float coarse = (medium * 10.0);
    vec2 width = (footprint * 4.0);
    float fine_alpha = jai_grid_line_coverage(uv, fine, width);
    float medium_alpha = jai_grid_line_coverage(uv, medium, width);
    float coarse_alpha = jai_grid_line_coverage(uv, coarse, width);
    float fade = fract(lod);
    vec4 color;
    if ((coarse_alpha > 0.0)) {
        color = grid_color_thick;
        color.w *= coarse_alpha;
    } else     if ((medium_alpha > 0.0)) {
        color = mix(grid_color_thick, grid_color_thin, fade);
        color.w *= medium_alpha;
    } else {
        color = grid_color_thin;
        color.w *= (fine_alpha * (1.0 - fade));
    }
    vec2 camera_uv = jai_grid_plane_coordinates(camera_position, plane);
    float falloff = (1.0 - clamp((length((uv - camera_uv)) / grid_size), 0.0, 1.0));
    color.w *= (falloff * grid_pass_alpha);
    gpu_rendering_pipeline_stage_attachment_color = color;
}
