GL_Cull_Face :: enum u32 #specified {
    FRONT :: GL_FRONT;
    BACK :: GL_BACK;
    FRONT_AND_BACK :: GL_FRONT_AND_BACK;
}

GL_Front_Face_Winding :: enum u32 #specified {
    CLOCKWISE :: GL_CW;
    COUNTERCLOCKWISE :: GL_CCW;
}

GL_Depth_Test_State :: struct {
    enabled: bool;
    writes: bool;
    comparison: GL_Depth_Comparison;
    range: [2] float64;
    clear_value: float64;
}

GL_Blending_State :: struct {
    rgb_equation, alpha_equation: GL_Blend_Equation;
    source_rgb_factor, destination_rgb_factor: GL_Blend_Factor;
    source_alpha_factor, destination_alpha_factor: GL_Blend_Factor;
    constant_color: Vector4;
}

GL_Rasterization_State :: struct {
    face_culling: struct {
        enabled: bool;
        face: GL_Cull_Face;
    };
    front_winding: GL_Front_Face_Winding;
    polygon_mode: GL_Polygon_Rasterization_Mode;
    line_width: float32;
    point_size: float32;
    program_point_size: bool;
    polygon_offset_fill: bool;
    polygon_offset_factor, polygon_offset_units: float32;
    rasterizer_discard: bool;
    line_smoothing, polygon_smoothing: bool;
    polygon_offset_point, polygon_offset_line: bool;
    point_sprite_origin: GL_Point_Sprite_Origin;
    point_fade_threshold: float32;
}

GL_Scissor_State :: struct {
    enabled: bool;
    rectangle: GL_Scissor_Rectangle;
}

GL_Color_State :: struct {
    clear_value: Vector4;
    framebuffer_srgb: bool;
    dithering, logic_operation_enabled: bool;
    logic_operation: GL_Logic_Operation;
    read_clamping: GL_Read_Color_Clamp;
}

GL_Draw_Output_State :: struct {
    blending: bool;
    color_writes: [4]bool;
}

gl_set_draw_output_blending :: (index: u32, enabled: bool) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_draw_output_blending(recording,index, enabled);}
            recording=recording.previous;
        }
    }

    if index >= gl_state.draw_outputs.count return;
    if enabled glEnablei(GL_BLEND, index); else glDisablei(GL_BLEND, index);
    gl_state.draw_outputs[index].blending = enabled;
}

gl_enable_draw_output_blending :: (index: u32) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_enable_draw_output_blending(recording,index);}
            recording=recording.previous;
        }
    }
 gl_set_draw_output_blending(index, true); }
gl_disable_draw_output_blending :: (index: u32) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_disable_draw_output_blending(recording,index);}
            recording=recording.previous;
        }
    }
 gl_set_draw_output_blending(index, false); }

gl_set_draw_output_color_writes :: (index: u32, red: bool, green: bool, blue: bool, alpha: bool) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_draw_output_color_writes(recording,index, red, green, blue, alpha);}
            recording=recording.previous;
        }
    }

    if index >= gl_state.draw_outputs.count return;
    glColorMaski(index, red, green, blue, alpha);
    gl_state.draw_outputs[index].color_writes = bool.[red, green, blue, alpha];
}

// Changes remain implicit-current-context operations, matching native OpenGL.
gl_set_cull_face :: (face: GL_Cull_Face) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_cull_face(recording,face);}
            recording=recording.previous;
        }
    }

    glCullFace(cast(GLenum) face);
    glGetIntegerv(GL_CULL_FACE_MODE, cast(*GLint) *gl_state.rasterization.face_culling.face);
}

gl_set_front_face_winding :: (winding: GL_Front_Face_Winding) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_front_face_winding(recording,winding);}
            recording=recording.previous;
        }
    }

    glFrontFace(cast(GLenum) winding);
    glGetIntegerv(GL_FRONT_FACE, cast(*GLint) *gl_state.rasterization.front_winding);
}

gl_set_depth_range :: (near_value: float64, far_value: float64) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_depth_range(recording,near_value, far_value);}
            recording=recording.previous;
        }
    }

    glDepthRange(near_value, far_value);
    // Implementations may store less precision than the double arguments.
    glGetDoublev(GL_DEPTH_RANGE, gl_state.depth_test.range.data);
}

