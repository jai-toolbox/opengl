GL_Vertex_Value_Kind :: enum { UNKNOWN; FLOATING; SIGNED; UNSIGNED; }

GL_Current_Vertex_Attribute :: struct {
    // Attribute zero cannot be queried in 3.3 core. Its value becomes known
    // after a setter here; other initial values are read from the driver.
    known: bool;
    kind: GL_Vertex_Value_Kind;
    floating: Vector4;
    signed: [4]s32;
    unsigned: [4]u32;
}

gl_set_current_vertex_attribute :: (location: GL_Vertex_Attribute_Location, value: $T) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_current_vertex_attribute(recording,location, value);}
            recording=recording.previous;
        }
    }

    if location < 0 || cast(s32) location >= gl_state.vertex_processing.current_attributes.count return;
    #if T == Vector4 { glVertexAttrib4fv(cast(u32) location, *value.x); }
    else #if T == [4]s32 { glVertexAttribI4iv(cast(u32) location, value.data); }
    else #if T == [4]u32 { glVertexAttribI4uiv(cast(u32) location, value.data); }
    else { #assert false, "Current vertex attribute requires Vector4, [4]s32 or [4]u32."; }
    entry := *gl_state.vertex_processing.current_attributes[cast(s32) location];
    if location != 0 read_current_vertex_attribute(cast(u32) location, entry);
    entry.known = true;
    #if T == Vector4 { entry.kind = .FLOATING; entry.floating=value; }
    else #if T == [4]s32 { entry.kind = .SIGNED; entry.signed=value; }
    else #if T == [4]u32 { entry.kind = .UNSIGNED; entry.unsigned=value; }
    if !gl_state.command_phases.conditional_rendering.known || gl_state.command_phases.conditional_rendering.active {
        // Conditional rendering can discard current-value commands. Preserve
        // queried representations, but do not claim the submitted type won.
        entry.kind=.UNKNOWN;
        if location==0 entry.known=false;
    }
}

#scope_module

invalidate_drawn_vertex_values :: () {
    // Array-enabled attributes become unspecified after drawing (GL 3.3,
    // section 2.8.3). A cached previous constant is no longer a known value.
    for vao:gl_state.vertex_array_bindings if vao.vertex_array==gl_state.vertex_array {
        for attribute,index:vao.attributes if attribute.enabled {
            gl_state.vertex_processing.current_attributes[index].known=false;
            gl_state.vertex_processing.current_attributes[index].kind=.UNKNOWN;
        }
        return;
    }
}

initialize_vertex_values :: (state: *GL_State) {
    array_resize(*state.vertex_processing.current_attributes, state.limits.max_vertex_attribs);
    for *entry,index: state.vertex_processing.current_attributes if index != 0 read_current_vertex_attribute(cast(u32) index, entry);
}

read_current_vertex_attribute :: (index: u32, entry: *GL_Current_Vertex_Attribute) {
    glGetVertexAttribfv(index, GL_CURRENT_VERTEX_ATTRIB, *entry.floating.x);
    glGetVertexAttribIiv(index, GL_CURRENT_VERTEX_ATTRIB, entry.signed.data);
    glGetVertexAttribIuiv(index, GL_CURRENT_VERTEX_ATTRIB, entry.unsigned.data);
    entry.known = true;
}
