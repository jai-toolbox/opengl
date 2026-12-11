gl_enable_depth_clamp :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_enable_depth_clamp(recording);}
            recording=recording.previous;
        }
    }

    glEnable(GL_DEPTH_CLAMP);
    gl_state.clipping.depth_clamp = true;
}

gl_disable_depth_clamp :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_disable_depth_clamp(recording);}
            recording=recording.previous;
        }
    }

    glDisable(GL_DEPTH_CLAMP);
    gl_state.clipping.depth_clamp = false;
}

gl_set_depth_clamp :: (enabled: bool) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_depth_clamp(recording,enabled);}
            recording=recording.previous;
        }
    }

    if enabled gl_enable_depth_clamp(); else gl_disable_depth_clamp();
}

gl_set_clip_distance :: (index: u32, enabled: bool) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_clip_distance(recording,index, enabled);}
            recording=recording.previous;
        }
    }

    if index >= gl_state.clipping.clip_distances.count return;
    if enabled glEnable(GL_CLIP_DISTANCE0 + index); else glDisable(GL_CLIP_DISTANCE0 + index);
    gl_state.clipping.clip_distances[index] = enabled;
}

gl_enable_clip_distance :: (index: u32) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_enable_clip_distance(recording,index);}
            recording=recording.previous;
        }
    }
 gl_set_clip_distance(index, true); }

gl_disable_clip_distance :: (index: u32) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_disable_clip_distance(recording,index);}
            recording=recording.previous;
        }
    }
 gl_set_clip_distance(index, false); }

