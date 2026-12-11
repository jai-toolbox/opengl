GL_Polygon_Rasterization_Mode :: enum u32 #specified {
    FILL  :: GL_FILL;
    LINE  :: GL_LINE;
    POINT :: GL_POINT;
}

GL_Depth_Comparison :: enum u32 #specified {
    NEVER            :: GL_NEVER;
    LESS             :: GL_LESS;
    EQUAL            :: GL_EQUAL;
    LESS_OR_EQUAL    :: GL_LEQUAL;
    GREATER          :: GL_GREATER;
    NOT_EQUAL        :: GL_NOTEQUAL;
    GREATER_OR_EQUAL :: GL_GEQUAL;
    ALWAYS           :: GL_ALWAYS;
}

GL_Scissor_Rectangle :: struct {
    x, y: GLint;
    width, height: GLsizei;
}

// Each equation operates per component. S is the source color and D is the destination color.
// gl_set_blend_equation_factors selects source factor A and destination factor B independently of the equation.
GL_Blend_Equation :: enum u32 #specified {
    // Result = A*S + B*D.
    ADD              :: GL_FUNC_ADD;
    // Result = A*S - B*D.
    SUBTRACT         :: GL_FUNC_SUBTRACT;
    // Result = B*D - A*S.
    REVERSE_SUBTRACT :: GL_FUNC_REVERSE_SUBTRACT;
    // Result = min(S, D). Both factors are ignored.
    MIN              :: GL_MIN;
    // Result = max(S, D). Both factors are ignored.
    MAX              :: GL_MAX;
}

GL_Blend_Factor :: enum u32 #specified {
    ZERO                     :: GL_ZERO;
    ONE                      :: GL_ONE;
    SRC_COLOR                :: GL_SRC_COLOR;
    ONE_MINUS_SRC_COLOR      :: GL_ONE_MINUS_SRC_COLOR;
    DST_COLOR                :: GL_DST_COLOR;
    ONE_MINUS_DST_COLOR      :: GL_ONE_MINUS_DST_COLOR;
    SRC_ALPHA                :: GL_SRC_ALPHA;
    ONE_MINUS_SRC_ALPHA      :: GL_ONE_MINUS_SRC_ALPHA;
    DST_ALPHA                :: GL_DST_ALPHA;
    ONE_MINUS_DST_ALPHA      :: GL_ONE_MINUS_DST_ALPHA;
    CONSTANT_COLOR           :: GL_CONSTANT_COLOR;
    ONE_MINUS_CONSTANT_COLOR :: GL_ONE_MINUS_CONSTANT_COLOR;
    CONSTANT_ALPHA           :: GL_CONSTANT_ALPHA;
    ONE_MINUS_CONSTANT_ALPHA :: GL_ONE_MINUS_CONSTANT_ALPHA;
    SRC_ALPHA_SATURATE       :: GL_SRC_ALPHA_SATURATE;
    SRC1_COLOR               :: GL_SRC1_COLOR;
    ONE_MINUS_SRC1_COLOR     :: GL_ONE_MINUS_SRC1_COLOR;
    SRC1_ALPHA               :: GL_SRC1_ALPHA;
    ONE_MINUS_SRC1_ALPHA     :: GL_ONE_MINUS_SRC1_ALPHA;
}

GL_Viewport_Rectangle :: struct {
    x, y: GLint;
    width, height: GLsizei;
}

