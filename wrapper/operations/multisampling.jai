gl_enable_multisampling :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_enable_multisampling(recording);}
            recording=recording.previous;
        }
    }

    glEnable(GL_MULTISAMPLE);
    gl_state.multisampling.enabled = true;
}

gl_disable_multisampling :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_disable_multisampling(recording);}
            recording=recording.previous;
        }
    }

    glDisable(GL_MULTISAMPLE);
    gl_state.multisampling.enabled = false;
}

gl_set_multisampling :: (enabled: bool) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_multisampling(recording,enabled);}
            recording=recording.previous;
        }
    }

    if enabled gl_enable_multisampling(); else gl_disable_multisampling();
}

gl_enable_sample_alpha_to_coverage :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_enable_sample_alpha_to_coverage(recording);}
            recording=recording.previous;
        }
    }

    glEnable(GL_SAMPLE_ALPHA_TO_COVERAGE);
    gl_state.multisampling.alpha_to_coverage = true;
}

gl_disable_sample_alpha_to_coverage :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_disable_sample_alpha_to_coverage(recording);}
            recording=recording.previous;
        }
    }

    glDisable(GL_SAMPLE_ALPHA_TO_COVERAGE);
    gl_state.multisampling.alpha_to_coverage = false;
}

gl_set_sample_alpha_to_coverage :: (enabled: bool) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_sample_alpha_to_coverage(recording,enabled);}
            recording=recording.previous;
        }
    }

    if enabled gl_enable_sample_alpha_to_coverage(); else gl_disable_sample_alpha_to_coverage();
}

gl_enable_sample_alpha_to_one :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_enable_sample_alpha_to_one(recording);}
            recording=recording.previous;
        }
    }

    glEnable(GL_SAMPLE_ALPHA_TO_ONE);
    gl_state.multisampling.alpha_to_one = true;
}

gl_disable_sample_alpha_to_one :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_disable_sample_alpha_to_one(recording);}
            recording=recording.previous;
        }
    }

    glDisable(GL_SAMPLE_ALPHA_TO_ONE);
    gl_state.multisampling.alpha_to_one = false;
}

gl_set_sample_alpha_to_one :: (enabled: bool) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_sample_alpha_to_one(recording,enabled);}
            recording=recording.previous;
        }
    }

    if enabled gl_enable_sample_alpha_to_one(); else gl_disable_sample_alpha_to_one();
}

gl_enable_sample_coverage :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_enable_sample_coverage(recording);}
            recording=recording.previous;
        }
    }

    glEnable(GL_SAMPLE_COVERAGE);
    gl_state.multisampling.coverage_enabled = true;
}

gl_disable_sample_coverage :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_disable_sample_coverage(recording);}
            recording=recording.previous;
        }
    }

    glDisable(GL_SAMPLE_COVERAGE);
    gl_state.multisampling.coverage_enabled = false;
}

gl_set_sample_coverage :: (enabled: bool) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_sample_coverage(recording,enabled);}
            recording=recording.previous;
        }
    }

    if enabled gl_enable_sample_coverage(); else gl_disable_sample_coverage();
}

gl_enable_sample_mask :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_enable_sample_mask(recording);}
            recording=recording.previous;
        }
    }

    glEnable(GL_SAMPLE_MASK);
    gl_state.multisampling.mask_enabled = true;
}

gl_disable_sample_mask :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_disable_sample_mask(recording);}
            recording=recording.previous;
        }
    }

    glDisable(GL_SAMPLE_MASK);
    gl_state.multisampling.mask_enabled = false;
}

gl_set_sample_mask :: (enabled: bool) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_sample_mask(recording,enabled);}
            recording=recording.previous;
        }
    }

    if enabled gl_enable_sample_mask(); else gl_disable_sample_mask();
}

gl_set_sample_coverage_value :: (value: float32, inverted: bool) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_sample_coverage_value(recording,value, inverted);}
            recording=recording.previous;
        }
    }

    glSampleCoverage(value, inverted);
    gl_state.multisampling.coverage_value = clamp(value, 0.0, 1.0);
    gl_state.multisampling.coverage_inverted = inverted;
}

gl_set_sample_mask_word :: (index: u32, mask: u32) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_sample_mask_word(recording,index, mask);}
            recording=recording.previous;
        }
    }

    if index >= gl_state.multisampling.mask_words.count return;
    glSampleMaski(index, mask);
    gl_state.multisampling.mask_words[index] = mask;
}

