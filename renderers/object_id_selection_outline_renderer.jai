// auto-generated renderer for shader: Object_Id_Selection_Outline
// do not edit manually.

#scope_file
vertex_source :: #import "tbx/virtual_gpu_rendering/shaders/fullscreen";
fragment_source :: #import "tbx/virtual_gpu_rendering/shaders/selection_outline";
#scope_export
Object_Id_Selection_Outline_original_vertex_shader :: vertex_source.fullscreen_quad_vertex_shader;
Object_Id_Selection_Outline_original_fragment_shader :: fragment_source.selection_outline_fragment_shader;

#scope_file
Uniform_Bindings :: struct {
    selected_depth_texture: Cached_Uniform(GL_Texture_Unit);
    scene_depth_texture: Cached_Uniform(GL_Texture_Unit);
    rgba_color: Cached_Uniform(Vector4);
    occluded_alpha: Cached_Uniform(float32);
    depth_epsilon: Cached_Uniform(float32);
    thickness_px: Cached_Uniform(u32);
    viewport_origin: Cached_Uniform(Vector2);
}
#scope_export

Object_Id_Selection_Outline_Renderer :: struct {
    shader_program_gl_handle : GL_Shader_Program_Handle;
    vertex_attribute_array_gl_handle : GL_Vertex_Array_Handle;
    uniform_bindings: Uniform_Bindings;
}

init :: (using renderer : *Object_Id_Selection_Outline_Renderer) -> bool {
    success : bool;
    shader_program_gl_handle, success = create_shader_program(Object_Id_Selection_Outline_Vertex_Source, Object_Id_Selection_Outline_Fragment_Source);
    if !success return false;
    // OpenGL core profile requires a bound VAO even when the vertex shader uses
    // gl_VertexID and supplies every vertex itself. This VAO has no buffers.
    vertex_attribute_array_gl_handle = gl_create_vertex_array();
    cache_uniform_bindings(renderer);

    return true;
}

deinit :: (renderer : *Object_Id_Selection_Outline_Renderer) {
    gl_delete_vertex_array(renderer.vertex_attribute_array_gl_handle);
    gl_delete_shader_program(renderer.shader_program_gl_handle);
    renderer.* = .{};
}
// Refresh destinations after linking; existing owned CPU values survive a rebind.
cache_uniform_bindings :: (using renderer:*Object_Id_Selection_Outline_Renderer) {
    initialize_sampler_units:=uniform_bindings.selected_depth_texture.binding.reference.program==0;
    rebind_cached_uniform(*uniform_bindings.selected_depth_texture,shader_program_gl_handle,"selected_depth_texture");
    rebind_cached_uniform(*uniform_bindings.scene_depth_texture,shader_program_gl_handle,"scene_depth_texture");
    rebind_cached_uniform(*uniform_bindings.rgba_color,shader_program_gl_handle,"rgba_color");
    rebind_cached_uniform(*uniform_bindings.occluded_alpha,shader_program_gl_handle,"occluded_alpha");
    rebind_cached_uniform(*uniform_bindings.depth_epsilon,shader_program_gl_handle,"depth_epsilon");
    rebind_cached_uniform(*uniform_bindings.thickness_px,shader_program_gl_handle,"thickness_px");
    rebind_cached_uniform(*uniform_bindings.viewport_origin,shader_program_gl_handle,"viewport_origin");
    if initialize_sampler_units {
    next_unit:GL_Texture_Unit;
    if gl_uniform_binding_is_valid(renderer.uniform_bindings.selected_depth_texture.binding) { set_cached_uniform(shader_program_gl_handle,*renderer.uniform_bindings.selected_depth_texture,next_unit); next_unit += 1; }
    if gl_uniform_binding_is_valid(renderer.uniform_bindings.scene_depth_texture.binding) { set_cached_uniform(shader_program_gl_handle,*renderer.uniform_bindings.scene_depth_texture,next_unit); next_unit += 1; }
    }
}

// Draws flush automatically. Call explicitly before a manual draw or native readback.
flush_uniforms :: (renderer:*Object_Id_Selection_Outline_Renderer)->bool {
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.selected_depth_texture) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.scene_depth_texture) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.rgba_color) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.occluded_alpha) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.depth_epsilon) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.thickness_px) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.viewport_origin) return false;
    return true;
}

// Stage one owned value. Draws or flush_uniforms upload pending values.
set_uniform :: (renderer:*Object_Id_Selection_Outline_Renderer, uniform:*Cached_Uniform($T), value:T)->bool {
    return set_cached_uniform(renderer.shader_program_gl_handle,uniform,value);
}

bind_texture_to_unit_selected_by_sampler_uniform :: (renderer:*Object_Id_Selection_Outline_Renderer, sampler_uniform:*Cached_Uniform(GL_Texture_Unit), texture_handle:GL_Texture_Handle($Kind)) {
    // Binding a texture needs the current sampler unit before the draw flush.
    if !flush_cached_uniform(renderer.shader_program_gl_handle,sampler_uniform) return;
    if !gl_uniform_binding_is_valid(sampler_uniform.binding) return;
    gl_bind_texture_to_unit_selected_by_sampler_uniform(renderer.shader_program_gl_handle,gl_native_uniform_location(sampler_uniform.binding),texture_handle);
}

render :: (renderer : *Object_Id_Selection_Outline_Renderer, vertex_count : GLsizei = 6) {
    assert(vertex_count >= 0);
    gl_bind_shader_program(renderer.shader_program_gl_handle);
    gl_bind_vertex_array(renderer.vertex_attribute_array_gl_handle);
    if !flush_uniforms(renderer) {gl_unbind_vertex_array();gl_unbind_shader_program();return;}
    gl_draw_vertices_from_bound_vertex_array(.TRIANGLES, 0, vertex_count);
    gl_unbind_vertex_array();
    gl_unbind_shader_program();
}

Object_Id_Selection_Outline_Vertex_Source :: #string END_Object_Id_Selection_Outline_Vertex_Source
#version 330 core
// Generated from Jai procedure fullscreen_quad_vertex_shader.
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

void main() {
    int index = gl_VertexID;
    float x = -(1.0);
    float y = -(1.0);
    if ((((index == 1) || (index == 2)) || (index == 3))) {
        x = 1.0;
    }
    if ((((index == 1) || (index == 3)) || (index == 5))) {
        y = 1.0;
    }
    gl_Position = vec4(x, y, 0.0, 1.0);
}

END_Object_Id_Selection_Outline_Vertex_Source

Object_Id_Selection_Outline_Fragment_Source :: #string END_Object_Id_Selection_Outline_Fragment_Source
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

END_Object_Id_Selection_Outline_Fragment_Source
