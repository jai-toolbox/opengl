// Each context texture unit holds a separate texture binding for each target
// and an optional sampler-object binding. The context's active texture selector
// chooses which unit bound-texture configuration calls address.
// A program's sampler uniform stores a zero-based unit index for drawing.
// The shader sampler type determines which texture target binding it reads.
// A bound sampler object supplies filtering, wrapping and other sampling
// parameters in place of those on the texture. With sampler zero, sampling
// uses the texture's parameters. Texture images remain owned by the texture
// object. See textures.jai and terminology.txt for texture storage.

GL_Texture_Unit :: #type,distinct s32;

gl_track_texture_binding_of_active_texture_unit :: ($Kind: GL_Texture_Binding_Target, texture: GL_Texture_Handle(Kind)) {
    push_allocator(gl_state.allocator);
    bindings := gl_texture_binding_registry(Kind, gl_state);
    for *binding: bindings.* if binding.texture_unit == gl_state.active_texture_unit {
        binding.texture = texture;
        binding.object_generation = gl_texture_object_generation(texture);
        return;
    }
    array_add(bindings, .{texture_unit = gl_state.active_texture_unit,
        texture = texture, object_generation = gl_texture_object_generation(texture)});
}

gl_get_tracked_texture_bound_to_binding_target_of_texture_unit :: ($Kind: GL_Texture_Binding_Target, texture_unit: GL_Texture_Unit) -> GL_Texture_Handle(Kind) {
    bindings := gl_texture_binding_registry(Kind, gl_state);
    for binding: bindings.* if binding.texture_unit == texture_unit return binding.texture;
    return .{};
}

gl_get_tracked_texture_bound_to_binding_target_of_active_texture_unit :: ($Kind: GL_Texture_Binding_Target) -> GL_Texture_Handle(Kind) {
    return gl_get_tracked_texture_bound_to_binding_target_of_texture_unit(Kind, gl_state.active_texture_unit);
}



gl_set_active_texture_unit :: (index: GL_Texture_Unit) -> bool {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL || recording.capture_kind==.ACTIVE_TEXTURE_UNIT {record_before_gl_set_active_texture_unit(recording,index);}
            recording=recording.previous;
        }
    }

    if !gl_state {
        log_error("Select an OpenGL context with gl_use_context_state before setting a texture unit.");
        return false;
    }
    unit_count := gl_state.combined_texture_image_unit_count;
    if index < 0 || cast(s32) index >= unit_count {
        log_error("Texture unit index % is outside this context's range [0, %).", index, unit_count);
        return false;
    }
    glActiveTexture(GL_TEXTURE0 + cast(GLenum) index);
    gl_state.active_texture_unit = index;
    return true;
}

gl_bind_texture_to_binding_target_of_active_texture_unit :: ($Kind: GL_Texture_Binding_Target, texture: GL_Texture_Handle(Kind)) -> bool {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_bind_texture_to_binding_target_of_active_texture_unit(recording,Kind, texture);}
            recording=recording.previous;
        }
    }

    if !gl_state || !gl_texture_binding_target_supported(Kind) return false;
    if texture.value != 0 && gl_texture_object_generation(texture) == 0 return false;
    glBindTexture(cast(GLenum) Kind, texture.value);
    gl_track_texture_binding_of_active_texture_unit(Kind, texture);
    return true;
}

// Only restore a previously captured, live native binding. It can belong to a
// foreign object; restoration does not implicitly register that foreign name.
gl_restore_texture_binding_of_active_texture_unit :: (texture: GL_Texture_Handle($Kind)) -> bool {
    if texture.value != 0 && !gl_texture_object_exists(texture) return false;
    glBindTexture(cast(GLenum) Kind, texture.value);
    if !native_texture_binding_matches(texture) return false;
    gl_track_texture_binding_of_active_texture_unit(Kind, texture);
    return true;
}

// Another sharing context can delete/reuse a name while its old object stays
// bound here. Preserve the old binding when rebinding that name would replace it.
gl_texture_binding_can_be_restored :: ($Kind: GL_Texture_Binding_Target, texture: GL_Texture_Handle(Kind), unit: GL_Texture_Unit) -> bool {
    if texture.value == 0 return true;
    if !gl_texture_object_exists(texture) return false;
    generation := gl_texture_object_generation(texture);
    if generation == 0 && gl_texture_name_is_registered_with_another_kind(texture) return false;
    bindings := gl_texture_binding_registry(Kind, gl_state);
    for binding: bindings.* if binding.texture_unit == unit && binding.texture == texture
        return binding.object_generation == generation;
    return true;
}