// Numbers below identify entries in draw order, starting at 0. An indexed draw
// fetches the vertex named by each index. A nonindexed draw takes consecutive vertices.
GL_Primitive_Topology :: enum u32 #specified {
    // Each entry makes one point, as in (0), (1), (2).
    POINTS                   :: GL_POINTS;
    // Disjoint pairs make separate lines, as in (0,1), (2,3).
    LINES                    :: GL_LINES;
    // The lines share endpoints, as in (0,1), (1,2), (2,3).
    LINE_STRIP               :: GL_LINE_STRIP;
    // Four entries close the loop with (0,1), (1,2), (2,3), (3,0).
    LINE_LOOP                :: GL_LINE_LOOP;
    // Disjoint triples make separate triangles, as in (0,1,2), (3,4,5).
    TRIANGLES                :: GL_TRIANGLES;
    // Each new entry shares the previous edge. Alternating the order gives (0,1,2), (2,1,3), (2,3,4).
    TRIANGLE_STRIP           :: GL_TRIANGLE_STRIP;
    // The triangles share the first entry, as in (0,1,2), (0,2,3), (0,3,4).
    TRIANGLE_FAN             :: GL_TRIANGLE_FAN;
    // In groups of four, draw (1,2) flanked by 0 and 3, then (5,6) flanked by 4 and 7.
    LINES_ADJACENCY          :: GL_LINES_ADJACENCY;
    // Advance one entry per line. Draw (1,2) flanked by 0 and 3, then (2,3) flanked by 1 and 4.
    LINE_STRIP_ADJACENCY     :: GL_LINE_STRIP_ADJACENCY;
    // In each group of six, (0,2,4) is the triangle. Its edges (0,2), (2,4), (4,0) have neighbors 1, 3, 5 respectively.
    TRIANGLES_ADJACENCY      :: GL_TRIANGLES_ADJACENCY;
    // With eight entries the strip has triangles (0,2,4) and (4,2,6). Their shared edge (2,4) sees 6 and 0 across it.
    // The outer neighbors are 1 across (0,2), 3 across (4,0), 5 across (2,6), and 7 across (6,4).
    TRIANGLE_STRIP_ADJACENCY :: GL_TRIANGLE_STRIP_ADJACENCY;
    // GL_PATCH_VERTICES sets the group size. At 3 the patches are (0,1,2), (3,4,5). Tessellation determines the output primitives.
    PATCHES                  :: GL_PATCHES;
}

gl_set_polygon_rasterization_mode :: (mode: GL_Polygon_Rasterization_Mode) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_polygon_rasterization_mode(recording,mode);}
            recording=recording.previous;
        }
    }

    // Core OpenGL requires GL_FRONT_AND_BACK for glPolygonMode, so both face orientations share one mode.
    glPolygonMode(GL_FRONT_AND_BACK, cast(GLenum) mode);
    values: [2]GLint;
    glGetIntegerv(GL_POLYGON_MODE, values.data);
    gl_state.rasterization.polygon_mode = cast(GL_Polygon_Rasterization_Mode) values[0];
}



enable_wireframe_mode :: () { gl_set_polygon_rasterization_mode(.LINE); }

disable_wireframe_mode :: () { gl_set_polygon_rasterization_mode(.FILL); }

gl_set_depth_writes :: (enabled: bool) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_depth_writes(recording,enabled);}
            recording=recording.previous;
        }
    }

    glDepthMask(enabled);
    gl_state.depth_test.writes = enabled;
}

gl_enable_depth_writes :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_enable_depth_writes(recording);}
            recording=recording.previous;
        }
    }
 gl_set_depth_writes(true); }
gl_disable_depth_writes :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_disable_depth_writes(recording);}
            recording=recording.previous;
        }
    }
 gl_set_depth_writes(false); }

// These queries name the state being inspected; they do not change it.












gl_set_depth_test_pass_condition :: (condition: GL_Depth_Comparison) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_depth_test_pass_condition(recording,condition);}
            recording=recording.previous;
        }
    }

    glDepthFunc(cast(GLenum) condition);
    glGetIntegerv(GL_DEPTH_FUNC, cast(*GLint) *gl_state.depth_test.comparison);
}



gl_set_color_writes :: (
    red: GLboolean,
    green: GLboolean,
    blue: GLboolean,
    alpha: GLboolean,
) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_color_writes(recording,red, green, blue, alpha);}
            recording=recording.previous;
        }
    }

    glColorMask(red, green, blue, alpha);
    for *output: gl_state.draw_outputs output.color_writes = bool.[red, green, blue, alpha];
}

gl_set_line_width :: (width: GLfloat) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_line_width(recording,width);}
            recording=recording.previous;
        }
    }

    if width <= 0 return;
    glLineWidth(width);
    gl_state.rasterization.line_width = width;
}

gl_discard_fragments_that_fail_depth_test :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_discard_fragments_that_fail_depth_test(recording);}
            recording=recording.previous;
        }
    }

    glEnable(GL_DEPTH_TEST);
    gl_state.depth_test.enabled = true;
}

