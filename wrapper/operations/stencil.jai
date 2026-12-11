gl_enable_stencil_test :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_enable_stencil_test(recording);}
            recording=recording.previous;
        }
    }

    glEnable(GL_STENCIL_TEST);
    gl_state.stencil.enabled = true;
}

gl_disable_stencil_test :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_disable_stencil_test(recording);}
            recording=recording.previous;
        }
    }

    glDisable(GL_STENCIL_TEST);
    gl_state.stencil.enabled = false;
}

gl_set_stencil_test :: (enabled: bool) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_stencil_test(recording,enabled);}
            recording=recording.previous;
        }
    }

    if enabled gl_enable_stencil_test(); else gl_disable_stencil_test();
}

gl_set_stencil_buffer_clear_value :: (value: s32) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_stencil_buffer_clear_value(recording,value);}
            recording=recording.previous;
        }
    }

    glClearStencil(value);
    gl_state.stencil.clear_value = value;
}

gl_set_stencil_function :: (face: GL_Cull_Face, comparison: GL_Depth_Comparison, reference: s32, mask: u32) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_stencil_function(recording,face, comparison, reference, mask);}
            recording=recording.previous;
        }
    }

    glStencilFuncSeparate(cast(GLenum) face, cast(GLenum) comparison, reference, mask);
    if face != .BACK capture_stencil_face(false, *gl_state.stencil.front);
    if face != .FRONT capture_stencil_face(true, *gl_state.stencil.back);
}

gl_set_stencil_write_mask :: (face: GL_Cull_Face, mask: u32) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_stencil_write_mask(recording,face, mask);}
            recording=recording.previous;
        }
    }

    glStencilMaskSeparate(cast(GLenum) face, mask);
    if face != .BACK capture_stencil_face(false, *gl_state.stencil.front);
    if face != .FRONT capture_stencil_face(true, *gl_state.stencil.back);
}

gl_set_stencil_operations :: (face: GL_Cull_Face, stencil_failure: GL_Stencil_Operation, depth_failure: GL_Stencil_Operation, depth_pass: GL_Stencil_Operation) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_stencil_operations(recording,face, stencil_failure, depth_failure, depth_pass);}
            recording=recording.previous;
        }
    }

    glStencilOpSeparate(cast(GLenum) face, cast(GLenum) stencil_failure, cast(GLenum) depth_failure, cast(GLenum) depth_pass);
    if face != .BACK capture_stencil_face(false, *gl_state.stencil.front);
    if face != .FRONT capture_stencil_face(true, *gl_state.stencil.back);
}

#scope_module

capture_stencil_face :: (back: bool, face: *GL_Stencil_Face_State) {
    glGetIntegerv(cast(GLenum) (ifx back then GL_STENCIL_BACK_FUNC else GL_STENCIL_FUNC), cast(*GLint) *face.comparison);
    glGetIntegerv(cast(GLenum) (ifx back then GL_STENCIL_BACK_REF else GL_STENCIL_REF), cast(*GLint) *face.reference);
    face.value_mask=read_unsigned_state_parameter(cast(GLenum)(ifx back then GL_STENCIL_BACK_VALUE_MASK else GL_STENCIL_VALUE_MASK));
    face.write_mask=read_unsigned_state_parameter(cast(GLenum)(ifx back then GL_STENCIL_BACK_WRITEMASK else GL_STENCIL_WRITEMASK));
    glGetIntegerv(cast(GLenum) (ifx back then GL_STENCIL_BACK_FAIL else GL_STENCIL_FAIL), cast(*GLint) *face.stencil_failure);
    glGetIntegerv(cast(GLenum) (ifx back then GL_STENCIL_BACK_PASS_DEPTH_FAIL else GL_STENCIL_PASS_DEPTH_FAIL), cast(*GLint) *face.depth_failure);
    glGetIntegerv(cast(GLenum) (ifx back then GL_STENCIL_BACK_PASS_DEPTH_PASS else GL_STENCIL_PASS_DEPTH_PASS), cast(*GLint) *face.depth_pass);
}

