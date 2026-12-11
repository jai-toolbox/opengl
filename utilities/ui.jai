#scope_file
#import "stb_image";
UI     :: #import "tbx/ui";
#scope_export

OpenGL_UI_Image_Renderer :: struct {
    shader_program: GL_Shader_Program_Handle;
    vertex_array: GL_Vertex_Array_Handle;
    index_buffer: GL_Buffer_Handle;
    position_buffer: GL_Buffer_Handle;
    texture_coordinate_buffer: GL_Buffer_Handle;
    rgba_color_buffer: GL_Buffer_Handle;
    texture_sampler_uniform_location: GL_Uniform_Location(GL_Texture_Unit);
}

OpenGL_UI_Target_Changes :: struct {
    target:*UI.UI_Render_Target;
    changes:*GL_State_Changes;
}

OpenGL_UI_Renderer :: struct {
    target_changes:[..]OpenGL_UI_Target_Changes;
    geometry_renderer: Absolute_Position_Color_Alpha_Renderer;
    text_renderer: Multi_Channel_Signed_Distance_Field_Text_Renderer;
    image_renderer: OpenGL_UI_Image_Renderer;
    font_atlas_texture: GL_Texture_Handle(.TEXTURE_2D);
    text_vertex_capacity: s64 = UI.UI_RENDER_BATCH_MAX_VERTICES;
    text_index_capacity: s64 = UI.UI_RENDER_BATCH_MAX_INDICES;
}

OPENGL_UI_IMAGE_VERTEX_SHADER :: Ui_Image_Vertex_Source;
OPENGL_UI_IMAGE_FRAGMENT_SHADER :: Ui_Image_Fragment_Source;

init :: (renderer: *OpenGL_UI_Image_Renderer) -> success: bool {
    program, ok := create_shader_program(Ui_Image_Vertex_Source, Ui_Image_Fragment_Source);
    if !ok return false;

    // UI batches stream directly into the immediate buffers and draw indexed subranges.
    buffers: Ui_Image_Renderer;
    buffers.shader_program_gl_handle = program;
    init_immediate_buffers(*buffers);
    renderer.shader_program = program;
    renderer.texture_sampler_uniform_location.value = gl_get_uniform_location_in_shader_program(program, "texture_sampler");
    renderer.vertex_array = buffers.immediate_vertex_attribute_array_gl_handle;
    renderer.index_buffer = buffers.immediate_index_buffer_gl_handle;
    renderer.position_buffer = buffers.immediate_positions_buffer_gl_handle;
    renderer.texture_coordinate_buffer = buffers.immediate_passthrough_texture_coordinates_buffer_gl_handle;
    renderer.rgba_color_buffer = buffers.immediate_passthrough_rgba_colors_buffer_gl_handle;
    gl_unbind_vertex_array();
    return true;
}

deinit :: (renderer: *OpenGL_UI_Image_Renderer) {
    if renderer.shader_program           gl_delete_shader_program(renderer.shader_program);
    if renderer.vertex_array             gl_delete_vertex_array(renderer.vertex_array);
    if renderer.index_buffer             gl_delete_buffer(renderer.index_buffer);
    if renderer.position_buffer          gl_delete_buffer(renderer.position_buffer);
    if renderer.texture_coordinate_buffer gl_delete_buffer(renderer.texture_coordinate_buffer);
    if renderer.rgba_color_buffer        gl_delete_buffer(renderer.rgba_color_buffer);
    renderer.* = .{};
}

