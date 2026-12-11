#scope_module
// First-original capture used only by ordinary Better API mutation wrappers.

record_before_gl_set_depth_test :: (changes:*GL_State_Changes, enabled:bool) {
    changes.depth_test.recorded=true;
    record_state_original(*changes.depth_test.enabled,gl_state.depth_test.enabled);
}

record_before_gl_discard_fragments_that_fail_depth_test :: (changes:*GL_State_Changes) {record_before_gl_set_depth_test(changes,true);}

record_before_gl_keep_fragments_that_fail_depth_test :: (changes:*GL_State_Changes) {record_before_gl_set_depth_test(changes,false);}

record_before_gl_set_depth_writes :: (changes:*GL_State_Changes, enabled:bool) {
    changes.depth_test.recorded=true;
    record_state_original(*changes.depth_test.writes,gl_state.depth_test.writes);
}

record_before_gl_enable_depth_writes :: (changes:*GL_State_Changes) {record_before_gl_set_depth_writes(changes,true);}

record_before_gl_disable_depth_writes :: (changes:*GL_State_Changes) {record_before_gl_set_depth_writes(changes,false);}

record_before_gl_set_face_culling :: (changes:*GL_State_Changes, enabled:bool) {
    changes.rasterization.recorded=true;
    changes.rasterization.face_culling.recorded=true;
    record_state_original(*changes.rasterization.face_culling.enabled,gl_state.rasterization.face_culling.enabled);
}

record_before_gl_enable_face_culling :: (changes:*GL_State_Changes) {record_before_gl_set_face_culling(changes,true);}

record_before_gl_disable_face_culling :: (changes:*GL_State_Changes) {record_before_gl_set_face_culling(changes,false);}

record_before_gl_set_scissor_test :: (changes:*GL_State_Changes, enabled:bool) {
    changes.scissor.recorded=true;
    record_state_original(*changes.scissor.enabled,gl_state.scissor.enabled);
}

record_before_gl_enable_scissor_test :: (changes:*GL_State_Changes) {record_before_gl_set_scissor_test(changes,true);}

record_before_gl_disable_scissor_test :: (changes:*GL_State_Changes) {record_before_gl_set_scissor_test(changes,false);}

record_before_gl_set_program_point_size :: (changes:*GL_State_Changes, enabled:bool) {
    changes.rasterization.recorded=true;
    record_state_original(*changes.rasterization.program_point_size,gl_state.rasterization.program_point_size);
}

record_before_gl_enable_program_point_size :: (changes:*GL_State_Changes) {record_before_gl_set_program_point_size(changes,true);}

record_before_gl_disable_program_point_size :: (changes:*GL_State_Changes) {record_before_gl_set_program_point_size(changes,false);}

record_before_gl_set_framebuffer_srgb :: (changes:*GL_State_Changes, enabled:bool) {
    changes.color.recorded=true;
    record_state_original(*changes.color.framebuffer_srgb,gl_state.color.framebuffer_srgb);
}

record_before_gl_enable_framebuffer_srgb :: (changes:*GL_State_Changes) {record_before_gl_set_framebuffer_srgb(changes,true);}

record_before_gl_disable_framebuffer_srgb :: (changes:*GL_State_Changes) {record_before_gl_set_framebuffer_srgb(changes,false);}

record_before_gl_set_seamless_cubemap_sampling :: (changes:*GL_State_Changes, enabled:bool) {
    record_state_original(*changes.seamless_cubemap_sampling,gl_state.seamless_cubemap_sampling);
}

record_before_gl_enable_seamless_cubemap_sampling :: (changes:*GL_State_Changes) {record_before_gl_set_seamless_cubemap_sampling(changes,true);}

record_before_gl_disable_seamless_cubemap_sampling :: (changes:*GL_State_Changes) {record_before_gl_set_seamless_cubemap_sampling(changes,false);}

record_before_gl_set_polygon_offset_fill :: (changes:*GL_State_Changes, enabled:bool) {
    changes.rasterization.recorded=true;
    record_state_original(*changes.rasterization.polygon_offset_fill,gl_state.rasterization.polygon_offset_fill);
}

record_before_gl_enable_polygon_offset_fill :: (changes:*GL_State_Changes) {record_before_gl_set_polygon_offset_fill(changes,true);}

record_before_gl_disable_polygon_offset_fill :: (changes:*GL_State_Changes) {record_before_gl_set_polygon_offset_fill(changes,false);}

record_before_gl_set_rasterizer_discard :: (changes:*GL_State_Changes, enabled:bool) {
    changes.rasterization.recorded=true;
    record_state_original(*changes.rasterization.rasterizer_discard,gl_state.rasterization.rasterizer_discard);
}

record_before_gl_enable_rasterizer_discard :: (changes:*GL_State_Changes) {record_before_gl_set_rasterizer_discard(changes,true);}

record_before_gl_disable_rasterizer_discard :: (changes:*GL_State_Changes) {record_before_gl_set_rasterizer_discard(changes,false);}

