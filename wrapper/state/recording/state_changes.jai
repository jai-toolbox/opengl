// Storage for an ambient, current-context recording token. Obtain it with
// gl_start_state_recording() and defer gl_restore_state_changes(token).
// Ordinary Better API mutations capture first originals automatically. Tokens
// and saved entries use temp and must finish before temporary storage resets.
// Resource lifetimes and GPU data are never undone.
GL_Recorded_State_Value :: struct(Value:Type) {
    original: Value;
    recorded: bool;
}

GL_Indexed_State_Change :: struct(Value:Type) {
    index: u32;
    value: GL_Recorded_State_Value(Value);
}

GL_Draw_Output_Changes :: struct {
    index: u32;
    blending: GL_Recorded_State_Value(bool);
    color_writes: GL_Recorded_State_Value([4]bool);
}

GL_Pixel_Storage_Change :: struct {
    parameter_name: GLenum;
    original: GLint;
}

GL_DepthTest_Changes :: struct {
    recorded:bool;
    enabled: GL_Recorded_State_Value(bool);
    writes: GL_Recorded_State_Value(bool);
    comparison: GL_Recorded_State_Value(GL_Depth_Comparison);
    range: GL_Recorded_State_Value([2]float64);
    clear_value: GL_Recorded_State_Value(float64);
}

GL_Blending_Changes :: struct {
    recorded:bool;
    rgb_equation: GL_Recorded_State_Value(GL_Blend_Equation);
    alpha_equation: GL_Recorded_State_Value(GL_Blend_Equation);
    source_rgb_factor: GL_Recorded_State_Value(GL_Blend_Factor);
    destination_rgb_factor: GL_Recorded_State_Value(GL_Blend_Factor);
    source_alpha_factor: GL_Recorded_State_Value(GL_Blend_Factor);
    destination_alpha_factor: GL_Recorded_State_Value(GL_Blend_Factor);
    constant_color: GL_Recorded_State_Value(Vector4);
}

GL_Rasterization_FaceCulling_Changes :: struct {
    recorded:bool;
    enabled: GL_Recorded_State_Value(bool);
    face: GL_Recorded_State_Value(GL_Cull_Face);
}

GL_Rasterization_Changes :: struct {
    recorded:bool;
    face_culling: GL_Rasterization_FaceCulling_Changes;
    front_winding: GL_Recorded_State_Value(GL_Front_Face_Winding);
    polygon_mode: GL_Recorded_State_Value(GL_Polygon_Rasterization_Mode);
    line_width: GL_Recorded_State_Value(float32);
    point_size: GL_Recorded_State_Value(float32);
    program_point_size: GL_Recorded_State_Value(bool);
    polygon_offset_fill: GL_Recorded_State_Value(bool);
    polygon_offset_factor: GL_Recorded_State_Value(float32);
    polygon_offset_units: GL_Recorded_State_Value(float32);
    rasterizer_discard: GL_Recorded_State_Value(bool);
    line_smoothing: GL_Recorded_State_Value(bool);
    polygon_smoothing: GL_Recorded_State_Value(bool);
    polygon_offset_point: GL_Recorded_State_Value(bool);
    polygon_offset_line: GL_Recorded_State_Value(bool);
    point_sprite_origin: GL_Recorded_State_Value(GL_Point_Sprite_Origin);
    point_fade_threshold: GL_Recorded_State_Value(float32);
}

GL_Scissor_Changes :: struct {
    recorded:bool;
    enabled: GL_Recorded_State_Value(bool);
    rectangle: GL_Recorded_State_Value(GL_Scissor_Rectangle);
}

GL_Color_Changes :: struct {
    recorded:bool;
    clear_value: GL_Recorded_State_Value(Vector4);
    framebuffer_srgb: GL_Recorded_State_Value(bool);
    dithering: GL_Recorded_State_Value(bool);
    logic_operation_enabled: GL_Recorded_State_Value(bool);
    logic_operation: GL_Recorded_State_Value(GL_Logic_Operation);
    read_clamping: GL_Recorded_State_Value(GL_Read_Color_Clamp);
}