upload_msdf_font_atlas_to_opengl :: (
    renderer: *OpenGL_UI_Renderer,
    font: *UI.MSDF_Font,
    atlas_png_path: string
) -> success: bool {
    image_loaded, png_data := load_asset(atlas_png_path);
    if !image_loaded return false;

    width, height, source_channel_count: s32;
    stbi_set_flip_vertically_on_load(1);
    pixels := stbi_load_from_memory(png_data.data, cast(s32) png_data.count, *width, *height, *source_channel_count, 4);
    stbi_set_flip_vertically_on_load(0);
    if pixels == null return false;
    defer stbi_image_free(pixels);

    renderer.font_atlas_texture = gl_create_texture(.TEXTURE_2D);
    gl_bind_texture_to_binding_target_of_active_texture_unit(.TEXTURE_2D, renderer.font_atlas_texture);
    gl_set_integer_parameter_for_texture_bound_to_binding_target_of_active_texture_unit(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
    gl_set_integer_parameter_for_texture_bound_to_binding_target_of_active_texture_unit(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
    gl_set_integer_parameter_for_texture_bound_to_binding_target_of_active_texture_unit(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
    gl_set_integer_parameter_for_texture_bound_to_binding_target_of_active_texture_unit(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
    gl_set_integer_pixel_storage_parameter(GL_UNPACK_ALIGNMENT, 4);
    gl_set_integer_pixel_storage_parameter(GL_UNPACK_ROW_LENGTH, 0);
    gl_define_texture_2d_image_for_active_texture_unit(GL_TEXTURE_2D, 0, .RGBA8, xx width, xx height, 0, .RGBA, .UNSIGNED_BYTE, pixels);
    gl_unbind_texture_from_binding_target_of_active_texture_unit(.TEXTURE_2D);

    font.texture_handle = cast(UI.UI_Texture_Handle) renderer.font_atlas_texture.value;
    return true;
}

init :: (
    renderer: *OpenGL_UI_Renderer,
    font: *UI.MSDF_Font,
    atlas_png_path: string
) -> success: bool {
    init(*renderer.geometry_renderer);
    init(*renderer.text_renderer);

    if !init(*renderer.image_renderer) {
        deinit(renderer);
        return false;
    }
    if !upload_msdf_font_atlas_to_opengl(renderer, font, atlas_png_path) {
        deinit(renderer);
        return false;
    }
    return true;
}

deinit :: (renderer: *OpenGL_UI_Renderer) {
    array_free(renderer.target_changes);
    if renderer.font_atlas_texture.value != 0 gl_delete_texture(renderer.font_atlas_texture);
    deinit(*renderer.image_renderer);
    deinit(*renderer.text_renderer);
    deinit(*renderer.geometry_renderer);
    renderer.* = .{};
}

upload_opengl_ui_draw_buffers :: (renderer: *OpenGL_UI_Renderer, buffers: *UI.UI_Frame_Draw_Buffers) {
    if buffers.geometry_indices.count > 0 {
        geometry := *renderer.geometry_renderer;
        gl_bind_vertex_array(geometry.immediate_vertex_attribute_array_gl_handle);
        gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, geometry.immediate_positions_buffer_gl_handle);
        gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, 0, buffers.geometry_positions.count * size_of(Vector3), buffers.geometry_positions.data);
        gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, geometry.immediate_passthrough_rgba_colors_buffer_gl_handle);
        gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, 0, buffers.geometry_rgba_colors.count * size_of(Vector4), buffers.geometry_rgba_colors.data);
        gl_bind_buffer_to_binding_target(GL_ELEMENT_ARRAY_BUFFER, geometry.immediate_index_buffer_gl_handle);
        gl_update_subdata_in_buffer_bound_to_binding_target(GL_ELEMENT_ARRAY_BUFFER, 0, buffers.geometry_indices.count * size_of(u32), buffers.geometry_indices.data);
    }

    if buffers.image_indices.count > 0 {
        image := *renderer.image_renderer;
        gl_bind_vertex_array(image.vertex_array);
        gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, image.position_buffer);
        gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, 0, buffers.image_positions.count * size_of(Vector3), buffers.image_positions.data);
        gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, image.texture_coordinate_buffer);
        gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, 0, buffers.image_texture_coordinates.count * size_of(Vector2), buffers.image_texture_coordinates.data);
        gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, image.rgba_color_buffer);
        gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, 0, buffers.image_rgba_colors.count * size_of(Vector4), buffers.image_rgba_colors.data);
        gl_bind_buffer_to_binding_target(GL_ELEMENT_ARRAY_BUFFER, image.index_buffer);
        gl_update_subdata_in_buffer_bound_to_binding_target(GL_ELEMENT_ARRAY_BUFFER, 0, buffers.image_indices.count * size_of(u32), buffers.image_indices.data);
    }

    if buffers.text_indices.count > 0 {
        text := *renderer.text_renderer;
        gl_bind_vertex_array(text.immediate_vertex_attribute_array_gl_handle);

        if buffers.text_positions.count > renderer.text_vertex_capacity {
            while renderer.text_vertex_capacity < buffers.text_positions.count renderer.text_vertex_capacity *= 2;
            gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, text.immediate_positions_buffer_gl_handle);
            gl_allocate_storage_for_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, renderer.text_vertex_capacity * size_of(Vector3), null, GL_STREAM_DRAW);
            gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, text.immediate_passthrough_texture_coordinates_buffer_gl_handle);
            gl_allocate_storage_for_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, renderer.text_vertex_capacity * size_of(Vector2), null, GL_STREAM_DRAW);
            gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, text.immediate_passthrough_rgba_colors_buffer_gl_handle);
            gl_allocate_storage_for_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, renderer.text_vertex_capacity * size_of(Vector4), null, GL_STREAM_DRAW);
        }
        if buffers.text_indices.count > renderer.text_index_capacity {
            while renderer.text_index_capacity < buffers.text_indices.count renderer.text_index_capacity *= 2;
            gl_bind_buffer_to_binding_target(GL_ELEMENT_ARRAY_BUFFER, text.immediate_index_buffer_gl_handle);
            gl_allocate_storage_for_buffer_bound_to_binding_target(GL_ELEMENT_ARRAY_BUFFER, renderer.text_index_capacity * size_of(u32), null, GL_STREAM_DRAW);
        }

        gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, text.immediate_positions_buffer_gl_handle);
        gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, 0, buffers.text_positions.count * size_of(Vector3), buffers.text_positions.data);
        gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, text.immediate_passthrough_texture_coordinates_buffer_gl_handle);
        gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, 0, buffers.text_texture_coordinates.count * size_of(Vector2), buffers.text_texture_coordinates.data);
        gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, text.immediate_passthrough_rgba_colors_buffer_gl_handle);
        gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, 0, buffers.text_rgba_colors.count * size_of(Vector4), buffers.text_rgba_colors.data);
        gl_bind_buffer_to_binding_target(GL_ELEMENT_ARRAY_BUFFER, text.immediate_index_buffer_gl_handle);
        gl_update_subdata_in_buffer_bound_to_binding_target(GL_ELEMENT_ARRAY_BUFFER, 0, buffers.text_indices.count * size_of(u32), buffers.text_indices.data);
    }
}