gl_set_depth_buffer_clear_value :: (value: float64) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_depth_buffer_clear_value(recording,value);}
            recording=recording.previous;
        }
    }

    glClearDepth(value);
    glGetDoublev(GL_DEPTH_CLEAR_VALUE, *gl_state.depth_test.clear_value);
}

gl_set_blend_constant_color :: (color: Vector4) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_blend_constant_color(recording,color);}
            recording=recording.previous;
        }
    }

    glBlendColor(color.x, color.y, color.z, color.w);
    glGetFloatv(GL_BLEND_COLOR, *gl_state.blending.constant_color.x);
}

gl_set_point_size :: (size: float32) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_point_size(recording,size);}
            recording=recording.previous;
        }
    }

    if size <= 0 return;
    glPointSize(size);
    gl_state.rasterization.point_size = size;
}

gl_set_polygon_offset :: (factor: float32, units: float32) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_polygon_offset(recording,factor, units);}
            recording=recording.previous;
        }
    }

    glPolygonOffset(factor, units);
    gl_state.rasterization.polygon_offset_factor = factor;
    gl_state.rasterization.polygon_offset_units = units;
}

#scope_module

// Initial registration reads the actual context, including contexts configured
// before Better API was attached. Afterward only our wrappers may mutate state.
initialize_render_state :: (state: *GL_State) {
    state.depth_test.enabled = glIsEnabled(GL_DEPTH_TEST);
    glGetBooleanv(GL_DEPTH_WRITEMASK, *state.depth_test.writes);
    glGetIntegerv(GL_DEPTH_FUNC, cast(*GLint) *state.depth_test.comparison);
    glGetDoublev(GL_DEPTH_RANGE, state.depth_test.range.data);
    glGetDoublev(GL_DEPTH_CLEAR_VALUE, *state.depth_test.clear_value);
    glGetIntegerv(GL_BLEND_EQUATION_RGB, cast(*GLint) *state.blending.rgb_equation);
    glGetIntegerv(GL_BLEND_EQUATION_ALPHA, cast(*GLint) *state.blending.alpha_equation);
    glGetIntegerv(GL_BLEND_SRC_RGB, cast(*GLint) *state.blending.source_rgb_factor);
    glGetIntegerv(GL_BLEND_DST_RGB, cast(*GLint) *state.blending.destination_rgb_factor);
    glGetIntegerv(GL_BLEND_SRC_ALPHA, cast(*GLint) *state.blending.source_alpha_factor);
    glGetIntegerv(GL_BLEND_DST_ALPHA, cast(*GLint) *state.blending.destination_alpha_factor);
    glGetFloatv(GL_BLEND_COLOR, *state.blending.constant_color.x);
    state.rasterization.face_culling.enabled = glIsEnabled(GL_CULL_FACE);
    glGetIntegerv(GL_CULL_FACE_MODE, cast(*GLint) *state.rasterization.face_culling.face);
    glGetIntegerv(GL_FRONT_FACE, cast(*GLint) *state.rasterization.front_winding);
    modes: [2]GLint;
    glGetIntegerv(GL_POLYGON_MODE, modes.data);
    state.rasterization.polygon_mode = cast(GL_Polygon_Rasterization_Mode) modes[0];
    glGetFloatv(GL_LINE_WIDTH, *state.rasterization.line_width);
    glGetFloatv(GL_POINT_SIZE, *state.rasterization.point_size);
    state.rasterization.program_point_size = glIsEnabled(GL_PROGRAM_POINT_SIZE);
    state.rasterization.polygon_offset_fill = glIsEnabled(GL_POLYGON_OFFSET_FILL);
    glGetFloatv(GL_POLYGON_OFFSET_FACTOR, *state.rasterization.polygon_offset_factor);
    glGetFloatv(GL_POLYGON_OFFSET_UNITS, *state.rasterization.polygon_offset_units);
    state.rasterization.rasterizer_discard = glIsEnabled(GL_RASTERIZER_DISCARD);
    state.scissor.enabled = glIsEnabled(GL_SCISSOR_TEST);
    glGetIntegerv(GL_SCISSOR_BOX, *state.scissor.rectangle.x);
    glGetIntegerv(GL_VIEWPORT, *state.viewport.x);
    glGetIntegerv(GL_MAX_VIEWPORT_DIMS, state.maximum_viewport_dimensions.data);
    output_count: GLint;
    glGetIntegerv(GL_MAX_DRAW_BUFFERS, *output_count);
    array_resize(*state.draw_outputs, output_count);
    for *output, index: state.draw_outputs {
        output.blending = glIsEnabledi(GL_BLEND, cast(GLuint) index);
        glGetBooleani_v(GL_COLOR_WRITEMASK, cast(GLuint) index, output.color_writes.data);
    }
    glGetFloatv(GL_COLOR_CLEAR_VALUE, *state.color.clear_value.x);
    state.color.framebuffer_srgb = glIsEnabled(GL_FRAMEBUFFER_SRGB);
    state.seamless_cubemap_sampling = glIsEnabled(GL_TEXTURE_CUBE_MAP_SEAMLESS);
}

