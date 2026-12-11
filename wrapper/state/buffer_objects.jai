// Buffer contents can be changed by GPU execution; these records describe the
// object and its storage/mapping configuration, not a duplicate of its bytes.
GL_Buffer_Object_State :: struct {
    buffer: GL_Buffer_Handle;
    generation: u64;
    initialized: bool;
    size: s64;
    usage: GLenum;
    access: GLenum;
    access_flags: u32;
    mapped: bool;
    mapped_pointer: *void;
    map_offset, map_length: s64;
}

gl_map_buffer_bound_to_binding_target :: (target: GLenum, access: GLenum) -> *void {
    result := glMapBuffer(target, access);
    capture_bound_buffer_object(target, true);
    return result;
}

gl_map_range_of_buffer_bound_to_binding_target :: (target: GLenum, offset: s64, length: s64, access_flags: u32) -> *void {
    result := glMapBufferRange(target, offset, length, access_flags);
    capture_bound_buffer_object(target, true);
    return result;
}

gl_flush_mapped_range_of_buffer_bound_to_binding_target :: (target: GLenum, offset: s64, length: s64) {
    glFlushMappedBufferRange(target, offset, length);
}

gl_unmap_buffer_bound_to_binding_target :: (target: GLenum) -> bool {
    result := glUnmapBuffer(target);
    capture_bound_buffer_object(target, true);
    return result;
}

#scope_module

capture_bound_buffer_object :: (target: GLenum, force: bool = false) {
    push_allocator(gl_state.shared_objects.allocator);
    buffer := gl_get_tracked_buffer_bound_to_binding_target(target);
    if buffer == 0 return;
    entry: *GL_Buffer_Object_State;
    for *object: gl_state.shared_objects.buffers if object.buffer == buffer { entry=object; break; }
    if !entry {
        array_add(*gl_state.shared_objects.buffers, .{buffer=buffer,generation=next_shared_resource_generation()});
        entry = *gl_state.shared_objects.buffers[gl_state.shared_objects.buffers.count-1];
    }
    if entry.initialized && !force return;
    glGetBufferParameteri64v(target, GL_BUFFER_SIZE, *entry.size);
    glGetBufferParameteriv(target, GL_BUFFER_USAGE, cast(*GLint) *entry.usage);
    glGetBufferParameteriv(target, GL_BUFFER_ACCESS, cast(*GLint) *entry.access);
    glGetBufferParameteriv(target, GL_BUFFER_ACCESS_FLAGS, cast(*GLint) *entry.access_flags);
    value: GLint;
    glGetBufferParameteriv(target, GL_BUFFER_MAPPED, *value); entry.mapped = value != 0;
    glGetBufferPointerv(target, GL_BUFFER_MAP_POINTER, *entry.mapped_pointer);
    glGetBufferParameteri64v(target, GL_BUFFER_MAP_OFFSET, *entry.map_offset);
    glGetBufferParameteri64v(target, GL_BUFFER_MAP_LENGTH, *entry.map_length);
    entry.initialized = true;
}

forget_buffer_object :: (buffer: GL_Buffer_Handle) {
    for object,index: gl_state.shared_objects.buffers if object.buffer == buffer {
        array_ordered_remove_by_index(*gl_state.shared_objects.buffers,index);
        return;
    }
}

buffer_object_generation :: (buffer: GL_Buffer_Handle) -> u64 {
    for object:gl_state.shared_objects.buffers if object.buffer==buffer return object.generation;
    return 0;
}
