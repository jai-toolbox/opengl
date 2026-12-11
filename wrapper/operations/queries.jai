GL_Query_Handle :: #type,distinct u32;

GL_Query_Target_State :: struct {
    target: GLenum;
    current_query: GL_Query_Handle;
    counter_bits: s32;
    supports_active_query: bool = true;
}

GL_Query_Object_State :: struct {
    query: GL_Query_Handle;
    target: GLenum;
    target_known: bool;
    // Availability/results are GPU-produced; use the live queries below.
}

gl_create_queries :: (queries: [] GL_Query_Handle) {
    push_allocator(gl_state.allocator);
    if queries.count == 0 return;
    glGenQueries(cast(GLsizei) queries.count, cast(*GLuint) queries.data);
    for query: queries array_add(*gl_state.query_objects, .{query=query});
}

gl_delete_queries :: (queries: [] GL_Query_Handle) {
    if queries.count == 0 return;
    glDeleteQueries(cast(GLsizei) queries.count, cast(*GLuint) queries.data);
    for query: queries if !glIsQuery(cast(GLuint) query) for object,index: gl_state.query_objects if object.query==query {
        array_ordered_remove_by_index(*gl_state.query_objects,index); break;
    }
    for *entry: gl_state.query_targets if entry.supports_active_query glGetQueryiv(entry.target, GL_CURRENT_QUERY, cast(*GLint) *entry.current_query);
}

gl_begin_query :: (target: GLenum, query: GL_Query_Handle) {
    glBeginQuery(target, cast(GLuint) query);
    capture_query_target(target);
    for entry:gl_state.query_targets if entry.target==target && entry.current_query==query && query!=0
        for *object: gl_state.query_objects if object.query==query {object.target=target;object.target_known=true;break;}
}

gl_end_query :: (target: GLenum) {
    glEndQuery(target);
    capture_query_target(target);
}

gl_query_timestamp :: (query: GL_Query_Handle) {
    for object:gl_state.query_objects if object.query==query && object.target_known && object.target!=GL_TIMESTAMP return;
    glQueryCounter(cast(GLuint) query, GL_TIMESTAMP);
    if glIsQuery(cast(GLuint) query) for *object: gl_state.query_objects if object.query==query {
        object.target=GL_TIMESTAMP;object.target_known=true;break;
    }
}

gl_get_query_integer_parameter :: (
    query: GL_Query_Handle,
    parameter_name: GLenum,
    value: *GLint,
) {
    glGetQueryObjectiv(cast(GLuint) query, parameter_name, value);
}

gl_get_query_target_integer_parameter :: (target: GLenum, parameter_name: GLenum, value: *GLint) {
    glGetQueryiv(target,parameter_name,value);
}

gl_get_query_u64_parameter :: (
    query: GL_Query_Handle,
    parameter_name: GLenum,
    value: *GLuint64,
) {
    glGetQueryObjectui64v(cast(GLuint) query, parameter_name, value);
}

#scope_module

initialize_query_targets :: (state: *GL_State) {
    for target: GLenum.[GL_SAMPLES_PASSED, GL_ANY_SAMPLES_PASSED, GL_TIME_ELAPSED, GL_PRIMITIVES_GENERATED, GL_TRANSFORM_FEEDBACK_PRIMITIVES_WRITTEN] {
        entry := GL_Query_Target_State.{target=target};
        glGetQueryiv(target, GL_CURRENT_QUERY, cast(*GLint) *entry.current_query);
        glGetQueryiv(target, GL_QUERY_COUNTER_BITS, *entry.counter_bits);
        array_add(*state.query_targets,entry);
    }
    timestamp:=GL_Query_Target_State.{target=GL_TIMESTAMP,supports_active_query=false};
    glGetQueryiv(GL_TIMESTAMP,GL_QUERY_COUNTER_BITS,*timestamp.counter_bits);
    array_add(*state.query_targets,timestamp);
}

capture_query_target :: (target: GLenum) {
    for *entry: gl_state.query_targets if entry.target==target {
        glGetQueryiv(target, GL_CURRENT_QUERY, cast(*GLint) *entry.current_query);
        return;
    }
}