// Bypass the depth comparison and depth-buffer writes. Other fragment tests still apply in either mode.
gl_keep_fragments_that_fail_depth_test :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_keep_fragments_that_fail_depth_test(recording);}
            recording=recording.previous;
        }
    }

    glDisable(GL_DEPTH_TEST);
    gl_state.depth_test.enabled = false;
}

gl_enable_blending :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_enable_blending(recording);}
            recording=recording.previous;
        }
    }

    glEnable(GL_BLEND);
    for *output: gl_state.draw_outputs output.blending = true;
}

gl_disable_blending :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_disable_blending(recording);}
            recording=recording.previous;
        }
    }

    glDisable(GL_BLEND);
    for *output: gl_state.draw_outputs output.blending = false;
}

gl_enable_framebuffer_srgb :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_enable_framebuffer_srgb(recording);}
            recording=recording.previous;
        }
    }

    glEnable(GL_FRAMEBUFFER_SRGB);
    gl_state.color.framebuffer_srgb = true;
}

gl_disable_framebuffer_srgb :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_disable_framebuffer_srgb(recording);}
            recording=recording.previous;
        }
    }

    glDisable(GL_FRAMEBUFFER_SRGB);
    gl_state.color.framebuffer_srgb = false;
}

gl_enable_seamless_cubemap_sampling :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_enable_seamless_cubemap_sampling(recording);}
            recording=recording.previous;
        }
    }

    glEnable(GL_TEXTURE_CUBE_MAP_SEAMLESS);
    gl_state.seamless_cubemap_sampling = true;
}

gl_disable_seamless_cubemap_sampling :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_disable_seamless_cubemap_sampling(recording);}
            recording=recording.previous;
        }
    }

    glDisable(GL_TEXTURE_CUBE_MAP_SEAMLESS);
    gl_state.seamless_cubemap_sampling = false;
}

gl_enable_program_point_size :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_enable_program_point_size(recording);}
            recording=recording.previous;
        }
    }

    glEnable(GL_PROGRAM_POINT_SIZE);
    gl_state.rasterization.program_point_size = true;
}

gl_disable_program_point_size :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_disable_program_point_size(recording);}
            recording=recording.previous;
        }
    }

    glDisable(GL_PROGRAM_POINT_SIZE);
    gl_state.rasterization.program_point_size = false;
}

gl_enable_face_culling :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_enable_face_culling(recording);}
            recording=recording.previous;
        }
    }

    glEnable(GL_CULL_FACE);
    gl_state.rasterization.face_culling.enabled = true;
}

gl_disable_face_culling :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_disable_face_culling(recording);}
            recording=recording.previous;
        }
    }

    glDisable(GL_CULL_FACE);
    gl_state.rasterization.face_culling.enabled = false;
}

gl_enable_scissor_test :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_enable_scissor_test(recording);}
            recording=recording.previous;
        }
    }

    glEnable(GL_SCISSOR_TEST);
    gl_state.scissor.enabled = true;
}

gl_disable_scissor_test :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_disable_scissor_test(recording);}
            recording=recording.previous;
        }
    }

    glDisable(GL_SCISSOR_TEST);
    gl_state.scissor.enabled = false;
}

gl_set_scissor_rectangle :: (x: GLint, y: GLint, width: GLsizei, height: GLsizei) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_scissor_rectangle(recording,x, y, width, height);}
            recording=recording.previous;
        }
    }

    if width < 0 || height < 0 return;
    glScissor(x, y, width, height);
    glGetIntegerv(GL_SCISSOR_BOX, *gl_state.scissor.rectangle.x);
}



gl_set_scissor_rectangle :: (box: GL_Scissor_Rectangle) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_scissor_rectangle(recording,box);}
            recording=recording.previous;
        }
    }

    gl_set_scissor_rectangle(box.x, box.y, box.width, box.height);
}

gl_clear_unsigned_integer_color_buffer :: (buffer_index: GLint, values: *GLuint) {
    glClearBufferuiv(GL_COLOR, buffer_index, values);
}

gl_clear_depth_buffer_to_value :: (depth: GLfloat) {
    glClearBufferfv(GL_DEPTH, 0, *depth);
}





gl_set_blend_equation :: (equation: GL_Blend_Equation) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_blend_equation(recording,equation);}
            recording=recording.previous;
        }
    }

    glBlendEquation(cast(GLenum) equation);
    capture_blend_equations();
}

