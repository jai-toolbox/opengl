#version 330 core
// Generated from Jai procedure selection_outline_fragment_shader.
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
layout(location=0) out vec4 gpu_rendering_pipeline_stage_attachment_color;
uniform TextureUnitSampler2D selected_depth_texture;
uniform TextureUnitSampler2D scene_depth_texture;
uniform vec4 rgba_color;
uniform float occluded_alpha = 0.32;
uniform float depth_epsilon = (3.0 / float((1 << 23)));
uniform uint thickness_px = 2u;
uniform vec2 viewport_origin;

void main() {
    bool jai_fragment_discarded = false;
    ivec2 current_pixel = ivec2(int((gl_FragCoord.x - viewport_origin.x)), int((gl_FragCoord.y - viewport_origin.y)));
    float center_depth = texelFetch(selected_depth_texture, current_pixel, 0).x;
    bool object_rendered_here = (center_depth < 1.0);
    if (object_rendered_here) {
        jai_fragment_discarded = true;
        if (jai_fragment_discarded) discard;
        return;
    }
    ivec2 selected_depth_texture_dims = textureSize(selected_depth_texture, 0);
    int thickness = int(thickness_px);
    int radius_squared = (thickness * thickness);
    int nearest_selected_pixel_distance_squared = (radius_squared + 1);
    ivec2 nearest_selected_pixel = current_pixel;
    float nearest_selected_pixel_depth = 1.0;
    for (int dx = -(thickness), jai_glsl_range_end_0 = thickness; dx <= jai_glsl_range_end_0; ++dx) {
        for (int dy = -(thickness), jai_glsl_range_end_1 = thickness; dy <= jai_glsl_range_end_1; ++dy) {
            int distance_squared = ((dx * dx) + (dy * dy));
            bool is_center_pixel = (distance_squared == 0);
            bool outside_outline_radius = (distance_squared > radius_squared);
            bool not_closer_than_best = (distance_squared >= nearest_selected_pixel_distance_squared);
            if (((is_center_pixel || outside_outline_radius) || not_closer_than_best)) {
                continue;
            }
            ivec2 neighbor = ivec2((current_pixel.x + int(dx)), (current_pixel.y + int(dy)));
            bool outside_width = ((neighbor.x < 0) || (neighbor.x >= selected_depth_texture_dims.x));
            bool outside_height = ((neighbor.y < 0) || (neighbor.y >= selected_depth_texture_dims.y));
            if ((outside_width || outside_height)) {
                continue;
            }
            float depth = texelFetch(selected_depth_texture, neighbor, 0).x;
            bool neighbor_is_object = (depth < 1.0);
            if (neighbor_is_object) {
                nearest_selected_pixel_distance_squared = int(distance_squared);
                nearest_selected_pixel_depth = depth;
                nearest_selected_pixel = neighbor;
            }
        }
    }
    bool no_selected_texel_within_outline_radius = (nearest_selected_pixel_depth == 1.0);
    if (no_selected_texel_within_outline_radius) {
        jai_fragment_discarded = true;
        if (jai_fragment_discarded) discard;
        return;
    }
    float scene_depth = texelFetch(scene_depth_texture, nearest_selected_pixel, 0).x;
    vec4 color = rgba_color;
    bool selection_is_occluded = (nearest_selected_pixel_depth > (scene_depth + depth_epsilon));
    if (selection_is_occluded) {
        color.w *= occluded_alpha;
    }
    jai_fragment_discarded = false;
    gpu_rendering_pipeline_stage_attachment_color = color;
    if (jai_fragment_discarded) discard;
}