record_before_gl_set_stencil_test :: (changes:*GL_State_Changes, enabled:bool) {
    changes.stencil.recorded=true;
    record_state_original(*changes.stencil.enabled,gl_state.stencil.enabled);
}

record_before_gl_enable_stencil_test :: (changes:*GL_State_Changes) {record_before_gl_set_stencil_test(changes,true);}

record_before_gl_disable_stencil_test :: (changes:*GL_State_Changes) {record_before_gl_set_stencil_test(changes,false);}

record_before_gl_set_depth_clamp :: (changes:*GL_State_Changes, enabled:bool) {
    changes.clipping.recorded=true;
    record_state_original(*changes.clipping.depth_clamp,gl_state.clipping.depth_clamp);
}

record_before_gl_enable_depth_clamp :: (changes:*GL_State_Changes) {record_before_gl_set_depth_clamp(changes,true);}

record_before_gl_disable_depth_clamp :: (changes:*GL_State_Changes) {record_before_gl_set_depth_clamp(changes,false);}

record_before_gl_set_line_smoothing :: (changes:*GL_State_Changes, enabled:bool) {
    changes.rasterization.recorded=true;
    record_state_original(*changes.rasterization.line_smoothing,gl_state.rasterization.line_smoothing);
}

record_before_gl_enable_line_smoothing :: (changes:*GL_State_Changes) {record_before_gl_set_line_smoothing(changes,true);}

record_before_gl_disable_line_smoothing :: (changes:*GL_State_Changes) {record_before_gl_set_line_smoothing(changes,false);}

record_before_gl_set_polygon_smoothing :: (changes:*GL_State_Changes, enabled:bool) {
    changes.rasterization.recorded=true;
    record_state_original(*changes.rasterization.polygon_smoothing,gl_state.rasterization.polygon_smoothing);
}

record_before_gl_enable_polygon_smoothing :: (changes:*GL_State_Changes) {record_before_gl_set_polygon_smoothing(changes,true);}

record_before_gl_disable_polygon_smoothing :: (changes:*GL_State_Changes) {record_before_gl_set_polygon_smoothing(changes,false);}

record_before_gl_set_polygon_offset_point :: (changes:*GL_State_Changes, enabled:bool) {
    changes.rasterization.recorded=true;
    record_state_original(*changes.rasterization.polygon_offset_point,gl_state.rasterization.polygon_offset_point);
}

record_before_gl_enable_polygon_offset_point :: (changes:*GL_State_Changes) {record_before_gl_set_polygon_offset_point(changes,true);}

record_before_gl_disable_polygon_offset_point :: (changes:*GL_State_Changes) {record_before_gl_set_polygon_offset_point(changes,false);}

record_before_gl_set_polygon_offset_line :: (changes:*GL_State_Changes, enabled:bool) {
    changes.rasterization.recorded=true;
    record_state_original(*changes.rasterization.polygon_offset_line,gl_state.rasterization.polygon_offset_line);
}

record_before_gl_enable_polygon_offset_line :: (changes:*GL_State_Changes) {record_before_gl_set_polygon_offset_line(changes,true);}

record_before_gl_disable_polygon_offset_line :: (changes:*GL_State_Changes) {record_before_gl_set_polygon_offset_line(changes,false);}

record_before_gl_set_dithering :: (changes:*GL_State_Changes, enabled:bool) {
    changes.color.recorded=true;
    record_state_original(*changes.color.dithering,gl_state.color.dithering);
}

record_before_gl_enable_dithering :: (changes:*GL_State_Changes) {record_before_gl_set_dithering(changes,true);}

record_before_gl_disable_dithering :: (changes:*GL_State_Changes) {record_before_gl_set_dithering(changes,false);}

record_before_gl_set_color_logic_operation :: (changes:*GL_State_Changes, enabled:bool) {
    changes.color.recorded=true;
    record_state_original(*changes.color.logic_operation_enabled,gl_state.color.logic_operation_enabled);
}

record_before_gl_enable_color_logic_operation :: (changes:*GL_State_Changes) {record_before_gl_set_color_logic_operation(changes,true);}

record_before_gl_disable_color_logic_operation :: (changes:*GL_State_Changes) {record_before_gl_set_color_logic_operation(changes,false);}

record_before_gl_set_multisampling :: (changes:*GL_State_Changes, enabled:bool) {
    changes.multisampling.recorded=true;
    record_state_original(*changes.multisampling.enabled,gl_state.multisampling.enabled);
}

record_before_gl_enable_multisampling :: (changes:*GL_State_Changes) {record_before_gl_set_multisampling(changes,true);}

record_before_gl_disable_multisampling :: (changes:*GL_State_Changes) {record_before_gl_set_multisampling(changes,false);}

record_before_gl_set_sample_alpha_to_coverage :: (changes:*GL_State_Changes, enabled:bool) {
    changes.multisampling.recorded=true;
    record_state_original(*changes.multisampling.alpha_to_coverage,gl_state.multisampling.alpha_to_coverage);
}

