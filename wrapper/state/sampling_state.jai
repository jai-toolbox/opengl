GL_Sampling_Parameters :: struct {
    minification_filter: GL_Texture_Minification_Filter;
    magnification_filter: GL_Texture_Magnification_Filter;
    wrap_s, wrap_t, wrap_r: GL_Texture_Wrap_Mode;
    minimum_lod, maximum_lod, lod_bias: float32;
    compare_mode: GLenum;
    compare_function: GL_Depth_Comparison;
    // These are the three native query interpretations of border color.
    border_color: Vector4;
    integer_border_color: [4]s32;
    unsigned_border_color: [4]u32;
}

GL_Sampler_Object_State :: struct {
    sampler: GL_Sampler_Handle;
    generation: u64;
    parameters: GL_Sampling_Parameters;
}

gl_set_integer_vector_parameters_for_sampler :: (sampler: GL_Sampler_Handle, parameter_name: GLenum, values: *s32) {
    glSamplerParameterIiv(cast(GLuint) sampler, parameter_name, values);
    capture_sampler_object(sampler, true);
}

gl_set_unsigned_vector_parameters_for_sampler :: (sampler: GL_Sampler_Handle, parameter_name: GLenum, values: *u32) {
    glSamplerParameterIuiv(cast(GLuint) sampler, parameter_name, values);
    capture_sampler_object(sampler, true);
}

#scope_module

capture_sampler_object :: (sampler: GL_Sampler_Handle, force: bool = false) {
    push_allocator(gl_state.shared_objects.allocator);
    if sampler == 0 || !glIsSampler(cast(GLuint) sampler) return;
    entry: *GL_Sampler_Object_State;
    for *object: gl_state.shared_objects.samplers if object.sampler == sampler { entry=object; break; }
    if entry && !force return;
    if !entry {
        array_add(*gl_state.shared_objects.samplers, .{sampler=sampler,generation=next_shared_resource_generation()});
        entry = *gl_state.shared_objects.samplers[gl_state.shared_objects.samplers.count-1];
    }
    p := *entry.parameters;
    glGetSamplerParameteriv(cast(GLuint) sampler, GL_TEXTURE_MIN_FILTER, cast(*GLint) *p.minification_filter);
    glGetSamplerParameteriv(cast(GLuint) sampler, GL_TEXTURE_MAG_FILTER, cast(*GLint) *p.magnification_filter);
    glGetSamplerParameteriv(cast(GLuint) sampler, GL_TEXTURE_WRAP_S, cast(*GLint) *p.wrap_s);
    glGetSamplerParameteriv(cast(GLuint) sampler, GL_TEXTURE_WRAP_T, cast(*GLint) *p.wrap_t);
    glGetSamplerParameteriv(cast(GLuint) sampler, GL_TEXTURE_WRAP_R, cast(*GLint) *p.wrap_r);
    glGetSamplerParameteriv(cast(GLuint) sampler, GL_TEXTURE_COMPARE_MODE, cast(*GLint) *p.compare_mode);
    glGetSamplerParameteriv(cast(GLuint) sampler, GL_TEXTURE_COMPARE_FUNC, cast(*GLint) *p.compare_function);
    glGetSamplerParameterfv(cast(GLuint) sampler, GL_TEXTURE_MIN_LOD, *p.minimum_lod);
    glGetSamplerParameterfv(cast(GLuint) sampler, GL_TEXTURE_MAX_LOD, *p.maximum_lod);
    glGetSamplerParameterfv(cast(GLuint) sampler, GL_TEXTURE_LOD_BIAS, *p.lod_bias);
    glGetSamplerParameterfv(cast(GLuint) sampler, GL_TEXTURE_BORDER_COLOR, *p.border_color.x);
    glGetSamplerParameterIiv(cast(GLuint) sampler, GL_TEXTURE_BORDER_COLOR, p.integer_border_color.data);
    glGetSamplerParameterIuiv(cast(GLuint) sampler, GL_TEXTURE_BORDER_COLOR, p.unsigned_border_color.data);
}

forget_sampler_object :: (sampler: GL_Sampler_Handle) {
    for object,index: gl_state.shared_objects.samplers if object.sampler == sampler {
        array_ordered_remove_by_index(*gl_state.shared_objects.samplers,index);
        return;
    }
}

sampler_object_generation :: (sampler: GL_Sampler_Handle) -> u64 {
    for object:gl_state.shared_objects.samplers if object.sampler==sampler return object.generation;
    return 0;
}