initialize_binding_state :: (state: *GL_State) {
    glGetIntegerv(GL_CURRENT_PROGRAM, cast(*GLint) *state.bound_shader_program);
    capture_program_object(state.bound_shader_program);
    glGetIntegerv(GL_VERTEX_ARRAY_BINDING, cast(*GLint) *state.vertex_array);
    glGetIntegerv(GL_ELEMENT_ARRAY_BUFFER_BINDING, cast(*GLint) *state.element_array_buffer);
    array_add(*state.vertex_array_bindings, .{vertex_array=state.vertex_array, element_array_buffer=state.element_array_buffer,
                                           generation=ifx state.vertex_array==0 then cast(u64)0 else next_local_resource_generation()});
    if state.vertex_array != 0 initialize_current_vertex_array(*state.vertex_array_bindings[0]);
    glGetIntegerv(GL_DRAW_FRAMEBUFFER_BINDING, cast(*GLint) *state.draw_framebuffer);
    glGetIntegerv(GL_READ_FRAMEBUFFER_BINDING, cast(*GLint) *state.read_framebuffer);
    glGetIntegerv(GL_RENDERBUFFER_BINDING, cast(*GLint) *state.renderbuffer);
    targets := GLenum.[GL_ARRAY_BUFFER, GL_UNIFORM_BUFFER, GL_PIXEL_PACK_BUFFER, GL_PIXEL_UNPACK_BUFFER,
                       GL_COPY_READ_BUFFER, GL_COPY_WRITE_BUFFER, GL_TRANSFORM_FEEDBACK_BUFFER, GL_TEXTURE_BUFFER];
    queries := GLenum.[GL_ARRAY_BUFFER_BINDING, GL_UNIFORM_BUFFER_BINDING, GL_PIXEL_PACK_BUFFER_BINDING, GL_PIXEL_UNPACK_BUFFER_BINDING,
                       GL_COPY_READ_BUFFER_BINDING, GL_COPY_WRITE_BUFFER_BINDING, GL_TRANSFORM_FEEDBACK_BUFFER_BINDING, GL_TEXTURE_BUFFER_BINDING];
    for target, i: targets {
        buffer: GL_Buffer_Handle;
        glGetIntegerv(queries[i], cast(*GLint) *buffer);
        array_add(*state.buffer_bindings, .{binding_target=target, buffer=buffer});
        capture_bound_buffer_object(target);
        gl_track_buffer_binding(target,buffer);
    }
    if state.vertex_array!=0 {
        capture_bound_buffer_object(GL_ELEMENT_ARRAY_BUFFER);
        gl_track_buffer_binding(GL_ELEMENT_ARRAY_BUFFER,state.element_array_buffer);
    }
    for target, i: GLenum.[GL_UNIFORM_BUFFER, GL_TRANSFORM_FEEDBACK_BUFFER] {
        limit: GLint;
        glGetIntegerv(cast(GLenum) (ifx i==0 then GL_MAX_UNIFORM_BUFFER_BINDINGS else GL_MAX_TRANSFORM_FEEDBACK_SEPARATE_ATTRIBS), *limit);
        for point: 0..limit-1 {
            buffer: GL_Buffer_Handle;
            glGetIntegeri_v(cast(GLenum) (ifx i==0 then GL_UNIFORM_BUFFER_BINDING else GL_TRANSFORM_FEEDBACK_BUFFER_BINDING),
                           cast(GLuint) point, cast(*GLint) *buffer);
            gl_track_indexed_buffer_binding(target, cast(GL_Buffer_Binding_Point) point, buffer);
        }
    }
    for parameter: GLenum.[GL_PACK_ALIGNMENT, GL_PACK_ROW_LENGTH, GL_PACK_SKIP_ROWS, GL_PACK_SKIP_PIXELS, GL_PACK_SWAP_BYTES,
                          GL_PACK_LSB_FIRST, GL_PACK_IMAGE_HEIGHT, GL_PACK_SKIP_IMAGES,
                          GL_UNPACK_ALIGNMENT, GL_UNPACK_ROW_LENGTH, GL_UNPACK_SKIP_ROWS, GL_UNPACK_SKIP_PIXELS,
                          GL_UNPACK_SWAP_BYTES, GL_UNPACK_LSB_FIRST, GL_UNPACK_IMAGE_HEIGHT, GL_UNPACK_SKIP_IMAGES] {
        value: GLint;
        glGetIntegerv(parameter, *value);
        gl_track_integer_pixel_storage_parameter(parameter, value);
    }
    array_resize(*state.sampler_bindings, state.combined_texture_image_unit_count);
    for *sampler, i: state.sampler_bindings {
        glActiveTexture(GL_TEXTURE0 + cast(GLenum) i);
        glGetIntegerv(GL_SAMPLER_BINDING, cast(*GLint) *sampler.sampler);
        capture_sampler_object(sampler.sampler);
        sampler.object_generation=sampler_object_generation(sampler.sampler);
        capture_initial_texture_binding(.TEXTURE_1D, GL_TEXTURE_BINDING_1D, cast(GL_Texture_Unit) i);
        capture_initial_texture_binding(.TEXTURE_2D, GL_TEXTURE_BINDING_2D, cast(GL_Texture_Unit) i);
        capture_initial_texture_binding(.TEXTURE_3D, GL_TEXTURE_BINDING_3D, cast(GL_Texture_Unit) i);
        capture_initial_texture_binding(.TEXTURE_1D_ARRAY, GL_TEXTURE_BINDING_1D_ARRAY, cast(GL_Texture_Unit) i);
        capture_initial_texture_binding(.TEXTURE_2D_ARRAY, GL_TEXTURE_BINDING_2D_ARRAY, cast(GL_Texture_Unit) i);
        capture_initial_texture_binding(.TEXTURE_RECTANGLE, GL_TEXTURE_BINDING_RECTANGLE, cast(GL_Texture_Unit) i);
        capture_initial_texture_binding(.TEXTURE_CUBE_MAP, GL_TEXTURE_BINDING_CUBE_MAP, cast(GL_Texture_Unit) i);
        capture_initial_texture_binding(.TEXTURE_BUFFER, GL_TEXTURE_BINDING_BUFFER, cast(GL_Texture_Unit) i);
        capture_initial_texture_binding(.TEXTURE_2D_MULTISAMPLE, GL_TEXTURE_BINDING_2D_MULTISAMPLE, cast(GL_Texture_Unit) i);
        capture_initial_texture_binding(.TEXTURE_2D_MULTISAMPLE_ARRAY, GL_TEXTURE_BINDING_2D_MULTISAMPLE_ARRAY, cast(GL_Texture_Unit) i);
        if gl_texture_binding_target_supported(.TEXTURE_CUBE_MAP_ARRAY)
            capture_initial_texture_binding(.TEXTURE_CUBE_MAP_ARRAY, GL_TEXTURE_BINDING_CUBE_MAP_ARRAY, cast(GL_Texture_Unit) i);
    }
    glActiveTexture(GL_TEXTURE0 + cast(GLenum) state.active_texture_unit);
    capture_framebuffer_object(state.draw_framebuffer);
    capture_framebuffer_object(state.read_framebuffer);
    capture_renderbuffer_object();
}

capture_initial_texture_binding :: ($Kind: GL_Texture_Binding_Target, query: GLenum, unit: GL_Texture_Unit) {
    texture: GL_Texture_Handle(Kind);
    glGetIntegerv(query, cast(*GLint) *texture.value);
    array_add(gl_texture_binding_registry(Kind, gl_state), .{texture_unit=unit, texture=texture,
                                                           object_generation=gl_texture_object_generation(texture)});
}