record_before_gl_enable_sample_alpha_to_coverage :: (changes:*GL_State_Changes) {record_before_gl_set_sample_alpha_to_coverage(changes,true);}

record_before_gl_disable_sample_alpha_to_coverage :: (changes:*GL_State_Changes) {record_before_gl_set_sample_alpha_to_coverage(changes,false);}

record_before_gl_set_sample_alpha_to_one :: (changes:*GL_State_Changes, enabled:bool) {
    changes.multisampling.recorded=true;
    record_state_original(*changes.multisampling.alpha_to_one,gl_state.multisampling.alpha_to_one);
}

record_before_gl_enable_sample_alpha_to_one :: (changes:*GL_State_Changes) {record_before_gl_set_sample_alpha_to_one(changes,true);}

record_before_gl_disable_sample_alpha_to_one :: (changes:*GL_State_Changes) {record_before_gl_set_sample_alpha_to_one(changes,false);}

record_before_gl_set_sample_coverage :: (changes:*GL_State_Changes, enabled:bool) {
    changes.multisampling.recorded=true;
    record_state_original(*changes.multisampling.coverage_enabled,gl_state.multisampling.coverage_enabled);
}

record_before_gl_enable_sample_coverage :: (changes:*GL_State_Changes) {record_before_gl_set_sample_coverage(changes,true);}

record_before_gl_disable_sample_coverage :: (changes:*GL_State_Changes) {record_before_gl_set_sample_coverage(changes,false);}

record_before_gl_set_sample_mask :: (changes:*GL_State_Changes, enabled:bool) {
    changes.multisampling.recorded=true;
    record_state_original(*changes.multisampling.mask_enabled,gl_state.multisampling.mask_enabled);
}

record_before_gl_enable_sample_mask :: (changes:*GL_State_Changes) {record_before_gl_set_sample_mask(changes,true);}

record_before_gl_disable_sample_mask :: (changes:*GL_State_Changes) {record_before_gl_set_sample_mask(changes,false);}

record_before_gl_set_primitive_restart :: (changes:*GL_State_Changes, enabled:bool) {
    changes.vertex_processing.recorded=true;
    record_state_original(*changes.vertex_processing.primitive_restart,gl_state.vertex_processing.primitive_restart);
}

record_before_gl_enable_primitive_restart :: (changes:*GL_State_Changes) {record_before_gl_set_primitive_restart(changes,true);}

record_before_gl_disable_primitive_restart :: (changes:*GL_State_Changes) {record_before_gl_set_primitive_restart(changes,false);}

record_before_gl_set_depth_test_pass_condition :: (changes:*GL_State_Changes, condition:GL_Depth_Comparison) {
    changes.depth_test.recorded=true;
    record_state_original(*changes.depth_test.comparison,gl_state.depth_test.comparison);
}

record_before_gl_set_polygon_rasterization_mode :: (changes:*GL_State_Changes, mode:GL_Polygon_Rasterization_Mode) {
    changes.rasterization.recorded=true;
    record_state_original(*changes.rasterization.polygon_mode,gl_state.rasterization.polygon_mode);
}

record_before_gl_set_cull_face :: (changes:*GL_State_Changes, face:GL_Cull_Face) {
    changes.rasterization.recorded=true;
    changes.rasterization.face_culling.recorded=true;
    record_state_original(*changes.rasterization.face_culling.face,gl_state.rasterization.face_culling.face);
}

record_before_gl_set_front_face_winding :: (changes:*GL_State_Changes, winding:GL_Front_Face_Winding) {
    changes.rasterization.recorded=true;
    record_state_original(*changes.rasterization.front_winding,gl_state.rasterization.front_winding);
}

record_before_gl_set_line_width :: (changes:*GL_State_Changes, width:float32) {
    if width<=0 return;
    changes.rasterization.recorded=true;
    record_state_original(*changes.rasterization.line_width,gl_state.rasterization.line_width);
}

record_before_gl_set_point_size :: (changes:*GL_State_Changes, size:float32) {
    if size<=0 return;
    changes.rasterization.recorded=true;
    record_state_original(*changes.rasterization.point_size,gl_state.rasterization.point_size);
}

record_before_gl_set_depth_buffer_clear_value :: (changes:*GL_State_Changes, value:float64) {
    changes.depth_test.recorded=true;
    record_state_original(*changes.depth_test.clear_value,gl_state.depth_test.clear_value);
}

record_before_gl_set_blend_constant_color :: (changes:*GL_State_Changes, color:Vector4) {
    changes.blending.recorded=true;
    record_state_original(*changes.blending.constant_color,gl_state.blending.constant_color);
}

record_before_gl_set_point_sprite_origin :: (changes:*GL_State_Changes, origin:GL_Point_Sprite_Origin) {
    changes.rasterization.recorded=true;
    record_state_original(*changes.rasterization.point_sprite_origin,gl_state.rasterization.point_sprite_origin);
}

record_before_gl_set_point_fade_threshold :: (changes:*GL_State_Changes, threshold:float32) {
    if threshold<0 return;
    changes.rasterization.recorded=true;
    record_state_original(*changes.rasterization.point_fade_threshold,gl_state.rasterization.point_fade_threshold);
}

