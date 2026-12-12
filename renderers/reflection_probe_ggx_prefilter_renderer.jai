// auto-generated renderer for shader: Reflection_Probe_Ggx_Prefilter
// do not edit manually.

#scope_file
vertex_source :: #import "tbx/virtual_gpu_rendering/shaders/fullscreen";
fragment_source :: #import "tbx/virtual_gpu_rendering/shaders/environment";
#scope_export
Reflection_Probe_Ggx_Prefilter_original_vertex_shader :: vertex_source.fullscreen_quad_vertex_shader;
Reflection_Probe_Ggx_Prefilter_original_fragment_shader :: fragment_source.ggx_prefilter_fragment_shader;

#scope_file
Uniform_Bindings :: struct {
    source_cubemap: Cached_Uniform(GL_Texture_Unit);
    cube_face: Cached_Uniform(s32);
    roughness: Cached_Uniform(float32);
    mip_size: Cached_Uniform(float32);
    source_resolution: Cached_Uniform(float32);
    sample_count: Cached_Uniform(s32);
}
#scope_export

Reflection_Probe_Ggx_Prefilter_Renderer :: struct {
    shader_program_gl_handle : GL_Shader_Program_Handle;
    vertex_attribute_array_gl_handle : GL_Vertex_Array_Handle;
    uniform_bindings: Uniform_Bindings;
}

init :: (using renderer : *Reflection_Probe_Ggx_Prefilter_Renderer) -> bool {
    success : bool;
    shader_program_gl_handle, success = create_shader_program(Reflection_Probe_Ggx_Prefilter_Vertex_Source, Reflection_Probe_Ggx_Prefilter_Fragment_Source);
    if !success return false;
    // OpenGL core profile requires a bound VAO even when the vertex shader uses
    // gl_VertexID and supplies every vertex itself. This VAO has no buffers.
    vertex_attribute_array_gl_handle = gl_create_vertex_array();
    cache_uniform_bindings(renderer);

    return true;
}

deinit :: (renderer : *Reflection_Probe_Ggx_Prefilter_Renderer) {
    gl_delete_vertex_array(renderer.vertex_attribute_array_gl_handle);
    gl_delete_shader_program(renderer.shader_program_gl_handle);
    renderer.* = .{};
}
// Refresh destinations after linking; existing owned CPU values survive a rebind.
cache_uniform_bindings :: (using renderer:*Reflection_Probe_Ggx_Prefilter_Renderer) {
    initialize_sampler_units:=uniform_bindings.source_cubemap.binding.reference.program==0;
    rebind_cached_uniform(*uniform_bindings.source_cubemap,shader_program_gl_handle,"source_cubemap");
    rebind_cached_uniform(*uniform_bindings.cube_face,shader_program_gl_handle,"cube_face");
    rebind_cached_uniform(*uniform_bindings.roughness,shader_program_gl_handle,"roughness");
    rebind_cached_uniform(*uniform_bindings.mip_size,shader_program_gl_handle,"mip_size");
    rebind_cached_uniform(*uniform_bindings.source_resolution,shader_program_gl_handle,"source_resolution");
    rebind_cached_uniform(*uniform_bindings.sample_count,shader_program_gl_handle,"sample_count");
    if initialize_sampler_units {
    next_unit:GL_Texture_Unit;
    if gl_uniform_binding_is_valid(renderer.uniform_bindings.source_cubemap.binding) { set_cached_uniform(shader_program_gl_handle,*renderer.uniform_bindings.source_cubemap,next_unit); next_unit += 1; }
    }
}

// Draws flush automatically. Call explicitly before a manual draw or native readback.
flush_uniforms :: (renderer:*Reflection_Probe_Ggx_Prefilter_Renderer)->bool {
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.source_cubemap) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.cube_face) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.roughness) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.mip_size) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.source_resolution) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.sample_count) return false;
    return true;
}

// Stage one owned value. Draws or flush_uniforms upload pending values.
set_uniform :: (renderer:*Reflection_Probe_Ggx_Prefilter_Renderer, uniform:*Cached_Uniform($T), value:T)->bool {
    return set_cached_uniform(renderer.shader_program_gl_handle,uniform,value);
}

bind_texture_to_unit_selected_by_sampler_uniform :: (renderer:*Reflection_Probe_Ggx_Prefilter_Renderer, sampler_uniform:*Cached_Uniform(GL_Texture_Unit), texture_handle:GL_Texture_Handle($Kind)) {
    // Binding a texture needs the current sampler unit before the draw flush.
    if !flush_cached_uniform(renderer.shader_program_gl_handle,sampler_uniform) return;
    if !gl_uniform_binding_is_valid(sampler_uniform.binding) return;
    gl_bind_texture_to_unit_selected_by_sampler_uniform(renderer.shader_program_gl_handle,gl_native_uniform_location(sampler_uniform.binding),texture_handle);
}

render :: (renderer : *Reflection_Probe_Ggx_Prefilter_Renderer, vertex_count : GLsizei = 6) {
    assert(vertex_count >= 0);
    gl_bind_shader_program(renderer.shader_program_gl_handle);
    gl_bind_vertex_array(renderer.vertex_attribute_array_gl_handle);
    if !flush_uniforms(renderer) {gl_unbind_vertex_array();gl_unbind_shader_program();return;}
    gl_draw_vertices_from_bound_vertex_array(.TRIANGLES, 0, vertex_count);
    gl_unbind_vertex_array();
    gl_unbind_shader_program();
}

Reflection_Probe_Ggx_Prefilter_Vertex_Source :: #string END_Reflection_Probe_Ggx_Prefilter_Vertex_Source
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

