#scope_module

initialize_core33_state :: (state: *GL_State) {
    state.stencil.enabled = glIsEnabled(GL_STENCIL_TEST);
    state.clipping.depth_clamp = glIsEnabled(GL_DEPTH_CLAMP);
    state.rasterization.line_smoothing = glIsEnabled(GL_LINE_SMOOTH);
    state.rasterization.polygon_smoothing = glIsEnabled(GL_POLYGON_SMOOTH);
    state.rasterization.polygon_offset_point = glIsEnabled(GL_POLYGON_OFFSET_POINT);
    state.rasterization.polygon_offset_line = glIsEnabled(GL_POLYGON_OFFSET_LINE);
    state.color.dithering = glIsEnabled(GL_DITHER);
    state.color.logic_operation_enabled = glIsEnabled(GL_COLOR_LOGIC_OP);
    state.multisampling.enabled = glIsEnabled(GL_MULTISAMPLE);
    state.multisampling.alpha_to_coverage = glIsEnabled(GL_SAMPLE_ALPHA_TO_COVERAGE);
    state.multisampling.alpha_to_one = glIsEnabled(GL_SAMPLE_ALPHA_TO_ONE);
    state.multisampling.coverage_enabled = glIsEnabled(GL_SAMPLE_COVERAGE);
    state.multisampling.mask_enabled = glIsEnabled(GL_SAMPLE_MASK);
    state.vertex_processing.primitive_restart = glIsEnabled(GL_PRIMITIVE_RESTART);
    glGetIntegerv(GL_PRIMITIVE_RESTART_INDEX, cast(*GLint) *state.vertex_processing.restart_index);
    glGetIntegerv(GL_PROVOKING_VERTEX, cast(*GLint) *state.vertex_processing.provoking_vertex);
    glGetIntegerv(GL_LOGIC_OP_MODE, cast(*GLint) *state.color.logic_operation);
    glGetIntegerv(GL_CLAMP_READ_COLOR, cast(*GLint) *state.color.read_clamping);
    glGetIntegerv(GL_POINT_SPRITE_COORD_ORIGIN, cast(*GLint) *state.rasterization.point_sprite_origin);
    glGetFloatv(GL_POINT_FADE_THRESHOLD_SIZE, cast(*GLfloat) *state.rasterization.point_fade_threshold);
    glGetIntegerv(GL_STENCIL_CLEAR_VALUE, cast(*GLint) *state.stencil.clear_value);
    glGetFloatv(GL_SAMPLE_COVERAGE_VALUE, cast(*GLfloat) *state.multisampling.coverage_value);
    glGetBooleanv(GL_SAMPLE_COVERAGE_INVERT, cast(*GLboolean) *state.multisampling.coverage_inverted);
    glGetIntegerv(GL_LINE_SMOOTH_HINT, cast(*GLint) *state.hints.line_smoothing);
    glGetIntegerv(GL_POLYGON_SMOOTH_HINT, cast(*GLint) *state.hints.polygon_smoothing);
    glGetIntegerv(GL_TEXTURE_COMPRESSION_HINT, cast(*GLint) *state.hints.texture_compression);
    glGetIntegerv(GL_FRAGMENT_SHADER_DERIVATIVE_HINT, cast(*GLint) *state.hints.fragment_shader_derivative);
    glGetIntegerv(GL_STENCIL_FUNC, cast(*GLint) *state.stencil.front.comparison);
    glGetIntegerv(GL_STENCIL_REF, cast(*GLint) *state.stencil.front.reference);
    state.stencil.front.value_mask=read_unsigned_state_parameter(GL_STENCIL_VALUE_MASK);
    state.stencil.front.write_mask=read_unsigned_state_parameter(GL_STENCIL_WRITEMASK);
    glGetIntegerv(GL_STENCIL_FAIL, cast(*GLint) *state.stencil.front.stencil_failure);
    glGetIntegerv(GL_STENCIL_PASS_DEPTH_FAIL, cast(*GLint) *state.stencil.front.depth_failure);
    glGetIntegerv(GL_STENCIL_PASS_DEPTH_PASS, cast(*GLint) *state.stencil.front.depth_pass);
    glGetIntegerv(GL_STENCIL_BACK_FUNC, cast(*GLint) *state.stencil.back.comparison);
    glGetIntegerv(GL_STENCIL_BACK_REF, cast(*GLint) *state.stencil.back.reference);
    state.stencil.back.value_mask=read_unsigned_state_parameter(GL_STENCIL_BACK_VALUE_MASK);
    state.stencil.back.write_mask=read_unsigned_state_parameter(GL_STENCIL_BACK_WRITEMASK);
    glGetIntegerv(GL_STENCIL_BACK_FAIL, cast(*GLint) *state.stencil.back.stencil_failure);
    glGetIntegerv(GL_STENCIL_BACK_PASS_DEPTH_FAIL, cast(*GLint) *state.stencil.back.depth_failure);
    glGetIntegerv(GL_STENCIL_BACK_PASS_DEPTH_PASS, cast(*GLint) *state.stencil.back.depth_pass);
    clip_count, mask_count: GLint;
    glGetIntegerv(GL_MAX_CLIP_DISTANCES, *clip_count);
    glGetIntegerv(GL_MAX_SAMPLE_MASK_WORDS, *mask_count);
    array_resize(*state.clipping.clip_distances, clip_count);
    for *enabled, index: state.clipping.clip_distances enabled.* = glIsEnabled(GL_CLIP_DISTANCE0 + cast(GLenum) index);
    array_resize(*state.multisampling.mask_words, mask_count);
    for *mask, index: state.multisampling.mask_words glGetIntegeri_v(GL_SAMPLE_MASK_VALUE, cast(GLuint) index, cast(*GLint) mask);
}