gl_set_separate_blend_equation :: (
    rgb: GL_Blend_Equation,
    alpha: GL_Blend_Equation,
) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_separate_blend_equation(recording,rgb, alpha);}
            recording=recording.previous;
        }
    }

    glBlendEquationSeparate(cast(GLenum) rgb, cast(GLenum) alpha);
    capture_blend_equations();
}

gl_clear_color_buffer :: () { glClear(GL_COLOR_BUFFER_BIT); }









gl_set_blend_equation_factors :: (
    source_factor: GL_Blend_Factor,
    destination_factor: GL_Blend_Factor,
) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_blend_equation_factors(recording,source_factor, destination_factor);}
            recording=recording.previous;
        }
    }

    glBlendFunc(cast(GLenum) source_factor, cast(GLenum) destination_factor);
    capture_blend_factors();
}

gl_set_separate_blend_equation_factors :: (
    source_rgb_factor: GL_Blend_Factor,
    destination_rgb_factor: GL_Blend_Factor,
    source_alpha_factor: GL_Blend_Factor,
    destination_alpha_factor: GL_Blend_Factor,
) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_separate_blend_equation_factors(recording,source_rgb_factor, destination_rgb_factor, source_alpha_factor, destination_alpha_factor);}
            recording=recording.previous;
        }
    }

    glBlendFuncSeparate(
        cast(GLenum) source_rgb_factor,
        cast(GLenum) destination_rgb_factor,
        cast(GLenum) source_alpha_factor,
        cast(GLenum) destination_alpha_factor,
    );
    capture_blend_factors();
}

gl_clear_depth_buffer :: () { glClear(GL_DEPTH_BUFFER_BIT); }



gl_set_viewport_rectangle :: (viewport: GL_Viewport_Rectangle) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_viewport_rectangle(recording,viewport);}
            recording=recording.previous;
        }
    }

    gl_set_viewport_rectangle(viewport.x, viewport.y, viewport.width, viewport.height);
}

gl_set_viewport_rectangle :: (
    x: GLint,
    y: GLint,
    width: GLsizei,
    height: GLsizei,
) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_viewport_rectangle(recording,x, y, width, height);}
            recording=recording.previous;
        }
    }

    if width < 0 || height < 0 return;
    glViewport(x, y, width, height);
    glGetIntegerv(GL_VIEWPORT, *gl_state.viewport.x);
}

gl_set_color_buffer_clear_value :: (
    red: GLfloat,
    green: GLfloat,
    blue: GLfloat,
    alpha: GLfloat,
) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_color_buffer_clear_value(recording,red, green, blue, alpha);}
            recording=recording.previous;
        }
    }

    glClearColor(red, green, blue, alpha);
    glGetFloatv(GL_COLOR_CLEAR_VALUE, *gl_state.color.clear_value.x);
}

gl_clear_color_and_depth_buffers :: () {
    glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);
}

gl_draw_vertices_from_bound_vertex_array :: (
    primitive_mode: GL_Primitive_Topology,
    first_vertex: GLint,
    vertex_count: GLsizei,
) {
    if !gl_bind_program_uniform_storage(gl_state.bound_shader_program) return;
    record_current_attributes_before_draw();
    glDrawArrays(cast(GLenum) primitive_mode, first_vertex, vertex_count);
    invalidate_drawn_vertex_values();
}

gl_draw_indexed_vertices_from_bound_vertex_array :: (
    primitive_mode: GL_Primitive_Topology,
    index_count: GLsizei,
    index_type: GLenum,
    indices: *void,
) {
    if !gl_bind_program_uniform_storage(gl_state.bound_shader_program) return;
    record_current_attributes_before_draw();
    glDrawElements(cast(GLenum) primitive_mode, index_count, index_type, indices);
    invalidate_drawn_vertex_values();
}

gl_draw_indexed_vertex_batches_from_bound_vertex_array :: (
    primitive_mode:GL_Primitive_Topology,index_counts:*GLsizei,index_type:GLenum,index_offsets:**void,draw_count:GLsizei,
) {
    if !gl_bind_program_uniform_storage(gl_state.bound_shader_program) return;
    record_current_attributes_before_draw();
    glMultiDrawElements(cast(GLenum)primitive_mode,index_counts,index_type,index_offsets,draw_count);
    invalidate_drawn_vertex_values();
}