render_opengl_ui_command_list :: (
    renderer: *OpenGL_UI_Renderer,
    ui_context: *UI.UI_Context,
    buffers: *UI.UI_Frame_Draw_Buffers
) {
    if buffers.commands.count == 0 return;
    upload_opengl_ui_draw_buffers(renderer, buffers);

    active_type := UI.UI_Draw_Cmd_Type.SCISSOR_POP;
    active_type_is_set := false;
    active_text_font: *UI.MSDF_Font;
    active_text_size: float32;
    active_image_texture: GL_Texture_Handle(.TEXTURE_2D);

    for command: buffers.commands {
        if command.type == {
            case .GEOMETRY;
                if command.index_count == 0 continue;
                if !active_type_is_set || active_type != .GEOMETRY {
                    geometry := *renderer.geometry_renderer;
                    gl_bind_shader_program(geometry.shader_program_gl_handle);
                    set_uniform(geometry, *geometry.uniform_bindings.aspect_ratio, .{1.0, 1.0});
                    if !flush_uniforms(geometry) continue;
                    gl_bind_vertex_array(geometry.immediate_vertex_attribute_array_gl_handle);
                    gl_bind_buffer_to_binding_target(GL_ELEMENT_ARRAY_BUFFER, geometry.immediate_index_buffer_gl_handle);
                    active_type = .GEOMETRY;
                    active_type_is_set = true;
                }
                gl_draw_indexed_vertices_from_bound_vertex_array(.TRIANGLES, cast(GLsizei) command.index_count, GL_UNSIGNED_INT, cast(*void) (command.index_offset * size_of(u32)));

            case .TEXT;
                if command.index_count == 0 continue;
                font := ifx command.font != null then command.font else ui_context.font;
                if !active_type_is_set || active_type != .TEXT || active_text_font != font || active_text_size != command.font_size {
                    text := *renderer.text_renderer;
                    gl_bind_shader_program(text.shader_program_gl_handle);
                    gl_bind_vertex_array(text.immediate_vertex_attribute_array_gl_handle);
                    gl_bind_buffer_to_binding_target(GL_ELEMENT_ARRAY_BUFFER, text.immediate_index_buffer_gl_handle);
                    gl_set_active_texture_unit(0);
                    gl_bind_texture_to_binding_target_of_active_texture_unit(.TEXTURE_2D, GL_Texture_Handle(.TEXTURE_2D).{cast(u32) font.texture_handle});
                    set_uniform(text, *text.uniform_bindings.texture_sampler, 0);
                    set_uniform(text, *text.uniform_bindings.aspect_ratio, .{1.0, 1.0});
                    set_uniform(text, *text.uniform_bindings.screen_pixels_per_distance_range,
                        UI.msdf_screen_pixels_per_distance_range(font, command.font_size)
                    );
                    if !flush_uniforms(text) continue;
                    active_type = .TEXT;
                    active_type_is_set = true;
                    active_text_font = font;
                    active_text_size = command.font_size;
                }
                gl_draw_indexed_vertices_from_bound_vertex_array(.TRIANGLES, cast(GLsizei) command.index_count, GL_UNSIGNED_INT, cast(*void) (command.index_offset * size_of(u32)));

            case .IMAGE;
                if command.index_count == 0 continue;
                texture := GL_Texture_Handle(.TEXTURE_2D).{cast(u32) command.texture_handle};
                if !active_type_is_set || active_type != .IMAGE || active_image_texture != texture {
                    image := *renderer.image_renderer;
                    gl_bind_shader_program(image.shader_program);
                    gl_bind_vertex_array(image.vertex_array);
                    gl_bind_buffer_to_binding_target(GL_ELEMENT_ARRAY_BUFFER, image.index_buffer);
                    gl_set_active_texture_unit(0);
                    gl_bind_texture_to_binding_target_of_active_texture_unit(.TEXTURE_2D, texture);
                    gl_set_uniform_on_bound_shader_program(image.texture_sampler_uniform_location, 0);
                    active_type = .IMAGE;
                    active_type_is_set = true;
                    active_image_texture = texture;
                }
                gl_draw_indexed_vertices_from_bound_vertex_array(.TRIANGLES, cast(GLsizei) command.index_count, GL_UNSIGNED_INT, cast(*void) (command.index_offset * size_of(u32)));

            case .SCISSOR_PUSH;
                gl_enable_scissor_test();
                gl_y := ui_context.window_h - (command.scissor_rect.y + command.scissor_rect.h);
                gl_set_scissor_rectangle(cast(GLint) command.scissor_rect.x,
                    cast(GLint) gl_y,
                    cast(GLsizei) max(command.scissor_rect.w, 0),
                    cast(GLsizei) max(command.scissor_rect.h, 0)
                );

            case .SCISSOR_POP;
                gl_disable_scissor_test();
        }
    }
}