END_Reflection_Probe_Ggx_Prefilter_Vertex_Source

Reflection_Probe_Ggx_Prefilter_Fragment_Source :: #string END_Reflection_Probe_Ggx_Prefilter_Fragment_Source
#version 330 core
// Generated from Jai procedure ggx_prefilter_fragment_shader.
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
uniform TextureUnitSamplerCube source_cubemap;
uniform int cube_face;
uniform float roughness;
uniform float mip_size;
uniform float source_resolution;
uniform int sample_count = 64;

vec3 jai_cubemap_direction(vec2 uv, int face) {
    if ((face == 0)) {
        return vec3(1.0, -(uv.y), -(uv.x));
    }
    if ((face == 1)) {
        return vec3(-(1.0), -(uv.y), uv.x);
    }
    if ((face == 2)) {
        return vec3(uv.x, 1.0, uv.y);
    }
    if ((face == 3)) {
        return vec3(uv.x, -(1.0), -(uv.y));
    }
    if ((face == 4)) {
        return vec3(uv.x, -(uv.y), 1.0);
    }
    return vec3(-(uv.x), -(uv.y), -(1.0));
}

float jai_radical_inverse_vdc(uint bits) {
    bits = ((bits << 16u) | (bits >> 16u));
    bits = (((bits & 0x55555555u) << 1u) | ((bits & 0xaaaaaaaau) >> 1u));
    bits = (((bits & 0x33333333u) << 2u) | ((bits & 0xccccccccu) >> 2u));
    bits = (((bits & 0x0f0f0f0fu) << 4u) | ((bits & 0xf0f0f0f0u) >> 4u));
    bits = (((bits & 0x00ff00ffu) << 8u) | ((bits & 0xff00ff00u) >> 8u));
    return (float(bits) * float(2.3283064365386963e-10));
}

vec3 jai_importance_sample_ggx(vec2 sample_point, vec3 normal, float roughness) {
    float pi = 3.1415927;
    float alpha = (roughness * roughness);
    float alpha_squared = (alpha * alpha);
    float phi = ((2.0 * pi) * sample_point.x);
    float cosine = sqrt(((1.0 - sample_point.y) / (1.0 + ((alpha_squared - 1.0) * sample_point.y))));
    float sine = sqrt(max(float(0.0), float((1.0 - (cosine * cosine)))));
    vec3 halfway = vec3((sine * cos(phi)), (sine * sin(phi)), cosine);
    if ((cosine == 1.0)) {
        halfway.x = 0.0;
        halfway.y = 0.0;
    }
    vec3 helper = vec3(1.0, 0.0, 0.0);
    if ((abs(normal.z) < 0.999)) {
        helper = vec3(0.0, 0.0, 1.0);
    }
    vec3 tangent = normalize(cross(helper, normal));
    vec3 bitangent = cross(normal, tangent);
    return normalize((((tangent * halfway.x) + (bitangent * halfway.y)) + (normal * halfway.z)));
}

float jai_environment_distribution_ggx(float normal_dot_halfway, float alpha_squared) {
    float pi = 3.1415927;
    float denominator = (((normal_dot_halfway * normal_dot_halfway) * (alpha_squared - 1.0)) + 1.0);
    return (alpha_squared / max(float(((pi * denominator) * denominator)), float(0.0000001)));
}

void main() {
    float pi = 3.1415927;
    vec2 uv = (gl_FragCoord.xy / mip_size);
    vec3 normal = normalize(jai_cubemap_direction(((uv * 2.0) - vec2(1.0, 1.0)), cube_face));
    if ((roughness <= 0.0001)) {
        vec3 color = max(textureLod(source_cubemap, normal, 0.0).xyz, vec3(0.0));
        gpu_rendering_pipeline_stage_attachment_color = vec4(color.x, color.y, color.z, 1.0);
        return;
    }
    vec3 filtered = vec3(0.0);
    float total_weight = 0.0;
    float texel_angle = ((4.0 * pi) / ((6.0 * source_resolution) * source_resolution));
    float alpha = (roughness * roughness);
    for (int sample_index = 0, jai_glsl_range_end_0 = (sample_count - 1); sample_index <= jai_glsl_range_end_0; ++sample_index) {
        vec2 point = vec2((float(sample_index) / float(sample_count)), jai_radical_inverse_vdc(uint(sample_index)));
        vec3 halfway = jai_importance_sample_ggx(point, normal, roughness);
        vec3 light = normalize(((halfway * (2.0 * dot(normal, halfway))) - normal));
        float no_l = max(float(dot(normal, light)), float(0));
        if ((no_l <= 0.0)) {
            continue;
        }
        float no_h = max(float(dot(normal, halfway)), float(0));
        float ho_v = max(float(dot(halfway, normal)), float(0.0001));
        float density = jai_environment_distribution_ggx(no_h, (alpha * alpha));
        float probability = max(float(((density * no_h) / (4.0 * ho_v))), float(0.000001));
        float sample_angle = (1.0 / (float(sample_count) * probability));
        float mip = max(float(0.0), float((0.5 * log2((sample_angle / texel_angle)))));
        filtered += (textureLod(source_cubemap, light, mip).xyz * no_l);
        total_weight += no_l;
    }
    if ((total_weight > 0.0)) {
        filtered /= total_weight;
    } else {
        filtered = textureLod(source_cubemap, normal, 0.0).xyz;
    }
    filtered = max(filtered, vec3(0.0));
    gpu_rendering_pipeline_stage_attachment_color = vec4(filtered.x, filtered.y, filtered.z, 1.0);
}

END_Reflection_Probe_Ggx_Prefilter_Fragment_Source
