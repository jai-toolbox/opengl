GL_Buffer_Handle :: #type,distinct u32;

GL_Buffer_Binding_Point :: #type,distinct u32;

GL_Buffer_Binding_Query :: enum u32 #specified {
    ARRAY        :: GL_ARRAY_BUFFER_BINDING;
    ELEMENT      :: GL_ELEMENT_ARRAY_BUFFER_BINDING;
    UNIFORM      :: GL_UNIFORM_BUFFER_BINDING;
    PIXEL_PACK   :: GL_PIXEL_PACK_BUFFER_BINDING;
    PIXEL_UNPACK :: GL_PIXEL_UNPACK_BUFFER_BINDING;
}

gl_create_buffer :: () -> GL_Buffer_Handle {
    push_allocator(gl_state.shared_objects.allocator);
    buffer: GL_Buffer_Handle;
    glGenBuffers(1, cast(*GLuint) *buffer);
    if buffer!=0 array_add(*gl_state.shared_objects.buffers,.{buffer=buffer,generation=next_shared_resource_generation()});
    return buffer;
}

gl_create_buffers :: (buffers: [] GL_Buffer_Handle) {
    push_allocator(gl_state.shared_objects.allocator);
    if buffers.count == 0 return;
    glGenBuffers(cast(GLsizei) buffers.count, cast(*GLuint) buffers.data);
    for buffer:buffers if buffer!=0 array_add(*gl_state.shared_objects.buffers,.{buffer=buffer,generation=next_shared_resource_generation()});
}

gl_delete_buffer :: (buffer: GL_Buffer_Handle) {
    glDeleteBuffers(1, cast(*GLuint) *buffer);
    forget_buffer_object(buffer);
    for *binding: gl_state.buffer_bindings {
        if binding.buffer == buffer {binding.buffer=0;binding.object_generation=0;}
    }
    for *binding: gl_state.indexed_buffer_bindings {
        if binding.buffer == buffer { binding.buffer = 0; binding.byte_offset=0; binding.byte_count=0; binding.object_generation=0; }
    }
    for *binding: gl_state.vertex_array_bindings {
        if binding.vertex_array == gl_state.vertex_array && binding.element_array_buffer == buffer {
            binding.element_array_buffer = 0;binding.element_array_buffer_generation=0;
        }
        if binding.vertex_array == gl_state.vertex_array for *attribute: binding.attributes if attribute.buffer == buffer {attribute.buffer=0;attribute.buffer_generation=0;}
    }
    if gl_state.element_array_buffer == buffer {
        gl_state.element_array_buffer = 0;gl_state.element_array_buffer_generation=0;
    }
}

gl_delete_buffers :: (buffers: [] GL_Buffer_Handle) {
    if buffers.count == 0 return;
    glDeleteBuffers(cast(GLsizei) buffers.count, cast(*GLuint) buffers.data);
    for buffer: buffers {
        forget_buffer_object(buffer);
        for *binding: gl_state.buffer_bindings {
            if binding.buffer == buffer {binding.buffer=0;binding.object_generation=0;}
        }
        for *binding: gl_state.indexed_buffer_bindings {
            if binding.buffer == buffer { binding.buffer = 0; binding.byte_offset=0; binding.byte_count=0; binding.object_generation=0; }
        }
        for *binding: gl_state.vertex_array_bindings {
            if binding.vertex_array == gl_state.vertex_array && binding.element_array_buffer == buffer {
                binding.element_array_buffer = 0;binding.element_array_buffer_generation=0;
            }
            if binding.vertex_array == gl_state.vertex_array for *attribute: binding.attributes if attribute.buffer == buffer {attribute.buffer=0;attribute.buffer_generation=0;}
        }
        if gl_state.element_array_buffer == buffer {
            gl_state.element_array_buffer = 0;gl_state.element_array_buffer_generation=0;
        }
    }
}

gl_track_buffer_binding :: (binding_target: GLenum, buffer: GL_Buffer_Handle) {
    push_allocator(gl_state.allocator);
    if binding_target == GL_ELEMENT_ARRAY_BUFFER {
        gl_state.element_array_buffer = buffer;
        gl_state.element_array_buffer_generation = buffer_object_generation(buffer);

        for *binding: gl_state.vertex_array_bindings {
            if binding.vertex_array == gl_state.vertex_array {
                binding.element_array_buffer = buffer;
                binding.element_array_buffer_generation = gl_state.element_array_buffer_generation;
                return;
            }
        }

        array_add(*gl_state.vertex_array_bindings, .{
            vertex_array = gl_state.vertex_array,
            element_array_buffer = buffer,
            element_array_buffer_generation = gl_state.element_array_buffer_generation,
        });
        return;
    }

    for *binding: gl_state.buffer_bindings {
        if binding.binding_target == binding_target {
            binding.buffer = buffer;
            binding.object_generation = buffer_object_generation(buffer);
            return;
        }
    }

    array_add(*gl_state.buffer_bindings, .{
        binding_target = binding_target,
        buffer = buffer,
        object_generation = buffer_object_generation(buffer),
    });
}