gl_texture_binding_target_supported :: (target: GL_Texture_Binding_Target) -> bool {
    if #complete target == {
        case .TEXTURE_CUBE_MAP_ARRAY; return gl.GL_VERSION_4_0 || gl_supports_extension("GL_ARB_texture_cube_map_array");
        case .TEXTURE_1D; #through;
        case .TEXTURE_2D; #through;
        case .TEXTURE_3D; #through;
        case .TEXTURE_1D_ARRAY; #through;
        case .TEXTURE_2D_ARRAY; #through;
        case .TEXTURE_RECTANGLE; #through;
        case .TEXTURE_CUBE_MAP; #through;
        case .TEXTURE_BUFFER; #through;
        case .TEXTURE_2D_MULTISAMPLE; #through;
        case .TEXTURE_2D_MULTISAMPLE_ARRAY; return true;
    }
    return false;
}



gl_unbind_texture_from_binding_target_of_active_texture_unit :: ($Kind: GL_Texture_Binding_Target) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_unbind_texture_from_binding_target_of_active_texture_unit(recording,Kind);}
            recording=recording.previous;
        }
    }

    gl_bind_texture_to_binding_target_of_active_texture_unit(Kind, GL_Texture_Handle(Kind).{});
}

gl_bind_sampler_to_texture_unit :: (texture_unit: GL_Texture_Unit, sampler_handle: GL_Sampler_Handle) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_bind_sampler_to_texture_unit(recording,texture_unit, sampler_handle);}
            recording=recording.previous;
        }
    }

    if texture_unit < 0 || cast(s32) texture_unit >= gl_state.sampler_bindings.count return;
    if sampler_handle != 0 && !glIsSampler(cast(GLuint) sampler_handle) return;
    glBindSampler(cast(GLuint) texture_unit, cast(GLuint) sampler_handle);
    capture_sampler_object(sampler_handle);
    gl_state.sampler_bindings[cast(s32) texture_unit] = .{sampler=sampler_handle,object_generation=sampler_object_generation(sampler_handle)};
}

gl_unbind_sampler_from_texture_unit :: (texture_unit: GL_Texture_Unit) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_unbind_sampler_from_texture_unit(recording,texture_unit);}
            recording=recording.previous;
        }
    }

    gl_bind_sampler_to_texture_unit(texture_unit, 0);
}

#scope_module

// Native validation at the foreign-object import/restore boundary. A failed
// wrong-kind bind must not publish an incorrect binding in the public state.
native_texture_binding_matches :: (texture: GL_Texture_Handle($Kind)) -> bool {
    query: GLenum;
    if #complete Kind == {
        case .TEXTURE_1D; query = GL_TEXTURE_BINDING_1D;
        case .TEXTURE_2D; query = GL_TEXTURE_BINDING_2D;
        case .TEXTURE_3D; query = GL_TEXTURE_BINDING_3D;
        case .TEXTURE_1D_ARRAY; query = GL_TEXTURE_BINDING_1D_ARRAY;
        case .TEXTURE_2D_ARRAY; query = GL_TEXTURE_BINDING_2D_ARRAY;
        case .TEXTURE_RECTANGLE; query = GL_TEXTURE_BINDING_RECTANGLE;
        case .TEXTURE_CUBE_MAP; query = GL_TEXTURE_BINDING_CUBE_MAP;
        case .TEXTURE_BUFFER; query = GL_TEXTURE_BINDING_BUFFER;
        case .TEXTURE_2D_MULTISAMPLE; query = GL_TEXTURE_BINDING_2D_MULTISAMPLE;
        case .TEXTURE_2D_MULTISAMPLE_ARRAY; query = GL_TEXTURE_BINDING_2D_MULTISAMPLE_ARRAY;
        case .TEXTURE_CUBE_MAP_ARRAY; query = GL_TEXTURE_BINDING_CUBE_MAP_ARRAY;
    }
    actual: u32;
    glGetIntegerv(query, cast(*GLint) *actual);
    return actual == texture.value;
}



