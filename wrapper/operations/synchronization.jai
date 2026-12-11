GL_Sync_Handle :: #type,distinct u64;

GL_Sync_Object_State :: struct {
    sync: GL_Sync_Handle;
    condition: GLenum;
    flags: u32;
    object_type: GLenum;
    // Completion is produced asynchronously by the GPU. Query it live below.
}

gl_create_gpu_completion_fence :: () -> GL_Sync_Handle {
    push_allocator(gl_state.shared_objects.allocator);
    sync := cast(GL_Sync_Handle) glFenceSync(GL_SYNC_GPU_COMMANDS_COMPLETE, 0);
    if sync != 0 {
        object := GL_Sync_Object_State.{sync=sync};
        glGetSynciv(cast(GLsync)sync, GL_SYNC_CONDITION, 1, null, cast(*GLint)*object.condition);
        glGetSynciv(cast(GLsync)sync, GL_SYNC_FLAGS, 1, null, cast(*GLint)*object.flags);
        glGetSynciv(cast(GLsync)sync, GL_OBJECT_TYPE, 1, null, cast(*GLint)*object.object_type);
        array_add(*gl_state.shared_objects.sync_objects, object);
    }
    return sync;
}

gl_delete_sync :: (sync: GL_Sync_Handle) {
    glDeleteSync(cast(GLsync)sync);
    if !glIsSync(cast(GLsync)sync) for object,index:gl_state.shared_objects.sync_objects if object.sync==sync {
        array_ordered_remove_by_index(*gl_state.shared_objects.sync_objects,index);break;
    }
}

gl_wait_for_sync_on_cpu :: (sync: GL_Sync_Handle, flush_commands: bool, timeout_nanoseconds: u64) -> GLenum {
    flags:GLbitfield;
    if flush_commands flags=GL_SYNC_FLUSH_COMMANDS_BIT;
    return glClientWaitSync(cast(GLsync)sync,flags,timeout_nanoseconds);
}

gl_wait_for_sync_on_gpu :: (sync: GL_Sync_Handle) {
    glWaitSync(cast(GLsync)sync,0,GL_TIMEOUT_IGNORED);
}

gl_sync_is_signaled :: (sync: GL_Sync_Handle) -> bool {
    if !glIsSync(cast(GLsync)sync) return false;
    status:GLint;glGetSynciv(cast(GLsync)sync,GL_SYNC_STATUS,1,null,*status);
    return status==GL_SIGNALED;
}
