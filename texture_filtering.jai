#scope_file
using,only(Texture_Filtering) #import "tbx/virtual_gpu_rendering/shaders/glsl_builtins";
#scope_export

// An explicit shader filter changes within-level reconstruction only. Keep the source's
// mip-level selection, wrapping, border, depth comparison and LOD parameters.
gl_magnification_filter :: (filtering: Texture_Filtering) -> GL_Texture_Magnification_Filter {
    if #complete filtering == {
        case .NEAREST; return .NEAREST;
        case .LINEAR;  return .LINEAR;
    }
}

gl_minification_filter_preserving_mipmaps :: (current_min_filter: GL_Texture_Minification_Filter, filtering: Texture_Filtering) -> GL_Texture_Minification_Filter {
    if #complete current_min_filter == {
        case .NEAREST; #through;
        case .LINEAR;
            if filtering == .NEAREST return .NEAREST;
            return .LINEAR;
        case .NEAREST_MIPMAP_NEAREST; #through;
        case .LINEAR_MIPMAP_NEAREST;
            if filtering == .NEAREST return .NEAREST_MIPMAP_NEAREST;
            return .LINEAR_MIPMAP_NEAREST;
        case .NEAREST_MIPMAP_LINEAR; #through;
        case .LINEAR_MIPMAP_LINEAR;
            if filtering == .NEAREST return .NEAREST_MIPMAP_LINEAR;
            return .LINEAR_MIPMAP_LINEAR;
    }
}

gl_read_sampling_parameter :: (texture_binding_target: GL_Texture_Binding_Target, sampler: GL_Sampler_Handle, parameter: GLenum) -> GLint {
    value: GLint;
    if sampler gl_get_integer_parameter_for_sampler(sampler, parameter, *value);
    else gl_get_integer_parameter_for_texture_bound_to_binding_target_of_active_texture_unit(texture_binding_target, parameter, *value);
    return value;
}

gl_bind_texture_filter_for_draw :: (shader_program_handle: GL_Shader_Program_Handle, sampler_uniform_location: GL_Uniform_Location(GL_Texture_Unit),
                                    texture_binding_target: GL_Texture_Binding_Target, filtering: Texture_Filtering,
                                    override_sampler: *GL_Sampler_Handle) {
    if !gl_uniform_location_is_valid(sampler_uniform_location) return;
    unit := gl_get_texture_unit_for_sampler_uniform(shader_program_handle, sampler_uniform_location);
    unit_changes:=gl_start_state_recording();
    unit_changes.capture_kind=.ACTIVE_TEXTURE_UNIT;
    defer gl_restore_state_changes(unit_changes);
    if unit != gl_state.active_texture_unit && !gl_set_active_texture_unit(unit) return;

    source := gl_state.sampler_bindings[cast(s32) gl_state.active_texture_unit].sampler;
    min_filter: GL_Texture_Minification_Filter;
    mag_filter: GL_Texture_Magnification_Filter;
    if source {
        min_filter = gl_get_minification_filter_for_sampler(source);
        mag_filter = gl_get_magnification_filter_for_sampler(source);
    } else {
        min_filter = gl_get_minification_filter_for_texture_bound_to_binding_target_of_active_texture_unit(texture_binding_target);
        mag_filter = gl_get_magnification_filter_for_texture_bound_to_binding_target_of_active_texture_unit(texture_binding_target);
    }
    requested_min := gl_minification_filter_preserving_mipmaps(min_filter, filtering);
    requested_mag := gl_magnification_filter(filtering);
    if min_filter == requested_min && mag_filter == requested_mag return;

    if !override_sampler.* override_sampler.* = gl_create_sampler();
    sampler := override_sampler.*;
    gl_set_minification_filter_for_sampler(sampler, requested_min);
    gl_set_magnification_filter_for_sampler(sampler, requested_mag);
    for name: GLenum.[GL_TEXTURE_WRAP_S, GL_TEXTURE_WRAP_T, GL_TEXTURE_WRAP_R, GL_TEXTURE_COMPARE_MODE, GL_TEXTURE_COMPARE_FUNC]
        gl_set_integer_parameter_for_sampler(sampler, name, gl_read_sampling_parameter(texture_binding_target, source, name));
    for name: GLenum.[GL_TEXTURE_MIN_LOD, GL_TEXTURE_MAX_LOD, GL_TEXTURE_LOD_BIAS, GL_TEXTURE_BORDER_COLOR, GL_TEXTURE_MAX_ANISOTROPY] {
        if name == GL_TEXTURE_MAX_ANISOTROPY && !gl_supports_anisotropic_texture_filtering() continue;
        values: [4] GLfloat;
        if source gl_get_float_parameters_for_sampler(source, name, values.data);
        else gl_get_float_parameters_for_texture_bound_to_binding_target_of_active_texture_unit(texture_binding_target, name, values.data);
        gl_set_float_parameters_for_sampler(sampler, name, values.data);
    }
    gl_bind_sampler_to_texture_unit(unit,sampler);
}

