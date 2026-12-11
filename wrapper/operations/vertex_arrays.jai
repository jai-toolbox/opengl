GL_Vertex_Array_Handle :: #type,distinct u32;

GL_Vertex_Attribute_Location :: #type,distinct s32;

GL_Vertex_Attribute_State :: struct {
    enabled, normalized, integer_values: bool;
    size, stride: s32;
    component_type: GLenum;
    divisor: u32;
    buffer: GL_Buffer_Handle;
    buffer_generation: u64;
    pointer: *void;
}

gl_create_vertex_array :: () -> GL_Vertex_Array_Handle {
    push_allocator(gl_state.allocator);
    vertex_array: GL_Vertex_Array_Handle;
    glGenVertexArrays(1, cast(*GLuint) *vertex_array);
    if vertex_array != 0 array_add(*gl_state.vertex_array_bindings, .{vertex_array=vertex_array,generation=next_local_resource_generation()});
    return vertex_array;
}

gl_delete_vertex_array :: (vertex_array: GL_Vertex_Array_Handle) {
    glDeleteVertexArrays(1, cast(*GLuint) *vertex_array);
    for *binding, index: gl_state.vertex_array_bindings {
        if binding.vertex_array == vertex_array {
            array_free(binding.attributes);
            array_ordered_remove_by_index(*gl_state.vertex_array_bindings, index);
            break;
        }
    }
    if gl_state.vertex_array == vertex_array {
        gl_state.vertex_array = 0;
        gl_state.element_array_buffer = 0;
        gl_state.element_array_buffer_generation = 0;
    }
}



gl_bind_vertex_array :: (vertex_array: GL_Vertex_Array_Handle) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_bind_vertex_array(recording,vertex_array);}
            recording=recording.previous;
        }
    }

    push_allocator(gl_state.allocator);
    found := false;
    for binding: gl_state.vertex_array_bindings if binding.vertex_array == vertex_array found = true;
    if vertex_array != 0 && !found {
        if !glIsVertexArray(cast(GLuint) vertex_array) return;
        array_add(*gl_state.vertex_array_bindings, .{vertex_array=vertex_array,generation=next_local_resource_generation()});
    }
    glBindVertexArray(cast(GLuint) vertex_array);
    gl_state.vertex_array = vertex_array;
    gl_state.element_array_buffer = 0;
    gl_state.element_array_buffer_generation = 0;
    for *binding: gl_state.vertex_array_bindings {
        if binding.vertex_array == vertex_array {
            if vertex_array != 0 && !binding.attributes_initialized initialize_current_vertex_array(binding);
            gl_state.element_array_buffer = binding.element_array_buffer;
            gl_state.element_array_buffer_generation = binding.element_array_buffer_generation;
            break;
        }
    }
}

gl_unbind_vertex_array :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_unbind_vertex_array(recording);}
            recording=recording.previous;
        }
    }

    gl_bind_vertex_array(0);
}

gl_get_vertex_attribute_location_in_shader_program :: (
    shader_program: GL_Shader_Program_Handle,
    attribute_name: *GLchar,
) -> GL_Vertex_Attribute_Location {
    return cast(GL_Vertex_Attribute_Location) glGetAttribLocation(cast(GLuint) shader_program, attribute_name);
}

gl_enable_vertex_attribute_array :: (attribute_index: GL_Vertex_Attribute_Location) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_enable_vertex_attribute_array(recording,attribute_index);}
            recording=recording.previous;
        }
    }

    if !valid_vertex_attribute(attribute_index) return;
    glEnableVertexAttribArray(cast(GLuint) attribute_index);
    capture_vertex_attribute(attribute_index);
}

gl_disable_vertex_attribute_array :: (attribute_index: GL_Vertex_Attribute_Location) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_disable_vertex_attribute_array(recording,attribute_index);}
            recording=recording.previous;
        }
    }

    if !valid_vertex_attribute(attribute_index) return;
    glDisableVertexAttribArray(cast(GLuint) attribute_index);
    capture_vertex_attribute(attribute_index);
}

gl_set_vertex_attribute_divisor :: (attribute_index: GL_Vertex_Attribute_Location, divisor: u32) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_vertex_attribute_divisor(recording,attribute_index, divisor);}
            recording=recording.previous;
        }
    }

    if !valid_vertex_attribute(attribute_index) return;
    glVertexAttribDivisor(cast(GLuint) attribute_index, divisor);
    capture_vertex_attribute(attribute_index);
}