GL_Stencil_Front_Changes :: struct {
    recorded:bool;
    comparison: GL_Recorded_State_Value(GL_Depth_Comparison);
    reference: GL_Recorded_State_Value(s32);
    value_mask: GL_Recorded_State_Value(u32);
    write_mask: GL_Recorded_State_Value(u32);
    stencil_failure: GL_Recorded_State_Value(GL_Stencil_Operation);
    depth_failure: GL_Recorded_State_Value(GL_Stencil_Operation);
    depth_pass: GL_Recorded_State_Value(GL_Stencil_Operation);
}

GL_Stencil_Back_Changes :: struct {
    recorded:bool;
    comparison: GL_Recorded_State_Value(GL_Depth_Comparison);
    reference: GL_Recorded_State_Value(s32);
    value_mask: GL_Recorded_State_Value(u32);
    write_mask: GL_Recorded_State_Value(u32);
    stencil_failure: GL_Recorded_State_Value(GL_Stencil_Operation);
    depth_failure: GL_Recorded_State_Value(GL_Stencil_Operation);
    depth_pass: GL_Recorded_State_Value(GL_Stencil_Operation);
}

GL_Stencil_Changes :: struct {
    recorded:bool;
    enabled: GL_Recorded_State_Value(bool);
    front: GL_Stencil_Front_Changes;
    back: GL_Stencil_Back_Changes;
    clear_value: GL_Recorded_State_Value(s32);
}

GL_Multisampling_Changes :: struct {
    recorded:bool;
    enabled: GL_Recorded_State_Value(bool);
    alpha_to_coverage: GL_Recorded_State_Value(bool);
    alpha_to_one: GL_Recorded_State_Value(bool);
    coverage_enabled: GL_Recorded_State_Value(bool);
    coverage_value: GL_Recorded_State_Value(float32);
    coverage_inverted: GL_Recorded_State_Value(bool);
    mask_enabled: GL_Recorded_State_Value(bool);
    mask_words: [..]GL_Indexed_State_Change(u32);
}

GL_Hints_Changes :: struct {
    recorded:bool;
    line_smoothing: GL_Recorded_State_Value(GL_Hint_Value);
    polygon_smoothing: GL_Recorded_State_Value(GL_Hint_Value);
    texture_compression: GL_Recorded_State_Value(GL_Hint_Value);
    fragment_shader_derivative: GL_Recorded_State_Value(GL_Hint_Value);
}

GL_Clipping_Changes :: struct {
    recorded:bool;
    depth_clamp: GL_Recorded_State_Value(bool);
    clip_distances: [..]GL_Indexed_State_Change(bool);
}

GL_VertexProcessing_Changes :: struct {
    recorded:bool;
    primitive_restart: GL_Recorded_State_Value(bool);
    restart_index: GL_Recorded_State_Value(u32);
    provoking_vertex: GL_Recorded_State_Value(GL_Provoking_Vertex);
    current_attributes: [..]GL_Indexed_State_Change(GL_Current_Vertex_Attribute);
}

GL_State_Changes :: struct {
    previous:*GL_State_Changes;
    capture_kind:GL_State_Recording_Kind;
    active:bool;
    local_resource_generation_at_start:u64;
    unrestorable_current_attributes:bool;
    owner: *GL_State;
    registration_id: u64;
    depth_test: GL_DepthTest_Changes;
    blending: GL_Blending_Changes;
    rasterization: GL_Rasterization_Changes;
    scissor: GL_Scissor_Changes;
    color: GL_Color_Changes;
    stencil: GL_Stencil_Changes;
    multisampling: GL_Multisampling_Changes;
    hints: GL_Hints_Changes;
    clipping: GL_Clipping_Changes;
    vertex_processing: GL_VertexProcessing_Changes;
    viewport: GL_Recorded_State_Value(GL_Viewport_Rectangle);
    seamless_cubemap_sampling: GL_Recorded_State_Value(bool);
    draw_outputs: [..]GL_Draw_Output_Changes;
    integer_pixel_storage_parameters: [..]GL_Pixel_Storage_Change;
    bindings_recorded:bool;
    active_texture_unit:GL_Recorded_State_Value(GL_Texture_Unit);
    bound_shader_program:GL_Recorded_State_Value(GL_Resource_Binding_Original(GL_Shader_Program_Handle));
    vertex_array:GL_Recorded_State_Value(GL_Resource_Binding_Original(GL_Vertex_Array_Handle));
    draw_framebuffer,read_framebuffer:GL_Recorded_State_Value(GL_Resource_Binding_Original(GL_Framebuffer_Handle));
    renderbuffer:GL_Recorded_State_Value(GL_Resource_Binding_Original(GL_Renderbuffer_Handle));
    buffer_bindings:[..]GL_Buffer_Binding_Change;
    indexed_buffer_bindings:[..]GL_Indexed_Buffer_Binding_Change;
    texture_bindings:GL_Texture_Binding_Changes;
    sampler_bindings:[..]GL_Sampler_Binding_Change;
    vertex_array_bindings:[..]GL_Vertex_Array_Changes;
    framebuffer_objects:[..]GL_Framebuffer_Output_Changes;
}