record_before_gl_set_primitive_restart_index :: (changes:*GL_State_Changes, index:u32) {
    changes.vertex_processing.recorded=true;
    record_state_original(*changes.vertex_processing.restart_index,gl_state.vertex_processing.restart_index);
}

record_before_gl_set_provoking_vertex :: (changes:*GL_State_Changes, vertex:GL_Provoking_Vertex) {
    changes.vertex_processing.recorded=true;
    record_state_original(*changes.vertex_processing.provoking_vertex,gl_state.vertex_processing.provoking_vertex);
}

record_before_gl_set_logic_operation :: (changes:*GL_State_Changes, operation:GL_Logic_Operation) {
    changes.color.recorded=true;
    record_state_original(*changes.color.logic_operation,gl_state.color.logic_operation);
}

record_before_gl_set_read_color_clamping :: (changes:*GL_State_Changes, clamping:GL_Read_Color_Clamp) {
    changes.color.recorded=true;
    record_state_original(*changes.color.read_clamping,gl_state.color.read_clamping);
}

record_before_gl_set_stencil_buffer_clear_value :: (changes:*GL_State_Changes, value:s32) {
    changes.stencil.recorded=true;
    record_state_original(*changes.stencil.clear_value,gl_state.stencil.clear_value);
}

record_before_gl_set_line_smoothing_hint :: (changes:*GL_State_Changes, value:GL_Hint_Value) {
    changes.hints.recorded=true;
    record_state_original(*changes.hints.line_smoothing,gl_state.hints.line_smoothing);
}

record_before_gl_set_polygon_smoothing_hint :: (changes:*GL_State_Changes, value:GL_Hint_Value) {
    changes.hints.recorded=true;
    record_state_original(*changes.hints.polygon_smoothing,gl_state.hints.polygon_smoothing);
}

record_before_gl_set_texture_compression_hint :: (changes:*GL_State_Changes, value:GL_Hint_Value) {
    changes.hints.recorded=true;
    record_state_original(*changes.hints.texture_compression,gl_state.hints.texture_compression);
}

record_before_gl_set_fragment_shader_derivative_hint :: (changes:*GL_State_Changes, value:GL_Hint_Value) {
    changes.hints.recorded=true;
    record_state_original(*changes.hints.fragment_shader_derivative,gl_state.hints.fragment_shader_derivative);
}

record_before_gl_set_depth_range :: (changes:*GL_State_Changes, near_value:float64, far_value:float64) {
    changes.depth_test.recorded=true;
    record_state_original(*changes.depth_test.range,gl_state.depth_test.range);
}

record_before_gl_set_polygon_offset :: (changes:*GL_State_Changes, factor:float32, units:float32) {
    changes.rasterization.recorded=true;
    record_state_original(*changes.rasterization.polygon_offset_factor,gl_state.rasterization.polygon_offset_factor);
    changes.rasterization.recorded=true;
    record_state_original(*changes.rasterization.polygon_offset_units,gl_state.rasterization.polygon_offset_units);
}

record_before_gl_set_sample_coverage_value :: (changes:*GL_State_Changes, value:float32, inverted:bool) {
    changes.multisampling.recorded=true;
    record_state_original(*changes.multisampling.coverage_value,gl_state.multisampling.coverage_value);
    changes.multisampling.recorded=true;
    record_state_original(*changes.multisampling.coverage_inverted,gl_state.multisampling.coverage_inverted);
}

record_before_gl_set_viewport_rectangle :: (changes:*GL_State_Changes, value:GL_Viewport_Rectangle) {
    record_state_original(*changes.viewport,gl_state.viewport);
}

record_before_gl_set_viewport_rectangle :: (changes:*GL_State_Changes, x:GLint, y:GLint, width:GLsizei, height:GLsizei) {record_before_gl_set_viewport_rectangle(changes,GL_Viewport_Rectangle.{x,y,width,height});}

record_before_gl_set_scissor_rectangle :: (changes:*GL_State_Changes, value:GL_Scissor_Rectangle) {
    changes.scissor.recorded=true;
    record_state_original(*changes.scissor.rectangle,gl_state.scissor.rectangle);
}

record_before_gl_set_scissor_rectangle :: (changes:*GL_State_Changes, x:GLint, y:GLint, width:GLsizei, height:GLsizei) {record_before_gl_set_scissor_rectangle(changes,GL_Scissor_Rectangle.{x,y,width,height});}

record_before_gl_set_color_buffer_clear_value :: (changes:*GL_State_Changes, red:float32, green:float32, blue:float32, alpha:float32) {
    changes.color.recorded=true;
    record_state_original(*changes.color.clear_value,gl_state.color.clear_value);
}

record_before_gl_set_blend_equation :: (changes:*GL_State_Changes, equation:GL_Blend_Equation) {
    changes.blending.recorded=true;
    record_state_original(*changes.blending.rgb_equation,gl_state.blending.rgb_equation);
    changes.blending.recorded=true;
    record_state_original(*changes.blending.alpha_equation,gl_state.blending.alpha_equation);
}

