GL_Sampler_Handle :: #type,distinct u32;

gl_create_sampler :: () -> GL_Sampler_Handle {
    sampler_handle: GL_Sampler_Handle;
    glGenSamplers(1, cast(*GLuint) *sampler_handle);
    capture_sampler_object(sampler_handle);
    return sampler_handle;
}

gl_delete_samplers :: (sampler_handles: [] GL_Sampler_Handle) {
    glDeleteSamplers(cast(GLsizei) sampler_handles.count, cast(*GLuint) sampler_handles.data);
    for sampler: sampler_handles forget_sampler_object(sampler);
    for sampler: sampler_handles for *binding: gl_state.sampler_bindings if binding.sampler == sampler binding.* = .{};
}

gl_get_minification_filter_for_sampler :: (sampler_handle: GL_Sampler_Handle) -> GL_Texture_Minification_Filter {
    value: GLint;
    glGetSamplerParameteriv(cast(GLuint) sampler_handle, GL_TEXTURE_MIN_FILTER, *value);
    return cast(GL_Texture_Minification_Filter) value;
}

gl_set_minification_filter_for_sampler :: (sampler_handle: GL_Sampler_Handle, filter: GL_Texture_Minification_Filter) {
    glSamplerParameteri(cast(GLuint) sampler_handle, GL_TEXTURE_MIN_FILTER, cast(GLint) filter);
    capture_sampler_object(sampler_handle, true);
}

gl_get_magnification_filter_for_sampler :: (sampler_handle: GL_Sampler_Handle) -> GL_Texture_Magnification_Filter {
    value: GLint;
    glGetSamplerParameteriv(cast(GLuint) sampler_handle, GL_TEXTURE_MAG_FILTER, *value);
    return cast(GL_Texture_Magnification_Filter) value;
}

gl_set_magnification_filter_for_sampler :: (sampler_handle: GL_Sampler_Handle, filter: GL_Texture_Magnification_Filter) {
    glSamplerParameteri(cast(GLuint) sampler_handle, GL_TEXTURE_MAG_FILTER, cast(GLint) filter);
    capture_sampler_object(sampler_handle, true);
}

gl_get_integer_parameter_for_sampler :: (sampler_handle: GL_Sampler_Handle, parameter_name: GLenum, values: *GLint) {
    glGetSamplerParameteriv(cast(GLuint) sampler_handle, parameter_name, values);
}

gl_set_integer_parameter_for_sampler :: (sampler_handle: GL_Sampler_Handle, parameter_name: GLenum, value: GLint) {
    glSamplerParameteri(cast(GLuint) sampler_handle, parameter_name, value);
    capture_sampler_object(sampler_handle, true);
}

gl_get_float_parameters_for_sampler :: (sampler_handle: GL_Sampler_Handle, parameter_name: GLenum, values: *GLfloat) {
    glGetSamplerParameterfv(cast(GLuint) sampler_handle, parameter_name, values);
}

gl_set_float_parameters_for_sampler :: (sampler_handle: GL_Sampler_Handle, parameter_name: GLenum, values: *GLfloat) {
    glSamplerParameterfv(cast(GLuint) sampler_handle, parameter_name, values);
    capture_sampler_object(sampler_handle, true);
}

gl_supports_anisotropic_texture_filtering :: () -> bool {
    return gl.GL_VERSION_4_6 || gl.GL_EXT_texture_filter_anisotropic;
}
