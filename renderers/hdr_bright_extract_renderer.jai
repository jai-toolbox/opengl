// auto-generated renderer for shader: Hdr_Bright_Extract
// do not edit manually.

#scope_file
vertex_source :: #import "tbx/virtual_gpu_rendering/shaders/hdr_post_process";
fragment_source :: #import "tbx/virtual_gpu_rendering/shaders/hdr_post_process";
#scope_export
Hdr_Bright_Extract_original_vertex_shader :: vertex_source.hdr_fullscreen_vertex_shader;
Hdr_Bright_Extract_original_fragment_shader :: fragment_source.hdr_bright_fragment_shader;

#scope_file
Uniform_Bindings :: struct {
    hdr_scene_texture: Cached_Uniform(GL_Texture_Unit);
    bloom_threshold: Cached_Uniform(float32);
}
#scope_export

Hdr_Bright_Extract_Renderer :: struct {
    shader_program_gl_handle : GL_Shader_Program_Handle;
    vertex_attribute_array_gl_handle : GL_Vertex_Array_Handle;
    uniform_bindings: Uniform_Bindings;
}

init :: (using renderer : *Hdr_Bright_Extract_Renderer) -> bool {
    success : bool;
    shader_program_gl_handle, success = create_shader_program(Hdr_Bright_Extract_Vertex_Source, Hdr_Bright_Extract_Fragment_Source);
    if !success return false;
    // OpenGL core profile requires a bound VAO even when the vertex shader uses
    // gl_VertexID and supplies every vertex itself. This VAO has no buffers.
    vertex_attribute_array_gl_handle = gl_create_vertex_array();
    cache_uniform_bindings(renderer);

    return true;
}

deinit :: (renderer : *Hdr_Bright_Extract_Renderer) {
    gl_delete_vertex_array(renderer.vertex_attribute_array_gl_handle);
    gl_delete_shader_program(renderer.shader_program_gl_handle);
    renderer.* = .{};
}
// Refresh destinations after linking; existing owned CPU values survive a rebind.
cache_uniform_bindings :: (using renderer:*Hdr_Bright_Extract_Renderer) {
    initialize_sampler_units:=uniform_bindings.hdr_scene_texture.binding.reference.program==0;
    rebind_cached_uniform(*uniform_bindings.hdr_scene_texture,shader_program_gl_handle,"hdr_scene_texture");
    rebind_cached_uniform(*uniform_bindings.bloom_threshold,shader_program_gl_handle,"bloom_threshold");
    if initialize_sampler_units {
    next_unit:GL_Texture_Unit;
    if gl_uniform_binding_is_valid(renderer.uniform_bindings.hdr_scene_texture.binding) { set_cached_uniform(shader_program_gl_handle,*renderer.uniform_bindings.hdr_scene_texture,next_unit); next_unit += 1; }
    }
}

// Draws flush automatically. Call explicitly before a manual draw or native readback.
flush_uniforms :: (renderer:*Hdr_Bright_Extract_Renderer)->bool {
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.hdr_scene_texture) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.bloom_threshold) return false;
    return true;
}

// Stage one owned value. Draws or flush_uniforms upload pending values.
set_uniform :: (renderer:*Hdr_Bright_Extract_Renderer, uniform:*Cached_Uniform($T), value:T)->bool {
    return set_cached_uniform(renderer.shader_program_gl_handle,uniform,value);
}

bind_texture_to_unit_selected_by_sampler_uniform :: (renderer:*Hdr_Bright_Extract_Renderer, sampler_uniform:*Cached_Uniform(GL_Texture_Unit), texture_handle:GL_Texture_Handle($Kind)) {
    // Binding a texture needs the current sampler unit before the draw flush.
    if !flush_cached_uniform(renderer.shader_program_gl_handle,sampler_uniform) return;
    if !gl_uniform_binding_is_valid(sampler_uniform.binding) return;
    gl_bind_texture_to_unit_selected_by_sampler_uniform(renderer.shader_program_gl_handle,gl_native_uniform_location(sampler_uniform.binding),texture_handle);
}

render :: (renderer : *Hdr_Bright_Extract_Renderer, vertex_count : GLsizei = 6) {
    assert(vertex_count >= 0);
    gl_bind_shader_program(renderer.shader_program_gl_handle);
    gl_bind_vertex_array(renderer.vertex_attribute_array_gl_handle);
    if !flush_uniforms(renderer) {gl_unbind_vertex_array();gl_unbind_shader_program();return;}
    gl_draw_vertices_from_bound_vertex_array(.TRIANGLES, 0, vertex_count);
    gl_unbind_vertex_array();
    gl_unbind_shader_program();
}

Hdr_Bright_Extract_Vertex_Source :: #string END_Hdr_Bright_Extract_Vertex_Source
#version 330 core
// Generated from Jai procedure hdr_fullscreen_vertex_shader.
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
struct GLSL_Vertex_Shader_Input_Built_In_Variables {
    int vertex_index;
    int instance_index;
};
struct GLSL_Vertex_Shader_Output_Built_In_Variables {
    vec4 position;
};
out vec2 passthrough_uv;

void jai_fullscreen_quad_vertex_shader(GLSL_Vertex_Shader_Input_Built_In_Variables jai_var_input, out GLSL_Vertex_Shader_Output_Built_In_Variables jai_var_output) {
    int index = jai_var_input.vertex_index;
    float x = -(1.0);
    float y = -(1.0);
    if ((((index == 1) || (index == 2)) || (index == 3))) {
        x = 1.0;
    }
    if ((((index == 1) || (index == 3)) || (index == 5))) {
        y = 1.0;
    }
    jai_var_output.position = vec4(x, y, 0.0, 1.0);
}

void main() {
    GLSL_Vertex_Shader_Input_Built_In_Variables jai_var_input;
    jai_var_input.vertex_index = gl_VertexID;
    jai_var_input.instance_index = gl_InstanceID;
    GLSL_Vertex_Shader_Output_Built_In_Variables clip;
    jai_fullscreen_quad_vertex_shader(jai_var_input, clip);
    gl_Position = clip.position;
    passthrough_uv = ((clip.position.xy * 0.5) + vec2(0.5, 0.5));
}

END_Hdr_Bright_Extract_Vertex_Source

Hdr_Bright_Extract_Fragment_Source :: #string END_Hdr_Bright_Extract_Fragment_Source
#version 330 core
// Generated from Jai procedure hdr_bright_fragment_shader.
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
in vec2 passthrough_uv;
layout(location=0) out vec4 gpu_rendering_pipeline_stage_attachment_color;
uniform TextureUnitSampler2D hdr_scene_texture;
uniform float bloom_threshold;

void main() {
    vec3 color = texture(hdr_scene_texture, passthrough_uv).xyz;
    float luminance = dot(color, vec3(0.2126, 0.7152, 0.0722));
    if ((luminance <= bloom_threshold)) {
        color = vec3(0.0);
    }
    gpu_rendering_pipeline_stage_attachment_color = vec4(color.x, color.y, color.z, 1.0);
}

END_Hdr_Bright_Extract_Fragment_Source