record_before_gl_set_separate_blend_equation :: (changes:*GL_State_Changes, rgb:GL_Blend_Equation, alpha:GL_Blend_Equation) {
    changes.blending.recorded=true;
    record_state_original(*changes.blending.rgb_equation,gl_state.blending.rgb_equation);
    changes.blending.recorded=true;
    record_state_original(*changes.blending.alpha_equation,gl_state.blending.alpha_equation);
}

record_before_gl_set_blend_equation_factors :: (changes:*GL_State_Changes, source_factor:GL_Blend_Factor, destination_factor:GL_Blend_Factor) {
    changes.blending.recorded=true;
    record_state_original(*changes.blending.source_rgb_factor,gl_state.blending.source_rgb_factor);
    changes.blending.recorded=true;
    record_state_original(*changes.blending.destination_rgb_factor,gl_state.blending.destination_rgb_factor);
    changes.blending.recorded=true;
    record_state_original(*changes.blending.source_alpha_factor,gl_state.blending.source_alpha_factor);
    changes.blending.recorded=true;
    record_state_original(*changes.blending.destination_alpha_factor,gl_state.blending.destination_alpha_factor);
}

record_before_gl_set_separate_blend_equation_factors :: (changes:*GL_State_Changes, source_rgb_factor:GL_Blend_Factor, destination_rgb_factor:GL_Blend_Factor, source_alpha_factor:GL_Blend_Factor, destination_alpha_factor:GL_Blend_Factor) {
    changes.blending.recorded=true;
    record_state_original(*changes.blending.source_rgb_factor,gl_state.blending.source_rgb_factor);
    changes.blending.recorded=true;
    record_state_original(*changes.blending.destination_rgb_factor,gl_state.blending.destination_rgb_factor);
    changes.blending.recorded=true;
    record_state_original(*changes.blending.source_alpha_factor,gl_state.blending.source_alpha_factor);
    changes.blending.recorded=true;
    record_state_original(*changes.blending.destination_alpha_factor,gl_state.blending.destination_alpha_factor);
}

record_before_gl_set_blending :: (changes:*GL_State_Changes, enabled:bool) {
    for output,index:gl_state.draw_outputs {
        entry:=record_draw_output(changes,cast(u32)index);record_state_original(*entry.blending,output.blending);
    }
}

record_before_gl_enable_blending :: (changes:*GL_State_Changes) {record_before_gl_set_blending(changes,true);}

record_before_gl_disable_blending :: (changes:*GL_State_Changes) {record_before_gl_set_blending(changes,false);}

record_before_gl_set_draw_output_blending :: (changes:*GL_State_Changes, index:u32, enabled:bool) {
    if index>=gl_state.draw_outputs.count return;
    entry:=record_draw_output(changes,index);record_state_original(*entry.blending,gl_state.draw_outputs[index].blending);
}

record_before_gl_enable_draw_output_blending :: (changes:*GL_State_Changes, index:u32) {record_before_gl_set_draw_output_blending(changes,index,true);}

record_before_gl_disable_draw_output_blending :: (changes:*GL_State_Changes, index:u32) {record_before_gl_set_draw_output_blending(changes,index,false);}

record_before_gl_set_color_writes :: (changes:*GL_State_Changes, red:bool, green:bool, blue:bool, alpha:bool) {
    for output,index:gl_state.draw_outputs {
        entry:=record_draw_output(changes,cast(u32)index);record_state_original(*entry.color_writes,output.color_writes);
    }
}

record_before_gl_set_draw_output_color_writes :: (changes:*GL_State_Changes, index:u32, red:bool, green:bool, blue:bool, alpha:bool) {
    if index>=gl_state.draw_outputs.count return;
    entry:=record_draw_output(changes,index);record_state_original(*entry.color_writes,gl_state.draw_outputs[index].color_writes);
}

record_before_gl_set_clip_distance :: (changes:*GL_State_Changes, index:u32, enabled:bool) {
    if index>=gl_state.clipping.clip_distances.count return;
    entry:=record_indexed_state_value(*changes.clipping.clip_distances,index);
    record_state_original(*entry.value,gl_state.clipping.clip_distances[index]);changes.clipping.recorded=true;
}

record_before_gl_enable_clip_distance :: (changes:*GL_State_Changes, index:u32) {record_before_gl_set_clip_distance(changes,index,true);}

record_before_gl_disable_clip_distance :: (changes:*GL_State_Changes, index:u32) {record_before_gl_set_clip_distance(changes,index,false);}

record_before_gl_set_sample_mask_word :: (changes:*GL_State_Changes, index:u32, mask:u32) {
    if index>=gl_state.multisampling.mask_words.count return;
    entry:=record_indexed_state_value(*changes.multisampling.mask_words,index);
    record_state_original(*entry.value,gl_state.multisampling.mask_words[index]);changes.multisampling.recorded=true;
}

