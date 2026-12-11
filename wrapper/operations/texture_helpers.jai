// The handle carries the kind at compile time; the registry checks its lifetime.
// Each operation borrows the active
// unit, restores its target binding, and leaves sampler bindings untouched.
// Image transfers use the current pixel-unpack buffer and pixel-store state.
// False means the handle/kind cannot support the operation. Native allocation
// and transfer errors remain available through OpenGL's error reporting.

gl_set_texture_minification_filter :: (texture: GL_Texture_Handle($Kind), filter: GL_Texture_Minification_Filter) -> bool {
    recording:=gl_start_state_recording();
    defer gl_restore_state_changes(recording);
    if !gl_begin_texture_configuration(texture) return false;
    if !gl_texture_has_sampling_parameters(Kind) return false;
    if Kind == .TEXTURE_RECTANGLE && filter != .NEAREST && filter != .LINEAR return false;
    gl_set_minification_filter_for_texture_bound_to_binding_target_of_active_texture_unit(Kind, filter);
    return true;
}

gl_set_texture_magnification_filter :: (texture: GL_Texture_Handle($Kind), filter: GL_Texture_Magnification_Filter) -> bool {
    recording:=gl_start_state_recording();
    defer gl_restore_state_changes(recording);
    if !gl_begin_texture_configuration(texture) return false;
    if !gl_texture_has_sampling_parameters(Kind) return false;
    gl_set_magnification_filter_for_texture_bound_to_binding_target_of_active_texture_unit(Kind, filter);
    return true;
}

gl_set_texture_wrap_mode :: (texture: GL_Texture_Handle($Kind), axis: GL_Texture_Coordinate_Axis, mode: GL_Texture_Wrap_Mode) -> bool {
    recording:=gl_start_state_recording();
    defer gl_restore_state_changes(recording);
    if !gl_begin_texture_configuration(texture) return false;
    if !gl_texture_has_sampling_parameters(Kind) return false;
    if Kind == .TEXTURE_RECTANGLE && (mode == .REPEAT || mode == .MIRRORED_REPEAT) return false;
    gl_set_wrap_mode_for_texture_bound_to_binding_target_of_active_texture_unit(Kind, axis, mode);
    return true;
}

gl_set_texture_border_color :: (texture: GL_Texture_Handle($Kind), color: [4] GLfloat) -> bool {
    recording:=gl_start_state_recording();
    defer gl_restore_state_changes(recording);
    if !gl_begin_texture_configuration(texture) return false;
    if !gl_texture_has_sampling_parameters(Kind) return false;
    gl_set_float_vector_parameter_for_texture_bound_to_binding_target_of_active_texture_unit(Kind, GL_TEXTURE_BORDER_COLOR, color.data);
    return true;
}

// This defines a 2D or rectangle image. Cubemap images use the separate face API.
gl_define_texture_2d_image :: (texture: GL_Texture_Handle($Kind), level: GLint, internal_format: GL_Texture_Internal_Format,
    width: GLsizei, height: GLsizei, pixel_format: GL_Pixel_Format, pixel_data_type: GL_Pixel_Data_Type, pixels: *void = null) -> bool {
    #assert Kind == .TEXTURE_2D || Kind == .TEXTURE_RECTANGLE;
    recording:=gl_start_state_recording();
    defer gl_restore_state_changes(recording);
    if !gl_begin_texture_configuration(texture) return false;
    if Kind != .TEXTURE_2D && Kind != .TEXTURE_RECTANGLE return false;
    gl_define_texture_2d_image_for_active_texture_unit(cast(GLenum) Kind, level, internal_format, width, height, 0, pixel_format, pixel_data_type, pixels);
    return true;
}

gl_update_texture_2d_subimage :: (texture: GL_Texture_Handle($Kind), level: GLint, x: GLint, y: GLint,
    width: GLsizei, height: GLsizei, pixel_format: GL_Pixel_Format, pixel_data_type: GL_Pixel_Data_Type, pixels: *void) -> bool {
    #assert Kind == .TEXTURE_2D || Kind == .TEXTURE_RECTANGLE;
    recording:=gl_start_state_recording();
    defer gl_restore_state_changes(recording);
    if !gl_begin_texture_configuration(texture) return false;
    if Kind != .TEXTURE_2D && Kind != .TEXTURE_RECTANGLE return false;
    gl_update_2d_subimage_of_texture_bound_to_binding_target_of_active_texture_unit(cast(GLenum) Kind, level, x, y, width, height, pixel_format, pixel_data_type, pixels);
    return true;
}

gl_define_cubemap_face_image :: (texture: GL_Texture_Handle(.TEXTURE_CUBE_MAP), face: GL_Cubemap_Face, level: GLint, internal_format: GL_Texture_Internal_Format,
    side: GLsizei, pixel_format: GL_Pixel_Format, pixel_data_type: GL_Pixel_Data_Type, pixels: *void = null) -> bool {
    recording:=gl_start_state_recording();
    defer gl_restore_state_changes(recording);
    if !gl_begin_texture_configuration(texture) return false;

    gl_define_texture_2d_image_for_active_texture_unit(cast(GLenum) face, level, internal_format, side, side, 0, pixel_format, pixel_data_type, pixels);
    return true;
}

#scope_file

gl_begin_texture_configuration :: (texture:GL_Texture_Handle($Kind)) -> bool {
    if gl_texture_object_generation(texture)==0 return false;
    unit:=gl_state.active_texture_unit;
    previous:=gl_get_tracked_texture_bound_to_binding_target_of_active_texture_unit(Kind);
    if !gl_texture_binding_can_be_restored(Kind,previous,unit) return false;
    return gl_bind_texture_to_binding_target_of_active_texture_unit(Kind,texture);
}

gl_texture_has_sampling_parameters :: (target: GL_Texture_Binding_Target) -> bool {
    return target != .TEXTURE_BUFFER && target != .TEXTURE_2D_MULTISAMPLE && target != .TEXTURE_2D_MULTISAMPLE_ARRAY;
}
