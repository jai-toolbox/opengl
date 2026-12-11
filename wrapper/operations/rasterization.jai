gl_enable_line_smoothing :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_enable_line_smoothing(recording);}
            recording=recording.previous;
        }
    }

    glEnable(GL_LINE_SMOOTH);
    gl_state.rasterization.line_smoothing = true;
}

gl_disable_line_smoothing :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_disable_line_smoothing(recording);}
            recording=recording.previous;
        }
    }

    glDisable(GL_LINE_SMOOTH);
    gl_state.rasterization.line_smoothing = false;
}

gl_set_line_smoothing :: (enabled: bool) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_line_smoothing(recording,enabled);}
            recording=recording.previous;
        }
    }

    if enabled gl_enable_line_smoothing(); else gl_disable_line_smoothing();
}

gl_enable_polygon_smoothing :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_enable_polygon_smoothing(recording);}
            recording=recording.previous;
        }
    }

    glEnable(GL_POLYGON_SMOOTH);
    gl_state.rasterization.polygon_smoothing = true;
}

gl_disable_polygon_smoothing :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_disable_polygon_smoothing(recording);}
            recording=recording.previous;
        }
    }

    glDisable(GL_POLYGON_SMOOTH);
    gl_state.rasterization.polygon_smoothing = false;
}

gl_set_polygon_smoothing :: (enabled: bool) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_polygon_smoothing(recording,enabled);}
            recording=recording.previous;
        }
    }

    if enabled gl_enable_polygon_smoothing(); else gl_disable_polygon_smoothing();
}

gl_enable_polygon_offset_point :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_enable_polygon_offset_point(recording);}
            recording=recording.previous;
        }
    }

    glEnable(GL_POLYGON_OFFSET_POINT);
    gl_state.rasterization.polygon_offset_point = true;
}

gl_disable_polygon_offset_point :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_disable_polygon_offset_point(recording);}
            recording=recording.previous;
        }
    }

    glDisable(GL_POLYGON_OFFSET_POINT);
    gl_state.rasterization.polygon_offset_point = false;
}

gl_set_polygon_offset_point :: (enabled: bool) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_polygon_offset_point(recording,enabled);}
            recording=recording.previous;
        }
    }

    if enabled gl_enable_polygon_offset_point(); else gl_disable_polygon_offset_point();
}

gl_enable_polygon_offset_line :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_enable_polygon_offset_line(recording);}
            recording=recording.previous;
        }
    }

    glEnable(GL_POLYGON_OFFSET_LINE);
    gl_state.rasterization.polygon_offset_line = true;
}

gl_disable_polygon_offset_line :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_disable_polygon_offset_line(recording);}
            recording=recording.previous;
        }
    }

    glDisable(GL_POLYGON_OFFSET_LINE);
    gl_state.rasterization.polygon_offset_line = false;
}

gl_set_polygon_offset_line :: (enabled: bool) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_polygon_offset_line(recording,enabled);}
            recording=recording.previous;
        }
    }

    if enabled gl_enable_polygon_offset_line(); else gl_disable_polygon_offset_line();
}

gl_set_point_sprite_origin :: (origin: GL_Point_Sprite_Origin) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_point_sprite_origin(recording,origin);}
            recording=recording.previous;
        }
    }

    glPointParameteri(GL_POINT_SPRITE_COORD_ORIGIN, cast(GLint) origin);
    glGetIntegerv(GL_POINT_SPRITE_COORD_ORIGIN, cast(*GLint) *gl_state.rasterization.point_sprite_origin);
}

gl_set_point_fade_threshold :: (threshold: float32) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_point_fade_threshold(recording,threshold);}
            recording=recording.previous;
        }
    }

    if threshold < 0 return;
    glPointParameterf(GL_POINT_FADE_THRESHOLD_SIZE, threshold);
    gl_state.rasterization.point_fade_threshold = threshold;
}