gl_enable_polygon_offset_fill :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_enable_polygon_offset_fill(recording);}
            recording=recording.previous;
        }
    }

    glEnable(GL_POLYGON_OFFSET_FILL);
    gl_state.rasterization.polygon_offset_fill = true;
}
gl_disable_polygon_offset_fill :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_disable_polygon_offset_fill(recording);}
            recording=recording.previous;
        }
    }

    glDisable(GL_POLYGON_OFFSET_FILL);
    gl_state.rasterization.polygon_offset_fill = false;
}

gl_enable_rasterizer_discard :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_enable_rasterizer_discard(recording);}
            recording=recording.previous;
        }
    }

    glEnable(GL_RASTERIZER_DISCARD);
    gl_state.rasterization.rasterizer_discard = true;
}
gl_disable_rasterizer_discard :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_disable_rasterizer_discard(recording);}
            recording=recording.previous;
        }
    }

    glDisable(GL_RASTERIZER_DISCARD);
    gl_state.rasterization.rasterizer_discard = false;
}

// Boolean forms let callers restore a saved state directly with defer.
gl_set_depth_test :: (enabled: bool) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_depth_test(recording,enabled);}
            recording=recording.previous;
        }
    }

    if enabled gl_discard_fragments_that_fail_depth_test(); else gl_keep_fragments_that_fail_depth_test();
}
gl_set_blending :: (enabled: bool) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_blending(recording,enabled);}
            recording=recording.previous;
        }
    }

    if enabled gl_enable_blending(); else gl_disable_blending();
}
gl_set_face_culling :: (enabled: bool) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_face_culling(recording,enabled);}
            recording=recording.previous;
        }
    }

    if enabled gl_enable_face_culling(); else gl_disable_face_culling();
}
gl_set_scissor_test :: (enabled: bool) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_scissor_test(recording,enabled);}
            recording=recording.previous;
        }
    }

    if enabled gl_enable_scissor_test(); else gl_disable_scissor_test();
}
gl_set_program_point_size :: (enabled: bool) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_program_point_size(recording,enabled);}
            recording=recording.previous;
        }
    }

    if enabled gl_enable_program_point_size(); else gl_disable_program_point_size();
}
gl_set_framebuffer_srgb :: (enabled: bool) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_framebuffer_srgb(recording,enabled);}
            recording=recording.previous;
        }
    }

    if enabled gl_enable_framebuffer_srgb(); else gl_disable_framebuffer_srgb();
}
gl_set_seamless_cubemap_sampling :: (enabled: bool) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_seamless_cubemap_sampling(recording,enabled);}
            recording=recording.previous;
        }
    }

    if enabled gl_enable_seamless_cubemap_sampling(); else gl_disable_seamless_cubemap_sampling();
}
gl_set_polygon_offset_fill :: (enabled: bool) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_polygon_offset_fill(recording,enabled);}
            recording=recording.previous;
        }
    }

    if enabled gl_enable_polygon_offset_fill(); else gl_disable_polygon_offset_fill();
}
gl_set_rasterizer_discard :: (enabled: bool) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_rasterizer_discard(recording,enabled);}
            recording=recording.previous;
        }
    }

    if enabled gl_enable_rasterizer_discard(); else gl_disable_rasterizer_discard();
}

// Wait for all previously submitted commands to complete.
gl_finish_commands :: () {
    glFinish();
}

#scope_module

capture_blend_equations :: () {
    glGetIntegerv(GL_BLEND_EQUATION_RGB, cast(*GLint) *gl_state.blending.rgb_equation);
    glGetIntegerv(GL_BLEND_EQUATION_ALPHA, cast(*GLint) *gl_state.blending.alpha_equation);
}

capture_blend_factors :: () {
    glGetIntegerv(GL_BLEND_SRC_RGB, cast(*GLint) *gl_state.blending.source_rgb_factor);
    glGetIntegerv(GL_BLEND_DST_RGB, cast(*GLint) *gl_state.blending.destination_rgb_factor);
    glGetIntegerv(GL_BLEND_SRC_ALPHA, cast(*GLint) *gl_state.blending.source_alpha_factor);
    glGetIntegerv(GL_BLEND_DST_ALPHA, cast(*GLint) *gl_state.blending.destination_alpha_factor);
}
