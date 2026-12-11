gl_enable_dithering :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_enable_dithering(recording);}
            recording=recording.previous;
        }
    }

    glEnable(GL_DITHER);
    gl_state.color.dithering = true;
}

gl_disable_dithering :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_disable_dithering(recording);}
            recording=recording.previous;
        }
    }

    glDisable(GL_DITHER);
    gl_state.color.dithering = false;
}

gl_set_dithering :: (enabled: bool) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_dithering(recording,enabled);}
            recording=recording.previous;
        }
    }

    if enabled gl_enable_dithering(); else gl_disable_dithering();
}

gl_enable_color_logic_operation :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_enable_color_logic_operation(recording);}
            recording=recording.previous;
        }
    }

    glEnable(GL_COLOR_LOGIC_OP);
    gl_state.color.logic_operation_enabled = true;
}

gl_disable_color_logic_operation :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_disable_color_logic_operation(recording);}
            recording=recording.previous;
        }
    }

    glDisable(GL_COLOR_LOGIC_OP);
    gl_state.color.logic_operation_enabled = false;
}

gl_set_color_logic_operation :: (enabled: bool) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_color_logic_operation(recording,enabled);}
            recording=recording.previous;
        }
    }

    if enabled gl_enable_color_logic_operation(); else gl_disable_color_logic_operation();
}

gl_set_logic_operation :: (operation: GL_Logic_Operation) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_logic_operation(recording,operation);}
            recording=recording.previous;
        }
    }

    glLogicOp(cast(GLenum) operation);
    glGetIntegerv(GL_LOGIC_OP_MODE, cast(*GLint) *gl_state.color.logic_operation);
}

gl_set_read_color_clamping :: (clamping: GL_Read_Color_Clamp) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_read_color_clamping(recording,clamping);}
            recording=recording.previous;
        }
    }

    glClampColor(GL_CLAMP_READ_COLOR, cast(GLenum) clamping);
    glGetIntegerv(GL_CLAMP_READ_COLOR, cast(*GLint) *gl_state.color.read_clamping);
}