record_before_gl_set_integer_pixel_storage_parameter :: (changes:*GL_State_Changes, parameter_name:GLenum, value:GLint) {
    found:=false;
    for entry:changes.integer_pixel_storage_parameters if entry.parameter_name==parameter_name found=true;
    if !found for parameter:gl_state.integer_pixel_storage_parameters if parameter.parameter_name==parameter_name {
        push_allocator(temp);array_add(*changes.integer_pixel_storage_parameters,.{parameter_name=parameter_name,original=parameter.value});break;
    }
}

record_before_gl_set_current_vertex_attribute :: (changes:*GL_State_Changes, location:GL_Vertex_Attribute_Location, value:$T) {
    if location<0 || cast(s32)location>=gl_state.vertex_processing.current_attributes.count return;
    original:=gl_state.vertex_processing.current_attributes[cast(s32)location];
    if !original.known || original.kind==.UNKNOWN {
        changes.unrestorable_current_attributes=true;
        return;
    }
    entry:=record_indexed_state_value(*changes.vertex_processing.current_attributes,cast(u32)location);
    record_state_original(*entry.value,original);changes.vertex_processing.recorded=true;
    return;
}

record_before_gl_set_stencil_function :: (changes:*GL_State_Changes, face:GL_Cull_Face, comparison:GL_Depth_Comparison, reference:s32, mask:u32) {
    if face!=.BACK {
        changes.stencil.recorded=true;
        changes.stencil.front.recorded=true;
        record_state_original(*changes.stencil.front.comparison,gl_state.stencil.front.comparison);
        changes.stencil.recorded=true;
        changes.stencil.front.recorded=true;
        record_state_original(*changes.stencil.front.reference,gl_state.stencil.front.reference);
        changes.stencil.recorded=true;
        changes.stencil.front.recorded=true;
        record_state_original(*changes.stencil.front.value_mask,gl_state.stencil.front.value_mask);
    }
    if face!=.FRONT {
        changes.stencil.recorded=true;
        changes.stencil.back.recorded=true;
        record_state_original(*changes.stencil.back.comparison,gl_state.stencil.back.comparison);
        changes.stencil.recorded=true;
        changes.stencil.back.recorded=true;
        record_state_original(*changes.stencil.back.reference,gl_state.stencil.back.reference);
        changes.stencil.recorded=true;
        changes.stencil.back.recorded=true;
        record_state_original(*changes.stencil.back.value_mask,gl_state.stencil.back.value_mask);
    }
}

record_before_gl_set_stencil_write_mask :: (changes:*GL_State_Changes, face:GL_Cull_Face, mask:u32) {
    if face!=.BACK {
        changes.stencil.recorded=true;
        changes.stencil.front.recorded=true;
        record_state_original(*changes.stencil.front.write_mask,gl_state.stencil.front.write_mask);
    }
    if face!=.FRONT {
        changes.stencil.recorded=true;
        changes.stencil.back.recorded=true;
        record_state_original(*changes.stencil.back.write_mask,gl_state.stencil.back.write_mask);
    }
}

record_before_gl_set_stencil_operations :: (changes:*GL_State_Changes, face:GL_Cull_Face, stencil_failure:GL_Stencil_Operation, depth_failure:GL_Stencil_Operation, depth_pass:GL_Stencil_Operation) {
    if face!=.BACK {
        changes.stencil.recorded=true;
        changes.stencil.front.recorded=true;
        record_state_original(*changes.stencil.front.stencil_failure,gl_state.stencil.front.stencil_failure);
        changes.stencil.recorded=true;
        changes.stencil.front.recorded=true;
        record_state_original(*changes.stencil.front.depth_failure,gl_state.stencil.front.depth_failure);
        changes.stencil.recorded=true;
        changes.stencil.front.recorded=true;
        record_state_original(*changes.stencil.front.depth_pass,gl_state.stencil.front.depth_pass);
    }
    if face!=.FRONT {
        changes.stencil.recorded=true;
        changes.stencil.back.recorded=true;
        record_state_original(*changes.stencil.back.stencil_failure,gl_state.stencil.back.stencil_failure);
        changes.stencil.recorded=true;
        changes.stencil.back.recorded=true;
        record_state_original(*changes.stencil.back.depth_failure,gl_state.stencil.back.depth_failure);
        changes.stencil.recorded=true;
        changes.stencil.back.recorded=true;
        record_state_original(*changes.stencil.back.depth_pass,gl_state.stencil.back.depth_pass);
    }
}

record_before_gl_set_active_texture_unit :: (changes:*GL_State_Changes, index:GL_Texture_Unit) {
    if index<0 || cast(s32)index>=gl_state.combined_texture_image_unit_count return;
    changes.bindings_recorded=true;
    record_state_original(*changes.active_texture_unit,gl_state.active_texture_unit);
}

record_before_gl_bind_shader_program :: (changes:*GL_State_Changes, program:GL_Shader_Program_Handle) {
    changes.bindings_recorded=true;
    record_state_original(*changes.bound_shader_program,program_binding(gl_state.bound_shader_program));
}