render_ui_draw_data_with_opengl :: (renderer: *OpenGL_UI_Renderer, ui_context: *UI.UI_Context) {
    changes:=gl_start_state_recording();
    defer gl_restore_state_changes(changes);

    gl_keep_fragments_that_fail_depth_test();
    gl_set_depth_writes(GL_FALSE);
    gl_enable_blending();
    gl_set_blend_equation_factors(.SRC_ALPHA, .ONE_MINUS_SRC_ALPHA);

    render_opengl_ui_command_list(renderer, ui_context, *ui_context.draw_buffers);
    if ui_context.overlay_draw_buffers.commands.count > 0 {
        gl_disable_scissor_test();
        render_opengl_ui_command_list(renderer, ui_context, *ui_context.overlay_draw_buffers);
    }


}

opengl_ui_render_target_deinit :: (backend_user_data: *void, target: *UI.UI_Render_Target) {
    if target.active opengl_ui_render_target_end(backend_user_data,target);
    renderer:=cast(*OpenGL_UI_Renderer)backend_user_data;
    for entry,index:renderer.target_changes if entry.target==target {array_ordered_remove_by_index(*renderer.target_changes,index);break;}
    framebuffer := cast(GL_Framebuffer_Handle) target.backend_framebuffer_handle;
    color_texture := GL_Texture_Handle(.TEXTURE_2D).{cast(u32) target.texture_handle};
    depth_buffer := cast(GL_Renderbuffer_Handle) target.backend_depth_buffer_handle;
    if framebuffer gl_delete_framebuffer(framebuffer);
    if color_texture.value != 0 gl_delete_texture(color_texture);
    if depth_buffer gl_delete_renderbuffer(depth_buffer);
    target.texture_handle = UI.UI_TEXTURE_HANDLE_NONE;
    target.backend_framebuffer_handle = 0;
    target.backend_depth_buffer_handle = 0;
    target.width = 0;
    target.height = 0;
    target.active = false;
}

