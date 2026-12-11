// The sampler's unit belongs to the program, while the texture binding belongs to
// the context. Follow the current uniform so explicit unit reassignment also works.
gl_bind_texture_to_unit_selected_by_sampler_uniform :: (shader_program_handle: GL_Shader_Program_Handle, sampler_uniform_location: GL_Uniform_Location(GL_Texture_Unit),
                               texture_handle: GL_Texture_Handle($Kind)) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_bind_texture_to_unit_selected_by_sampler_uniform(recording,shader_program_handle, sampler_uniform_location, texture_handle);}
            recording=recording.previous;
        }
    }

    if !gl_state || !gl_uniform_location_is_valid(sampler_uniform_location) return;
    if gl_texture_object_generation(texture_handle) == 0 return;
    unit := gl_get_texture_unit_for_sampler_uniform(shader_program_handle, sampler_uniform_location);
    changes:=ifx gl_state.active_texture_unit!=unit then gl_start_state_recording() else null;
    if changes changes.capture_kind=.ACTIVE_TEXTURE_UNIT;
    defer gl_restore_state_changes(changes);
    if gl_state.active_texture_unit != unit && !gl_set_active_texture_unit(unit) return;
    gl_bind_texture_to_binding_target_of_active_texture_unit(Kind, texture_handle);
}

// Keep single-uniform setters usable on their own and inside an already-bound draw.
gl_bind_shader_program_for_scope :: (program: GL_Shader_Program_Handle) #expand {
    changes:=ifx gl_state.bound_shader_program!=program then gl_start_state_recording() else null;
    if changes changes.capture_kind=.SHADER_PROGRAM;
    if gl_state.bound_shader_program != program gl_bind_shader_program(program);
    `defer gl_restore_state_changes(changes);
}

// Start with no attachments and no color read/draw buffers. Attach the images
// needed for rendering afterward. Preserve both previous framebuffer bindings.
gl_create_empty_framebuffer :: () -> GL_Framebuffer_Handle {
    changes:=gl_start_state_recording();
    defer gl_restore_state_changes(changes);
    framebuffer := gl_create_framebuffer();
    if framebuffer == 0 return 0;
    gl_bind_framebuffer_to_binding_target(.FRAMEBUFFER, framebuffer);
    gl_disable_color_output_for_bound_draw_framebuffer();
    gl_disable_color_reads_for_bound_read_framebuffer();
    return framebuffer;
}

GL_Framebuffer_State :: struct {
    draw_framebuffer: GL_Framebuffer_Handle;
    read_framebuffer: GL_Framebuffer_Handle;
    viewport: GL_Viewport_Rectangle;
    draw_buffer: GL_Draw_Buffer;
    read_buffer: GL_Read_Buffer;
}

gl_capture_framebuffer_state :: () -> GL_Framebuffer_State {
    result: GL_Framebuffer_State;
    result.draw_framebuffer = gl_state.draw_framebuffer;
    result.read_framebuffer = gl_state.read_framebuffer;
    result.viewport = gl_state.viewport;
    result.draw_buffer = gl_find_framebuffer_object_state(gl_state.draw_framebuffer).draw_buffers[0];
    result.read_buffer = gl_find_framebuffer_object_state(gl_state.read_framebuffer).read_buffer;
    return result;
}

gl_restore_framebuffer_state :: (state: GL_Framebuffer_State) {
    gl_bind_framebuffer_to_binding_target(.DRAW_FRAMEBUFFER, state.draw_framebuffer);
    gl_set_draw_buffer_for_bound_draw_framebuffer(state.draw_buffer);
    gl_bind_framebuffer_to_binding_target(.READ_FRAMEBUFFER, state.read_framebuffer);
    gl_set_read_buffer_for_bound_read_framebuffer(state.read_buffer);
    gl_set_viewport_rectangle(state.viewport);
}