record_before_gl_unbind_shader_program :: (changes:*GL_State_Changes) {record_before_gl_bind_shader_program(changes,0);}

record_before_gl_bind_vertex_array :: (changes:*GL_State_Changes, vertex_array:GL_Vertex_Array_Handle) {
    changes.bindings_recorded=true;
    record_state_original(*changes.vertex_array,vertex_array_binding(gl_state.vertex_array));
}

record_before_gl_unbind_vertex_array :: (changes:*GL_State_Changes) {record_before_gl_bind_vertex_array(changes,0);}

record_before_gl_bind_framebuffer_to_binding_target :: (changes:*GL_State_Changes, target:GL_Framebuffer_Binding_Target, framebuffer:GL_Framebuffer_Handle) {
    changes.bindings_recorded=true;
    if target==.FRAMEBUFFER || target==.DRAW_FRAMEBUFFER record_state_original(*changes.draw_framebuffer,framebuffer_binding(gl_state.draw_framebuffer));
    if target==.FRAMEBUFFER || target==.READ_FRAMEBUFFER record_state_original(*changes.read_framebuffer,framebuffer_binding(gl_state.read_framebuffer));
}

record_before_gl_bind_default_framebuffer :: (changes:*GL_State_Changes, target:GL_Framebuffer_Binding_Target) {record_before_gl_bind_framebuffer_to_binding_target(changes,target,0);}

record_before_gl_bind_renderbuffer :: (changes:*GL_State_Changes, renderbuffer:GL_Renderbuffer_Handle) {
    changes.bindings_recorded=true;
    record_state_original(*changes.renderbuffer,GL_Resource_Binding_Original(GL_Renderbuffer_Handle).{handle=gl_state.renderbuffer,generation=gl_state.renderbuffer_generation});
}

record_before_gl_bind_texture_to_binding_target_of_active_texture_unit :: (changes:*GL_State_Changes, $Kind:GL_Texture_Binding_Target, texture:GL_Texture_Handle(Kind)) {
    if !gl_texture_binding_target_supported(Kind) return;
    record_texture_binding(changes,Kind,gl_state.active_texture_unit);
}

record_before_gl_unbind_texture_from_binding_target_of_active_texture_unit :: (changes:*GL_State_Changes, $Kind:GL_Texture_Binding_Target) {
    record_before_gl_bind_texture_to_binding_target_of_active_texture_unit(changes,Kind,GL_Texture_Handle(Kind).{});
}

record_before_gl_bind_texture_to_unit_selected_by_sampler_uniform :: (changes:*GL_State_Changes, program:GL_Shader_Program_Handle, location:GL_Uniform_Location(GL_Texture_Unit), texture:GL_Texture_Handle($Kind)) {
    if !gl_uniform_location_is_valid(location) || !gl_texture_binding_target_supported(Kind) return;
    unit:=gl_get_texture_unit_for_sampler_uniform(program,location);
    if unit<0 || cast(s32)unit>=gl_state.combined_texture_image_unit_count return;
    record_texture_binding(changes,Kind,unit);
}

record_before_gl_bind_sampler_to_texture_unit :: (changes:*GL_State_Changes, unit:GL_Texture_Unit, sampler:GL_Sampler_Handle) {
    if unit<0 || cast(s32)unit>=gl_state.sampler_bindings.count return;
    changes.bindings_recorded=true;found:=false;
    for entry:changes.sampler_bindings if entry.texture_unit==unit found=true;
    if !found {push_allocator(temp);array_add(*changes.sampler_bindings,.{texture_unit=unit,original=gl_state.sampler_bindings[cast(s32)unit]});}
}

record_before_gl_unbind_sampler_from_texture_unit :: (changes:*GL_State_Changes, unit:GL_Texture_Unit) {record_before_gl_bind_sampler_to_texture_unit(changes,unit,0);}

record_before_gl_bind_buffer_to_binding_target :: (changes:*GL_State_Changes, target:GLenum, buffer:GL_Buffer_Handle) {
    if target==GL_ELEMENT_ARRAY_BUFFER {
        if gl_state.vertex_array!=0 && recording_owns_existing_vertex_array(changes) {
            entry:=record_vertex_array(changes);
            record_state_original(*entry.element_array_buffer,GL_Resource_Binding_Original(GL_Buffer_Handle).{handle=gl_state.element_array_buffer,generation=gl_state.element_array_buffer_generation});
        }
    } else if valid_buffer_binding_target(target) record_buffer_binding(changes,target);
}

record_before_gl_bind_buffer_to_indexed_binding_point_of_binding_target :: (changes:*GL_State_Changes, target:GLenum, point:GL_Buffer_Binding_Point, buffer:GL_Buffer_Handle) {
    if !valid_indexed_buffer_binding(target,point) return;
    record_indexed_buffer_binding(changes,target,point);
}

record_before_gl_bind_buffer_range_to_indexed_binding_point_of_binding_target :: (changes:*GL_State_Changes, target:GLenum, point:GL_Buffer_Binding_Point, buffer:GL_Buffer_Handle, offset:GLintptr, count:GLsizeiptr) {
    if !valid_indexed_buffer_binding(target,point) return;
    record_indexed_buffer_binding(changes,target,point);
}

