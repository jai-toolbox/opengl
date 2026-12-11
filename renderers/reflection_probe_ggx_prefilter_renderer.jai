// auto-generated renderer for shader: Reflection_Probe_Ggx_Prefilter
// do not edit manually.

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
    using #as psr : Per_Shader_Renderer = .{max_num_elements_in_each_buffer = 100000};


    uniform_bindings: Uniform_Bindings;



}


init :: (using renderer : *Reflection_Probe_Ggx_Prefilter_Renderer) -> bool {
    vertex_shader_source := #run read_entire_file(tprint("%../shaders/out/fullscreen_quad.vert", #filepath));
    fragment_shader_source := #run read_entire_file(tprint("%../shaders/out/reflection_probe_ggx_prefilter.frag", #filepath));

    if !init(*renderer.psr, vertex_shader_source, fragment_shader_source, max_num_elements_in_each_buffer) return false;


    cache_uniform_bindings(renderer);

    return true;
}


deinit :: (using renderer : *Reflection_Probe_Ggx_Prefilter_Renderer) {
    renderer.uniform_bindings=.{};
    deinit(*psr);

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