gl_define_vertex_attribute_pointer :: (
    attribute_index: GL_Vertex_Attribute_Location,
    component_count: GLint,
    component_type: GLenum,
    normalized: GLboolean,
    byte_stride: GLsizei,
    pointer: *void,
) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_define_vertex_attribute_pointer(recording,attribute_index, component_count, component_type, normalized, byte_stride, pointer);}
            recording=recording.previous;
        }
    }

    if !valid_vertex_attribute(attribute_index) return;
    glVertexAttribPointer(
        cast(GLuint) attribute_index,
        component_count,
        component_type,
        normalized,
        byte_stride,
        pointer,
    );
    capture_vertex_attribute(attribute_index, true);
}

gl_define_integer_vertex_attribute_pointer :: (
    attribute_index: GL_Vertex_Attribute_Location,
    component_count: GLint,
    component_type: GLenum,
    byte_stride: GLsizei,
    pointer: *void,
) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_define_integer_vertex_attribute_pointer(recording,attribute_index, component_count, component_type, byte_stride, pointer);}
            recording=recording.previous;
        }
    }

    if !valid_vertex_attribute(attribute_index) return;
    glVertexAttribIPointer(
        cast(GLuint) attribute_index,
        component_count,
        component_type,
        byte_stride,
        pointer,
    );
    capture_vertex_attribute(attribute_index, true);
}

#scope_module

valid_vertex_attribute :: (index: GL_Vertex_Attribute_Location) -> bool {
    return gl_state.vertex_array != 0 && index >= 0 && cast(s32) index < gl_state.limits.max_vertex_attribs;
}

initialize_current_vertex_array :: (binding: *GL_Vertex_Array_Binding_Metadata) {
    push_allocator(gl_state.allocator);
    glGetIntegerv(GL_ELEMENT_ARRAY_BUFFER_BINDING, cast(*GLint) *binding.element_array_buffer);
    binding.element_array_buffer_generation=buffer_object_generation(binding.element_array_buffer);
    array_resize(*binding.attributes, gl_state.limits.max_vertex_attribs);
    binding.attributes_initialized = true;
    for *attribute, index: binding.attributes read_vertex_attribute(cast(u32) index, attribute);
}

capture_vertex_attribute :: (index: GL_Vertex_Attribute_Location, defines_buffer: bool = false) {
    for *binding: gl_state.vertex_array_bindings if binding.vertex_array == gl_state.vertex_array {
        attribute := *binding.attributes[cast(s32) index];
        previous_buffer := attribute.buffer;
        previous_generation := attribute.buffer_generation;
        read_vertex_attribute(cast(u32) index, attribute);
        // Enabling an attribute does not replace a retained, deleted buffer with
        // a newly created object that happens to have the same numeric name.
        if !defines_buffer && attribute.buffer == previous_buffer attribute.buffer_generation = previous_generation;
        return;
    }
}

read_vertex_attribute :: (index: u32, attribute: *GL_Vertex_Attribute_State) {
    value: GLint;
    glGetVertexAttribiv(index, GL_VERTEX_ATTRIB_ARRAY_ENABLED, *value); attribute.enabled = value != 0;
    glGetVertexAttribiv(index, GL_VERTEX_ATTRIB_ARRAY_NORMALIZED, *value); attribute.normalized = value != 0;
    glGetVertexAttribiv(index, GL_VERTEX_ATTRIB_ARRAY_INTEGER, *value); attribute.integer_values = value != 0;
    glGetVertexAttribiv(index, GL_VERTEX_ATTRIB_ARRAY_SIZE, *attribute.size);
    glGetVertexAttribiv(index, GL_VERTEX_ATTRIB_ARRAY_STRIDE, *attribute.stride);
    glGetVertexAttribiv(index, GL_VERTEX_ATTRIB_ARRAY_TYPE, cast(*GLint) *attribute.component_type);
    glGetVertexAttribIuiv(index, GL_VERTEX_ATTRIB_ARRAY_DIVISOR, *attribute.divisor);
    glGetVertexAttribiv(index, GL_VERTEX_ATTRIB_ARRAY_BUFFER_BINDING, cast(*GLint) *attribute.buffer);
    attribute.buffer_generation=buffer_object_generation(attribute.buffer);
    glGetVertexAttribPointerv(index, GL_VERTEX_ATTRIB_ARRAY_POINTER, *attribute.pointer);
}