gl_track_indexed_buffer_binding :: (
    binding_target: GLenum,
    binding_point: GL_Buffer_Binding_Point,
    buffer: GL_Buffer_Handle,
    mode: GL_Buffer_Range_Mode = .UNKNOWN,
) {
    push_allocator(gl_state.allocator);
    native_buffer: GL_Buffer_Handle;
    offset, count: s64;
    query, start_query, size_query: GLenum;
    if binding_target == GL_UNIFORM_BUFFER {
        query = GL_UNIFORM_BUFFER_BINDING; start_query = GL_UNIFORM_BUFFER_START; size_query = GL_UNIFORM_BUFFER_SIZE;
    } else if binding_target == GL_TRANSFORM_FEEDBACK_BUFFER {
        query = GL_TRANSFORM_FEEDBACK_BUFFER_BINDING; start_query = GL_TRANSFORM_FEEDBACK_BUFFER_START; size_query = GL_TRANSFORM_FEEDBACK_BUFFER_SIZE;
    } else return;
    glGetIntegeri_v(query, cast(GLuint) binding_point, cast(*GLint) *native_buffer);
    glGetInteger64i_v(start_query, cast(GLuint) binding_point, *offset);
    glGetInteger64i_v(size_query, cast(GLuint) binding_point, *count);
    for *binding: gl_state.indexed_buffer_bindings {
        if binding.binding_target == binding_target &&
           binding.binding_point == binding_point {
            binding.buffer = native_buffer;
            binding.object_generation = buffer_object_generation(native_buffer);
            binding.byte_offset = offset;
            binding.byte_count = count;
            if mode != .UNKNOWN && native_buffer == buffer binding.range_mode=mode;
            return;
        }
    }

    array_add(*gl_state.indexed_buffer_bindings, .{
        binding_target = binding_target,
        binding_point = binding_point,
        buffer = native_buffer, byte_offset = offset, byte_count = count, object_generation=buffer_object_generation(native_buffer),range_mode=mode,
    });
}

gl_get_tracked_buffer_bound_to_binding_target :: (
    binding_target: GLenum,
) -> GL_Buffer_Handle {
    if binding_target == GL_ELEMENT_ARRAY_BUFFER {
        return gl_state.element_array_buffer;
    }

    for binding: gl_state.buffer_bindings {
        if binding.binding_target == binding_target return binding.buffer;
    }
    return 0;
}

gl_get_tracked_buffer_bound_to_indexed_binding_point_of_binding_target :: (
    binding_target: GLenum,
    binding_point: GL_Buffer_Binding_Point,
) -> GL_Buffer_Handle {
    for binding: gl_state.indexed_buffer_bindings {
        if binding.binding_target == binding_target &&
           binding.binding_point == binding_point {
            return binding.buffer;
        }
    }
    return 0;
}





gl_allocate_storage_for_buffer_bound_to_binding_target :: (
    binding_target: GLenum,
    byte_count: GLsizeiptr,
    initial_data: *void,
    usage: GLenum,
) {
    glBufferData(binding_target, byte_count, initial_data, usage);
    capture_bound_buffer_object(binding_target, true);
    buffer := gl_get_tracked_buffer_bound_to_binding_target(binding_target);
    for binding: gl_state.indexed_buffer_bindings if binding.buffer == buffer && buffer != 0
        gl_track_indexed_buffer_binding(binding.binding_target, binding.binding_point, buffer);
}

gl_bind_buffer_to_binding_target :: (binding_target: GLenum, buffer: GL_Buffer_Handle) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_bind_buffer_to_binding_target(recording,binding_target, buffer);}
            recording=recording.previous;
        }
    }

    if !valid_buffer_binding_target(binding_target) return;
    glBindBuffer(binding_target, cast(GLuint) buffer);
    if binding_target == GL_ELEMENT_ARRAY_BUFFER && gl_state.vertex_array == 0 return;
    actual:GL_Buffer_Handle;
    query:GLenum;
    if binding_target== {
        case GL_ARRAY_BUFFER; query=GL_ARRAY_BUFFER_BINDING;
        case GL_ELEMENT_ARRAY_BUFFER; query=GL_ELEMENT_ARRAY_BUFFER_BINDING;
        case GL_UNIFORM_BUFFER; query=GL_UNIFORM_BUFFER_BINDING;
        case GL_PIXEL_PACK_BUFFER; query=GL_PIXEL_PACK_BUFFER_BINDING;
        case GL_PIXEL_UNPACK_BUFFER; query=GL_PIXEL_UNPACK_BUFFER_BINDING;
        case GL_COPY_READ_BUFFER; query=GL_COPY_READ_BUFFER_BINDING;
        case GL_COPY_WRITE_BUFFER; query=GL_COPY_WRITE_BUFFER_BINDING;
        case GL_TRANSFORM_FEEDBACK_BUFFER; query=GL_TRANSFORM_FEEDBACK_BUFFER_BINDING;
        case GL_TEXTURE_BUFFER; query=GL_TEXTURE_BUFFER_BINDING;
    }
    glGetIntegerv(query,cast(*GLint)*actual);
    gl_track_buffer_binding(binding_target, actual);
    capture_bound_buffer_object(binding_target);
    gl_track_buffer_binding(binding_target, actual);
}

