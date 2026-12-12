// auto-generated renderer for shader: Environment_Brdf
// do not edit manually.

#scope_file
vertex_source :: #import "tbx/virtual_gpu_rendering/shaders/fullscreen";
fragment_source :: #import "tbx/virtual_gpu_rendering/shaders/environment";
#scope_export
Environment_Brdf_original_vertex_shader :: vertex_source.fullscreen_quad_vertex_shader;
Environment_Brdf_original_fragment_shader :: fragment_source.environment_brdf_fragment_shader;

#scope_file
Uniform_Bindings :: struct {
}
#scope_export

Environment_Brdf_Renderer :: struct {
    shader_program_gl_handle : GL_Shader_Program_Handle;
    vertex_attribute_array_gl_handle : GL_Vertex_Array_Handle;
    uniform_bindings: Uniform_Bindings;
}

init :: (using renderer : *Environment_Brdf_Renderer) -> bool {
    success : bool;
    shader_program_gl_handle, success = create_shader_program(Environment_Brdf_Vertex_Source, Environment_Brdf_Fragment_Source);
    if !success return false;
    // OpenGL core profile requires a bound VAO even when the vertex shader uses
    // gl_VertexID and supplies every vertex itself. This VAO has no buffers.
    vertex_attribute_array_gl_handle = gl_create_vertex_array();
    cache_uniform_bindings(renderer);

    return true;
}

deinit :: (renderer : *Environment_Brdf_Renderer) {
    gl_delete_vertex_array(renderer.vertex_attribute_array_gl_handle);
    gl_delete_shader_program(renderer.shader_program_gl_handle);
    renderer.* = .{};
}
// Refresh destinations after linking; existing owned CPU values survive a rebind.
cache_uniform_bindings :: (using renderer:*Environment_Brdf_Renderer) {
}

// Draws flush automatically. Call explicitly before a manual draw or native readback.
flush_uniforms :: (renderer:*Environment_Brdf_Renderer)->bool {
    return true;
}

// Stage one owned value. Draws or flush_uniforms upload pending values.
set_uniform :: (renderer:*Environment_Brdf_Renderer, uniform:*Cached_Uniform($T), value:T)->bool {
    return set_cached_uniform(renderer.shader_program_gl_handle,uniform,value);
}

bind_texture_to_unit_selected_by_sampler_uniform :: (renderer:*Environment_Brdf_Renderer, sampler_uniform:*Cached_Uniform(GL_Texture_Unit), texture_handle:GL_Texture_Handle($Kind)) {
    // Binding a texture needs the current sampler unit before the draw flush.
    if !flush_cached_uniform(renderer.shader_program_gl_handle,sampler_uniform) return;
    if !gl_uniform_binding_is_valid(sampler_uniform.binding) return;
    gl_bind_texture_to_unit_selected_by_sampler_uniform(renderer.shader_program_gl_handle,gl_native_uniform_location(sampler_uniform.binding),texture_handle);
}

render :: (renderer : *Environment_Brdf_Renderer, vertex_count : GLsizei = 6) {
    assert(vertex_count >= 0);
    gl_bind_shader_program(renderer.shader_program_gl_handle);
    gl_bind_vertex_array(renderer.vertex_attribute_array_gl_handle);
    if !flush_uniforms(renderer) {gl_unbind_vertex_array();gl_unbind_shader_program();return;}
    gl_draw_vertices_from_bound_vertex_array(.TRIANGLES, 0, vertex_count);
    gl_unbind_vertex_array();
    gl_unbind_shader_program();
}

Environment_Brdf_Vertex_Source :: #string END_Environment_Brdf_Vertex_Source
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

END_Environment_Brdf_Vertex_Source

Environment_Brdf_Fragment_Source :: #string END_Environment_Brdf_Fragment_Source
#version 330 core
// Generated from Jai procedure environment_brdf_fragment_shader.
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
layout(location=0) out vec2 gpu_rendering_pipeline_stage_attachment_integrated_brdf;

float jai_radical_inverse_vdc(uint bits) {
    bits = ((bits << 16u) | (bits >> 16u));
    bits = (((bits & 0x55555555u) << 1u) | ((bits & 0xaaaaaaaau) >> 1u));
    bits = (((bits & 0x33333333u) << 2u) | ((bits & 0xccccccccu) >> 2u));
    bits = (((bits & 0x0f0f0f0fu) << 4u) | ((bits & 0xf0f0f0f0u) >> 4u));
    bits = (((bits & 0x00ff00ffu) << 8u) | ((bits & 0xff00ff00u) >> 8u));
    return (float(bits) * float(2.3283064365386963e-10));
}

void main() {
    float pi = 3.1415927;
    float no_v = (gl_FragCoord.x / 128.0);
    float roughness = (gl_FragCoord.y / 128.0);
    vec3 view = vec3(sqrt((1.0 - (no_v * no_v))), 0.0, no_v);
    float alpha = (roughness * roughness);
    float a2 = (alpha * alpha);
    vec2 sum = vec2(0.0);
    for (int i = 0, jai_glsl_range_end_0 = 255; i <= jai_glsl_range_end_0; ++i) {
        float phi = (((2.0 * pi) * float(i)) / 256.0);
        float xi = jai_radical_inverse_vdc(uint(i));
        float cosine = sqrt(((1.0 - xi) / (1.0 + ((a2 - 1.0) * xi))));
        float sine = sqrt(max(float(0.0), float((1.0 - (cosine * cosine)))));
        vec3 halfway = vec3((sine * cos(phi)), (sine * sin(phi)), cosine);
        float vo_h = max(float(dot(view, halfway)), float(0));
        vec3 light = ((halfway * (2.0 * vo_h)) - view);
        float no_l = max(float(light.z), float(0));
        float no_h = max(float(halfway.z), float(0.000001));
        if ((no_l <= 0.0)) {
            continue;
        }
        float lambda_v = (no_l * sqrt((((no_v * no_v) * (1.0 - a2)) + a2)));
        float lambda_l = (no_v * sqrt((((no_l * no_l) * (1.0 - a2)) + a2)));
        float visibility = (0.5 / max(float((lambda_v + lambda_l)), float(0.000001)));
        float weight = ((((4.0 * visibility) * no_l) * vo_h) / no_h);
        float fc = pow((1.0 - vo_h), 5.0);
        sum += (vec2((1.0 - fc), fc) * weight);
    }
    gpu_rendering_pipeline_stage_attachment_integrated_brdf = (sum / 256.0);
}

END_Environment_Brdf_Fragment_Source
