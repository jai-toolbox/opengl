gl_enable_primitive_restart :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_enable_primitive_restart(recording);}
            recording=recording.previous;
        }
    }

    glEnable(GL_PRIMITIVE_RESTART);
    gl_state.vertex_processing.primitive_restart = true;
}

gl_disable_primitive_restart :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_disable_primitive_restart(recording);}
            recording=recording.previous;
        }
    }

    glDisable(GL_PRIMITIVE_RESTART);
    gl_state.vertex_processing.primitive_restart = false;
}

gl_set_primitive_restart :: (enabled: bool) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_primitive_restart(recording,enabled);}
            recording=recording.previous;
        }
    }

    if enabled gl_enable_primitive_restart(); else gl_disable_primitive_restart();
}

gl_set_primitive_restart_index :: (index: u32) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_primitive_restart_index(recording,index);}
            recording=recording.previous;
        }
    }

    glPrimitiveRestartIndex(index);
    gl_state.vertex_processing.restart_index = index;
}

gl_set_provoking_vertex :: (vertex: GL_Provoking_Vertex) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_provoking_vertex(recording,vertex);}
            recording=recording.previous;
        }
    }

    glProvokingVertex(cast(GLenum) vertex);
    glGetIntegerv(GL_PROVOKING_VERTEX, cast(*GLint) *gl_state.vertex_processing.provoking_vertex);
}