// Start a scope on the actual current context's stack. No caller-owned record
// or mutation arguments are required; returned tokens have stable temp storage.
gl_start_state_recording :: () -> *GL_State_Changes {
    if !gl_state || !gl_state.initialized {log_error("State recording requires a current registered OpenGL context.");return null;}
    push_allocator(temp);
    recording:=New(GL_State_Changes);
    recording.owner=gl_state;recording.registration_id=gl_state.registration_id;
    recording.previous=gl_state.active_state_recording;recording.active=true;
    recording.local_resource_generation_at_start=gl_state.next_local_resource_generation;
    gl_state.active_state_recording=recording;
    return recording;
}

// Restore and end the top scope. A wrong-context or out-of-order call leaves
// the stack intact. A valid scope is ended even if a deleted resource prevents
// part of its restoration; native resource names are never recreated.
gl_restore_state_changes :: (changes:*GL_State_Changes) -> bool {
    if !changes return true;
    if !state_changes_current(changes) return false;
    if !changes.active || gl_state.active_state_recording!=changes {
        log_error("OpenGL state recording must be restored once, in stack order.");return false;
    }
    gl_state.active_state_recording=changes.previous;changes.active=false;
    gl_state.state_recording_suppression+=1;
    defer gl_state.state_recording_suppression-=1;
    bindings_restored:=restore_recorded_bindings(changes);
    if changes.depth_test.enabled.recorded gl_set_depth_test(changes.depth_test.enabled.original);
    if changes.depth_test.writes.recorded gl_set_depth_writes(changes.depth_test.writes.original);
    if changes.rasterization.face_culling.enabled.recorded gl_set_face_culling(changes.rasterization.face_culling.enabled.original);
    if changes.scissor.enabled.recorded gl_set_scissor_test(changes.scissor.enabled.original);
    if changes.rasterization.program_point_size.recorded gl_set_program_point_size(changes.rasterization.program_point_size.original);
    if changes.color.framebuffer_srgb.recorded gl_set_framebuffer_srgb(changes.color.framebuffer_srgb.original);
    if changes.seamless_cubemap_sampling.recorded gl_set_seamless_cubemap_sampling(changes.seamless_cubemap_sampling.original);
    if changes.rasterization.polygon_offset_fill.recorded gl_set_polygon_offset_fill(changes.rasterization.polygon_offset_fill.original);
    if changes.rasterization.rasterizer_discard.recorded gl_set_rasterizer_discard(changes.rasterization.rasterizer_discard.original);
    if changes.stencil.enabled.recorded gl_set_stencil_test(changes.stencil.enabled.original);
    if changes.clipping.depth_clamp.recorded gl_set_depth_clamp(changes.clipping.depth_clamp.original);
    if changes.rasterization.line_smoothing.recorded gl_set_line_smoothing(changes.rasterization.line_smoothing.original);
    if changes.rasterization.polygon_smoothing.recorded gl_set_polygon_smoothing(changes.rasterization.polygon_smoothing.original);
    if changes.rasterization.polygon_offset_point.recorded gl_set_polygon_offset_point(changes.rasterization.polygon_offset_point.original);
    if changes.rasterization.polygon_offset_line.recorded gl_set_polygon_offset_line(changes.rasterization.polygon_offset_line.original);
    if changes.color.dithering.recorded gl_set_dithering(changes.color.dithering.original);
    if changes.color.logic_operation_enabled.recorded gl_set_color_logic_operation(changes.color.logic_operation_enabled.original);
    if changes.multisampling.enabled.recorded gl_set_multisampling(changes.multisampling.enabled.original);
    if changes.multisampling.alpha_to_coverage.recorded gl_set_sample_alpha_to_coverage(changes.multisampling.alpha_to_coverage.original);
    if changes.multisampling.alpha_to_one.recorded gl_set_sample_alpha_to_one(changes.multisampling.alpha_to_one.original);
    if changes.multisampling.coverage_enabled.recorded gl_set_sample_coverage(changes.multisampling.coverage_enabled.original);
    if changes.multisampling.mask_enabled.recorded gl_set_sample_mask(changes.multisampling.mask_enabled.original);
    if changes.vertex_processing.primitive_restart.recorded gl_set_primitive_restart(changes.vertex_processing.primitive_restart.original);
    if changes.depth_test.comparison.recorded gl_set_depth_test_pass_condition(changes.depth_test.comparison.original);
    if changes.rasterization.polygon_mode.recorded gl_set_polygon_rasterization_mode(changes.rasterization.polygon_mode.original);
    if changes.rasterization.face_culling.face.recorded gl_set_cull_face(changes.rasterization.face_culling.face.original);
    if changes.rasterization.front_winding.recorded gl_set_front_face_winding(changes.rasterization.front_winding.original);
    if changes.rasterization.line_width.recorded gl_set_line_width(changes.rasterization.line_width.original);
    if changes.rasterization.point_size.recorded gl_set_point_size(changes.rasterization.point_size.original);
    if changes.depth_test.clear_value.recorded gl_set_depth_buffer_clear_value(changes.depth_test.clear_value.original);
    if changes.blending.constant_color.recorded gl_set_blend_constant_color(changes.blending.constant_color.original);
    if changes.rasterization.point_sprite_origin.recorded gl_set_point_sprite_origin(changes.rasterization.point_sprite_origin.original);
    if changes.rasterization.point_fade_threshold.recorded gl_set_point_fade_threshold(changes.rasterization.point_fade_threshold.original);
    if changes.vertex_processing.restart_index.recorded gl_set_primitive_restart_index(changes.vertex_processing.restart_index.original);
    if changes.vertex_processing.provoking_vertex.recorded gl_set_provoking_vertex(changes.vertex_processing.provoking_vertex.original);
    for attribute:changes.vertex_processing.current_attributes {
        value:=attribute.value.original;location:=cast(GL_Vertex_Attribute_Location)attribute.index;
        if value.kind==.FLOATING gl_set_current_vertex_attribute(location,value.floating);
        else if value.kind==.SIGNED gl_set_current_vertex_attribute(location,value.signed);
        else if value.kind==.UNSIGNED gl_set_current_vertex_attribute(location,value.unsigned);
    }
    if changes.color.logic_operation.recorded gl_set_logic_operation(changes.color.logic_operation.original);
    if changes.color.read_clamping.recorded gl_set_read_color_clamping(changes.color.read_clamping.original);
    if changes.stencil.clear_value.recorded gl_set_stencil_buffer_clear_value(changes.stencil.clear_value.original);
    if changes.hints.line_smoothing.recorded gl_set_line_smoothing_hint(changes.hints.line_smoothing.original);
    if changes.hints.polygon_smoothing.recorded gl_set_polygon_smoothing_hint(changes.hints.polygon_smoothing.original);
    if changes.hints.texture_compression.recorded gl_set_texture_compression_hint(changes.hints.texture_compression.original);
    if changes.hints.fragment_shader_derivative.recorded gl_set_fragment_shader_derivative_hint(changes.hints.fragment_shader_derivative.original);
    if changes.depth_test.range.recorded gl_set_depth_range(changes.depth_test.range.original[0],changes.depth_test.range.original[1]);
    if changes.rasterization.polygon_offset_factor.recorded gl_set_polygon_offset(changes.rasterization.polygon_offset_factor.original,changes.rasterization.polygon_offset_units.original);
    if changes.multisampling.coverage_value.recorded gl_set_sample_coverage_value(changes.multisampling.coverage_value.original,changes.multisampling.coverage_inverted.original);
    if changes.scissor.rectangle.recorded gl_set_scissor_rectangle(changes.scissor.rectangle.original);
    if changes.viewport.recorded gl_set_viewport_rectangle(changes.viewport.original);
    if changes.color.clear_value.recorded {value:=changes.color.clear_value.original;gl_set_color_buffer_clear_value(value.x,value.y,value.z,value.w);}
    if changes.blending.rgb_equation.recorded gl_set_separate_blend_equation(changes.blending.rgb_equation.original,changes.blending.alpha_equation.original);
    if changes.blending.source_rgb_factor.recorded gl_set_separate_blend_equation_factors(changes.blending.source_rgb_factor.original,changes.blending.destination_rgb_factor.original,changes.blending.source_alpha_factor.original,changes.blending.destination_alpha_factor.original);
    if changes.stencil.front.comparison.recorded gl_set_stencil_function(.FRONT,changes.stencil.front.comparison.original,changes.stencil.front.reference.original,changes.stencil.front.value_mask.original);
    if changes.stencil.front.write_mask.recorded gl_set_stencil_write_mask(.FRONT,changes.stencil.front.write_mask.original);
    if changes.stencil.front.stencil_failure.recorded gl_set_stencil_operations(.FRONT,changes.stencil.front.stencil_failure.original,changes.stencil.front.depth_failure.original,changes.stencil.front.depth_pass.original);
    if changes.stencil.back.comparison.recorded gl_set_stencil_function(.BACK,changes.stencil.back.comparison.original,changes.stencil.back.reference.original,changes.stencil.back.value_mask.original);
    if changes.stencil.back.write_mask.recorded gl_set_stencil_write_mask(.BACK,changes.stencil.back.write_mask.original);
    if changes.stencil.back.stencil_failure.recorded gl_set_stencil_operations(.BACK,changes.stencil.back.stencil_failure.original,changes.stencil.back.depth_failure.original,changes.stencil.back.depth_pass.original);
    for entry:changes.draw_outputs {
        if entry.blending.recorded gl_set_draw_output_blending(entry.index,entry.blending.original);
        if entry.color_writes.recorded {v:=entry.color_writes.original;gl_set_draw_output_color_writes(entry.index,v[0],v[1],v[2],v[3]);}
    }
    for entry:changes.clipping.clip_distances gl_set_clip_distance(entry.index,entry.value.original);
    for entry:changes.multisampling.mask_words gl_set_sample_mask_word(entry.index,entry.value.original);
    for entry:changes.integer_pixel_storage_parameters gl_set_integer_pixel_storage_parameter(entry.parameter_name,entry.original);
    if changes.unrestorable_current_attributes log_error("A current vertex attribute had an unknown original representation and could not be restored.");
    return bindings_restored && !changes.unrestorable_current_attributes;
}

#scope_module

GL_State_Recording_Kind :: enum { ALL; SHADER_PROGRAM; ACTIVE_TEXTURE_UNIT; }

state_changes_current :: (changes:*GL_State_Changes) -> bool {
    if changes.owner!=gl_state || !gl_state || changes.registration_id!=gl_state.registration_id {
        log_error("OpenGL state changes belong to another or retired context; no restoration was performed.");return false;
    }
    return true;
}

record_state_original :: (entry:*GL_Recorded_State_Value($T),original:T) {
    if entry.recorded return;
    entry.original=original;entry.recorded=true;
}

record_draw_output :: (changes:*GL_State_Changes,index:u32) -> *GL_Draw_Output_Changes {
    for *entry:changes.draw_outputs if entry.index==index return entry;
    push_allocator(temp);
    array_add(*changes.draw_outputs,.{index=index});
    return *changes.draw_outputs[changes.draw_outputs.count-1];
}

record_indexed_state_value :: (entries:*[..]GL_Indexed_State_Change($T),index:u32) -> *GL_Indexed_State_Change(T) {
    for *entry:entries.* if entry.index==index return entry;
    push_allocator(temp);
    array_add(entries,.{index=index});
    return *entries.*[entries.count-1];
}
