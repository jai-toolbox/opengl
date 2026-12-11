// auto-generated renderer for shader: Camera_Infinite_Grid
// do not edit manually.

#scope_file
vertex_source :: #import "tbx/virtual_gpu_rendering/shaders/infinite_grid";
fragment_source :: #import "tbx/virtual_gpu_rendering/shaders/infinite_grid";
#scope_export
Camera_Infinite_Grid_original_vertex_shader :: vertex_source.grid_vertex_shader;
Camera_Infinite_Grid_original_fragment_shader :: fragment_source.grid_fragment_shader;

#scope_file
Uniform_Bindings :: struct {
    camera_to_clip: Cached_Uniform(Matrix4);
    world_to_camera: Cached_Uniform(Matrix4);
    camera_position: Cached_Uniform(Vector3);
    grid_size: Cached_Uniform(float32);
    grid_plane: Cached_Uniform(s32);
    grid_clip_depth_offset: Cached_Uniform(float32);
    grid_at_far_depth: Cached_Uniform(bool);
    min_pixels_between_cells: Cached_Uniform(float32);
    grid_cell_size: Cached_Uniform(float32);
    grid_color_thick: Cached_Uniform(Vector4);
    grid_color_thin: Cached_Uniform(Vector4);
    grid_pass_alpha: Cached_Uniform(float32);
}
#scope_export

Camera_Infinite_Grid_Renderer :: struct {
    shader_program_gl_handle : GL_Shader_Program_Handle;
    vertex_attribute_array_gl_handle : GL_Vertex_Array_Handle;
    uniform_bindings: Uniform_Bindings;
}

init :: (using renderer : *Camera_Infinite_Grid_Renderer) -> bool {
    success : bool;
    shader_program_gl_handle, success = create_shader_program(Camera_Infinite_Grid_Vertex_Source, Camera_Infinite_Grid_Fragment_Source);
    if !success return false;
    // OpenGL core profile requires a bound VAO even when the vertex shader uses
    // gl_VertexID and supplies every vertex itself. This VAO has no buffers.
    vertex_attribute_array_gl_handle = gl_create_vertex_array();
    cache_uniform_bindings(renderer);

    return true;
}

deinit :: (renderer : *Camera_Infinite_Grid_Renderer) {
    gl_delete_vertex_array(renderer.vertex_attribute_array_gl_handle);
    gl_delete_shader_program(renderer.shader_program_gl_handle);
    renderer.* = .{};
}
// Refresh destinations after linking; existing owned CPU values survive a rebind.
cache_uniform_bindings :: (using renderer:*Camera_Infinite_Grid_Renderer) {
    rebind_cached_uniform(*uniform_bindings.camera_to_clip,shader_program_gl_handle,"camera_to_clip");
    rebind_cached_uniform(*uniform_bindings.world_to_camera,shader_program_gl_handle,"world_to_camera");
    rebind_cached_uniform(*uniform_bindings.camera_position,shader_program_gl_handle,"camera_position");
    rebind_cached_uniform(*uniform_bindings.grid_size,shader_program_gl_handle,"grid_size");
    rebind_cached_uniform(*uniform_bindings.grid_plane,shader_program_gl_handle,"grid_plane");
    rebind_cached_uniform(*uniform_bindings.grid_clip_depth_offset,shader_program_gl_handle,"grid_clip_depth_offset");
    rebind_cached_uniform(*uniform_bindings.grid_at_far_depth,shader_program_gl_handle,"grid_at_far_depth");
    rebind_cached_uniform(*uniform_bindings.min_pixels_between_cells,shader_program_gl_handle,"min_pixels_between_cells");
    rebind_cached_uniform(*uniform_bindings.grid_cell_size,shader_program_gl_handle,"grid_cell_size");
    rebind_cached_uniform(*uniform_bindings.grid_color_thick,shader_program_gl_handle,"grid_color_thick");
    rebind_cached_uniform(*uniform_bindings.grid_color_thin,shader_program_gl_handle,"grid_color_thin");
    rebind_cached_uniform(*uniform_bindings.grid_pass_alpha,shader_program_gl_handle,"grid_pass_alpha");
}

// Draws flush automatically. Call explicitly before a manual draw or native readback.
flush_uniforms :: (renderer:*Camera_Infinite_Grid_Renderer)->bool {
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.camera_to_clip) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.world_to_camera) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.camera_position) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.grid_size) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.grid_plane) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.grid_clip_depth_offset) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.grid_at_far_depth) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.min_pixels_between_cells) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.grid_cell_size) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.grid_color_thick) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.grid_color_thin) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.grid_pass_alpha) return false;
    return true;
}

// Stage one owned value. Draws or flush_uniforms upload pending values.
set_uniform :: (renderer:*Camera_Infinite_Grid_Renderer, uniform:*Cached_Uniform($T), value:T)->bool {
    return set_cached_uniform(renderer.shader_program_gl_handle,uniform,value);
}

bind_texture_to_unit_selected_by_sampler_uniform :: (renderer:*Camera_Infinite_Grid_Renderer, sampler_uniform:*Cached_Uniform(GL_Texture_Unit), texture_handle:GL_Texture_Handle($Kind)) {
    // Binding a texture needs the current sampler unit before the draw flush.
    if !flush_cached_uniform(renderer.shader_program_gl_handle,sampler_uniform) return;
    if !gl_uniform_binding_is_valid(sampler_uniform.binding) return;
    gl_bind_texture_to_unit_selected_by_sampler_uniform(renderer.shader_program_gl_handle,gl_native_uniform_location(sampler_uniform.binding),texture_handle);
}

render :: (renderer : *Camera_Infinite_Grid_Renderer, vertex_count : GLsizei = 6) {
    assert(vertex_count >= 0);
    gl_bind_shader_program(renderer.shader_program_gl_handle);
    gl_bind_vertex_array(renderer.vertex_attribute_array_gl_handle);
    if !flush_uniforms(renderer) {gl_unbind_vertex_array();gl_unbind_shader_program();return;}
    gl_draw_vertices_from_bound_vertex_array(.TRIANGLES, 0, vertex_count);
    gl_unbind_vertex_array();
    gl_unbind_shader_program();
}

Camera_Infinite_Grid_Vertex_Source :: #string END_Camera_Infinite_Grid_Vertex_Source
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

END_Camera_Infinite_Grid_Vertex_Source

Camera_Infinite_Grid_Fragment_Source :: #string END_Camera_Infinite_Grid_Fragment_Source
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

END_Camera_Infinite_Grid_Fragment_Source
