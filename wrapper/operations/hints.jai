gl_set_line_smoothing_hint :: (value: GL_Hint_Value) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_line_smoothing_hint(recording,value);}
            recording=recording.previous;
        }
    }

    glHint(GL_LINE_SMOOTH_HINT, cast(GLenum) value);
    glGetIntegerv(GL_LINE_SMOOTH_HINT, cast(*GLint) *gl_state.hints.line_smoothing);
}

gl_set_polygon_smoothing_hint :: (value: GL_Hint_Value) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_polygon_smoothing_hint(recording,value);}
            recording=recording.previous;
        }
    }

    glHint(GL_POLYGON_SMOOTH_HINT, cast(GLenum) value);
    glGetIntegerv(GL_POLYGON_SMOOTH_HINT, cast(*GLint) *gl_state.hints.polygon_smoothing);
}

gl_set_texture_compression_hint :: (value: GL_Hint_Value) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_texture_compression_hint(recording,value);}
            recording=recording.previous;
        }
    }

    glHint(GL_TEXTURE_COMPRESSION_HINT, cast(GLenum) value);
    glGetIntegerv(GL_TEXTURE_COMPRESSION_HINT, cast(*GLint) *gl_state.hints.texture_compression);
}

gl_set_fragment_shader_derivative_hint :: (value: GL_Hint_Value) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_fragment_shader_derivative_hint(recording,value);}
            recording=recording.previous;
        }
    }

    glHint(GL_FRAGMENT_SHADER_DERIVATIVE_HINT, cast(GLenum) value);
    glGetIntegerv(GL_FRAGMENT_SHADER_DERIVATIVE_HINT, cast(*GLint) *gl_state.hints.fragment_shader_derivative);
}