opengl_ui_render_target_ensure_size :: (
    backend_user_data: *void,
    target: *UI.UI_Render_Target,
    width: s32,
    height: s32
) -> success: bool {
    if width <= 0 || height <= 0 return false;
    if target.backend_framebuffer_handle != 0 && target.width == width && target.height == height return true;
    opengl_ui_render_target_deinit(backend_user_data, target);

    changes:=gl_start_state_recording();
    defer gl_restore_state_changes(changes);
    color_texture: GL_Texture_Handle(.TEXTURE_2D);
    depth_buffer: GL_Renderbuffer_Handle;
    framebuffer: GL_Framebuffer_Handle;
    color_texture = gl_create_texture(.TEXTURE_2D);
    gl_bind_texture_to_binding_target_of_active_texture_unit(.TEXTURE_2D, color_texture);
    gl_define_texture_2d_image_for_active_texture_unit(GL_TEXTURE_2D, 0, GL_RGBA8, xx width, xx height, 0, GL_RGBA, GL_UNSIGNED_BYTE, null);
    gl_set_integer_parameter_for_texture_bound_to_binding_target_of_active_texture_unit(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
    gl_set_integer_parameter_for_texture_bound_to_binding_target_of_active_texture_unit(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
    gl_set_integer_parameter_for_texture_bound_to_binding_target_of_active_texture_unit(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
    gl_set_integer_parameter_for_texture_bound_to_binding_target_of_active_texture_unit(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);

    depth_buffer = gl_create_renderbuffer();
    gl_bind_renderbuffer(depth_buffer);
    gl_allocate_storage_for_bound_renderbuffer( GL_DEPTH_COMPONENT24, xx width, xx height);

    framebuffer = gl_create_framebuffer();
    gl_bind_framebuffer_to_binding_target(.FRAMEBUFFER, framebuffer);
    gl_attach_2d_texture_image_to_framebuffer_bound_to_binding_target(.FRAMEBUFFER, .COLOR_ATTACHMENT0, .TEXTURE_2D, color_texture, 0);
    gl_attach_renderbuffer_to_framebuffer_bound_to_binding_target(.FRAMEBUFFER, .DEPTH_ATTACHMENT, depth_buffer);
    complete := glCheckFramebufferStatus(GL_FRAMEBUFFER) == GL_FRAMEBUFFER_COMPLETE;
    if !complete {
        opengl_ui_render_target_deinit(backend_user_data, target);
        return false;
    }

    target.texture_handle = cast(UI.UI_Texture_Handle) color_texture.value;
    target.backend_depth_buffer_handle = cast(u64) depth_buffer;
    target.backend_framebuffer_handle = cast(u64) framebuffer;
    target.width = width;
    target.height = height;
    return true;
}

opengl_ui_render_target_begin :: (backend_user_data: *void, target: *UI.UI_Render_Target) -> success: bool {
    if target.backend_framebuffer_handle == 0 return false;
    if target.active return false;
    renderer:=cast(*OpenGL_UI_Renderer)backend_user_data;
    entry:*OpenGL_UI_Target_Changes;
    for *candidate:renderer.target_changes if candidate.target==target {entry=candidate;break;}
    if !entry {
        push_allocator(gl_state.allocator);
        array_add(*renderer.target_changes,.{target=target});
        entry=*renderer.target_changes[renderer.target_changes.count-1];
    }
    entry.changes=gl_start_state_recording();
    gl_bind_framebuffer_to_binding_target(.FRAMEBUFFER,cast(GL_Framebuffer_Handle)target.backend_framebuffer_handle);
    gl_set_viewport_rectangle(0,0,xx target.width,xx target.height);
    target.active = true;
    return true;
}

opengl_ui_render_target_end :: (backend_user_data: *void, target: *UI.UI_Render_Target) {
    if !target.active return;
    renderer:=cast(*OpenGL_UI_Renderer)backend_user_data;
    for *entry:renderer.target_changes if entry.target==target {
        if !gl_restore_state_changes(entry.changes) && entry.changes.active return;
        entry.changes=null;
        break;
    }
    target.active = false;
}

attach_opengl_render_target_backend_to_ui_context :: (renderer: *OpenGL_UI_Renderer) {
    UI.ui_set_render_target_backend(
        renderer,
        opengl_ui_render_target_deinit,
        opengl_ui_render_target_ensure_size,
        opengl_ui_render_target_begin,
        opengl_ui_render_target_end
    );
}
