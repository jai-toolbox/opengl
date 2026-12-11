// These command phases have no complete initial-state query in GL 3.3.
// A new native context is known inactive; imported contexts may be unknown.
// They are command execution, not reversible setting-record operations.
GL_Conditional_Render_Mode :: enum u32 #specified {
    WAIT :: GL_QUERY_WAIT;
    NO_WAIT :: GL_QUERY_NO_WAIT;
    BY_REGION_WAIT :: GL_QUERY_BY_REGION_WAIT;
    BY_REGION_NO_WAIT :: GL_QUERY_BY_REGION_NO_WAIT;
}

GL_Command_Phases :: struct {
    transform_feedback: struct {
        known, active, primitive_mode_known: bool;
        primitive_mode: GL_Primitive_Topology;
    };
    conditional_rendering: struct {
        known, active: bool;
        query: GL_Query_Handle;
        mode: GL_Conditional_Render_Mode;
    };
}

gl_begin_transform_feedback :: (primitive_mode:GL_Primitive_Topology) {
    before:=gl_state.command_phases.transform_feedback;
    glBeginTransformFeedback(cast(GLenum)primitive_mode);
    capture_transform_feedback_phase();
    after:=*gl_state.command_phases.transform_feedback;
    if before.known && !before.active && after.known && after.active {
        after.primitive_mode=primitive_mode;after.primitive_mode_known=true;
    }
}

gl_end_transform_feedback :: () {
    glEndTransformFeedback();
    // If there was no active phase the call is rejected, but it was already
    // inactive. Neither outcome leaves an active phase after this command.
    gl_state.command_phases.transform_feedback.known=true;
    gl_state.command_phases.transform_feedback.active=false;
}

gl_begin_conditional_rendering :: (query:GL_Query_Handle,mode:GL_Conditional_Render_Mode) -> bool {
    phase:=*gl_state.command_phases.conditional_rendering;
    if !phase.known || phase.active return false;
    if mode!=.WAIT && mode!=.NO_WAIT && mode!=.BY_REGION_WAIT && mode!=.BY_REGION_NO_WAIT return false;
    valid:=false;
    for object:gl_state.query_objects if object.query==query && object.target_known && (object.target==GL_SAMPLES_PASSED || object.target==GL_ANY_SAMPLES_PASSED) valid=true;
    for target:gl_state.query_targets if target.current_query==query valid=false;
    if !valid || !glIsQuery(cast(GLuint)query) return false;
    glBeginConditionalRender(cast(GLuint)query,cast(GLenum)mode);
    phase.active=true;phase.query=query;phase.mode=mode;return true;
}

gl_end_conditional_rendering :: () {
    glEndConditionalRender();
    gl_state.command_phases.conditional_rendering.known=true;
    gl_state.command_phases.conditional_rendering.active=false;
}

#scope_module

initialize_command_phases :: (newly_created:bool) {
    gl_state.command_phases.transform_feedback.known=newly_created;
    gl_state.command_phases.conditional_rendering.known=newly_created;
    if !newly_created capture_transform_feedback_phase();
}

capture_transform_feedback_phase :: () {
    query_available:=gl_state.information.major_version>=4;
    for extension:gl_state.information.extensions if extension=="GL_ARB_transform_feedback2" query_available=true;
    phase:=*gl_state.command_phases.transform_feedback;
    if query_available {glGetBooleanv(GL_TRANSFORM_FEEDBACK_ACTIVE,*phase.active);phase.known=true;}
    else {phase.known=false;phase.primitive_mode_known=false;}
}