record_before_gl_set_draw_buffer_for_bound_draw_framebuffer :: (changes:*GL_State_Changes, buffer:GL_Draw_Buffer) {
    if !recording_owns_existing_framebuffer(changes,gl_state.draw_framebuffer) return;
    record_framebuffer_draw_outputs(changes);
}

record_before_gl_set_draw_buffers_for_bound_draw_framebuffer :: (changes:*GL_State_Changes, buffers:[]GL_Draw_Buffer) {
    if !recording_owns_existing_framebuffer(changes,gl_state.draw_framebuffer) return;
    record_framebuffer_draw_outputs(changes);
}

record_before_gl_disable_color_output_for_bound_draw_framebuffer :: (changes:*GL_State_Changes) {record_before_gl_set_draw_buffer_for_bound_draw_framebuffer(changes,.NONE);}

record_before_gl_set_read_buffer_for_bound_read_framebuffer :: (changes:*GL_State_Changes, buffer:GL_Read_Buffer) {
    if !recording_owns_existing_framebuffer(changes,gl_state.read_framebuffer) return;
    entry:=record_framebuffer_outputs(changes,gl_state.read_framebuffer);
    record_state_original(*entry.read_buffer,gl_find_framebuffer_object_state(gl_state.read_framebuffer).read_buffer);
}

record_before_gl_disable_color_reads_for_bound_read_framebuffer :: (changes:*GL_State_Changes) {record_before_gl_set_read_buffer_for_bound_read_framebuffer(changes,.NONE);}

record_before_gl_enable_vertex_attribute_array :: (changes:*GL_State_Changes, index:GL_Vertex_Attribute_Location) {
    if !recording_owns_existing_vertex_array(changes) return;
    if !valid_vertex_attribute(index) return;
    entry:=record_vertex_attribute(changes,index);
    record_state_original(*entry.enabled,current_vertex_attribute(index).enabled);
}

record_before_gl_disable_vertex_attribute_array :: (changes:*GL_State_Changes, index:GL_Vertex_Attribute_Location) {
    if !recording_owns_existing_vertex_array(changes) return;
    if !valid_vertex_attribute(index) return;
    entry:=record_vertex_attribute(changes,index);
    record_state_original(*entry.enabled,current_vertex_attribute(index).enabled);
}

record_before_gl_set_vertex_attribute_divisor :: (changes:*GL_State_Changes, index:GL_Vertex_Attribute_Location, divisor:u32) {
    if !recording_owns_existing_vertex_array(changes) return;
    if !valid_vertex_attribute(index) return;
    entry:=record_vertex_attribute(changes,index);
    record_state_original(*entry.divisor,current_vertex_attribute(index).divisor);
}

record_before_gl_define_vertex_attribute_pointer :: (changes:*GL_State_Changes, index:GL_Vertex_Attribute_Location, components:GLint, kind:GLenum, normalized:bool, stride:GLsizei, pointer:*void) {
    if !recording_owns_existing_vertex_array(changes) return;
    if !valid_vertex_attribute(index) return;
    entry:=record_vertex_attribute(changes,index);record_state_original(*entry.format,current_vertex_attribute(index).*);
}

record_before_gl_define_integer_vertex_attribute_pointer :: (changes:*GL_State_Changes, index:GL_Vertex_Attribute_Location, components:GLint, kind:GLenum, stride:GLsizei, pointer:*void) {
    if !recording_owns_existing_vertex_array(changes) return;
    if !valid_vertex_attribute(index) return;
    entry:=record_vertex_attribute(changes,index);record_state_original(*entry.format,current_vertex_attribute(index).*);
}

record_native_texture_binding_mutation :: ($Kind:GL_Texture_Binding_Target) {
    if !gl_state || !gl_state.active_state_recording || gl_state.state_recording_suppression!=0 return;
    recording:=gl_state.active_state_recording;
    while recording {
        if recording.capture_kind==.ALL record_texture_binding(recording,Kind,gl_state.active_texture_unit);
        recording=recording.previous;
    }
}

// Drawing can make enabled current-attribute constants unspecified. Restore
// known constants as settings; never pretend that unknown GPU results are data
// snapshots or undo the pixels/buffer bytes produced by the draw.
record_current_attributes_before_draw :: () {
    if !gl_state || !gl_state.active_state_recording || gl_state.state_recording_suppression!=0 return;
    for vao:gl_state.vertex_array_bindings if vao.vertex_array==gl_state.vertex_array {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL for attribute,index:vao.attributes if attribute.enabled {
                value:=gl_state.vertex_processing.current_attributes[index];
                if !value.known || value.kind==.UNKNOWN continue;
                entry:=record_indexed_state_value(*recording.vertex_processing.current_attributes,cast(u32)index);
                record_state_original(*entry.value,value);recording.vertex_processing.recorded=true;
            }
            recording=recording.previous;
        }
        return;
    }
}