gl_bind_buffer_to_indexed_binding_point_of_binding_target :: (
    binding_target: GLenum,
    binding_point: GL_Buffer_Binding_Point,
    buffer: GL_Buffer_Handle,
) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_bind_buffer_to_indexed_binding_point_of_binding_target(recording,binding_target, binding_point, buffer);}
            recording=recording.previous;
        }
    }

    if !valid_indexed_buffer_binding(binding_target, binding_point) return;
    glBindBufferBase(binding_target, cast(GLuint) binding_point, cast(GLuint) buffer);
    actual: GL_Buffer_Handle;
    glGetIntegerv(cast(GLenum) (ifx binding_target==GL_UNIFORM_BUFFER then GL_UNIFORM_BUFFER_BINDING else GL_TRANSFORM_FEEDBACK_BUFFER_BINDING), cast(*GLint) *actual);
    gl_track_buffer_binding(binding_target, actual);
    capture_bound_buffer_object(binding_target);
    mode:=GL_Buffer_Range_Mode.WHOLE_BUFFER;
    if binding_target==GL_TRANSFORM_FEEDBACK_BUFFER && (!gl_state.command_phases.transform_feedback.known || gl_state.command_phases.transform_feedback.active) mode=.UNKNOWN;
    gl_track_indexed_buffer_binding(binding_target, binding_point, buffer,mode);
}

gl_bind_buffer_range_to_indexed_binding_point_of_binding_target :: (
    binding_target: GLenum, binding_point: GL_Buffer_Binding_Point, buffer: GL_Buffer_Handle,
    byte_offset: GLintptr, byte_count: GLsizeiptr,
) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_bind_buffer_range_to_indexed_binding_point_of_binding_target(recording,binding_target, binding_point, buffer, byte_offset, byte_count);}
            recording=recording.previous;
        }
    }

    if !valid_indexed_buffer_binding(binding_target, binding_point) return;
    // A rejected range must not change the cached Base-versus-Range mode.
    valid_range := buffer == 0 || (byte_offset >= 0 && byte_count > 0);
    if buffer != 0 && binding_target == GL_UNIFORM_BUFFER valid_range = valid_range && byte_offset % gl_state.limits.uniform_buffer_offset_alignment == 0;
    if buffer != 0 && binding_target == GL_TRANSFORM_FEEDBACK_BUFFER valid_range = valid_range && byte_offset % 4 == 0 && byte_count % 4 == 0;
    if binding_target == GL_TRANSFORM_FEEDBACK_BUFFER valid_range = valid_range && gl_state.command_phases.transform_feedback.known && !gl_state.command_phases.transform_feedback.active;
    glBindBufferRange(binding_target, cast(GLuint) binding_point, cast(GLuint) buffer, byte_offset, byte_count);
    actual: GL_Buffer_Handle;
    glGetIntegerv(cast(GLenum) (ifx binding_target==GL_UNIFORM_BUFFER then GL_UNIFORM_BUFFER_BINDING else GL_TRANSFORM_FEEDBACK_BUFFER_BINDING), cast(*GLint) *actual);
    gl_track_buffer_binding(binding_target, actual);
    capture_bound_buffer_object(binding_target);
    gl_track_indexed_buffer_binding(binding_target, binding_point, buffer,ifx valid_range then .RANGE else .UNKNOWN);
}

gl_update_subdata_in_buffer_bound_to_binding_target :: (
    binding_target: GLenum,
    byte_offset: GLintptr,
    byte_count: GLsizeiptr,
    data: *void,
) {
    glBufferSubData(binding_target, byte_offset, byte_count, data);
}

gl_read_subdata_from_buffer_bound_to_binding_target :: (
    binding_target: GLenum,
    byte_offset: GLintptr,
    byte_count: GLsizeiptr,
    data: *void,
) {
    glGetBufferSubData(binding_target, byte_offset, byte_count, data);
}

#scope_module

valid_buffer_binding_target :: (target: GLenum) -> bool {
    return target == GL_ARRAY_BUFFER || target == GL_ELEMENT_ARRAY_BUFFER || target == GL_UNIFORM_BUFFER ||
           target == GL_PIXEL_PACK_BUFFER || target == GL_PIXEL_UNPACK_BUFFER || target == GL_COPY_READ_BUFFER ||
           target == GL_COPY_WRITE_BUFFER || target == GL_TRANSFORM_FEEDBACK_BUFFER || target == GL_TEXTURE_BUFFER;
}

valid_indexed_buffer_binding :: (target: GLenum, point: GL_Buffer_Binding_Point) -> bool {
    if target == GL_UNIFORM_BUFFER return cast(u32) point < cast(u32) gl_state.limits.max_uniform_buffer_bindings;
    if target == GL_TRANSFORM_FEEDBACK_BUFFER return cast(u32) point < cast(u32) gl_state.limits.max_transform_feedback_separate_attribs;
    return false;
}
