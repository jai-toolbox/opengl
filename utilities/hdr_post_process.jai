HDR_Post_Process :: struct {
    scene_framebuffer: GL_Framebuffer_Handle;
    scene_color_texture: GL_Texture_Handle(.TEXTURE_2D);
    scene_depth_texture: GL_Texture_Handle(.TEXTURE_2D);

    bloom_framebuffers: [2] GL_Framebuffer_Handle;
    bloom_textures: [2] GL_Texture_Handle(.TEXTURE_2D);

    fullscreen_vertex_array: GL_Vertex_Array_Handle;

    bright_extract_shader: GL_Shader_Program_Handle;
    blur_shader: GL_Shader_Program_Handle;
    tone_map_shader: GL_Shader_Program_Handle;

    width: s32 = 0;
    height: s32 = 0;

    enable_bloom := true;
    bloom_threshold: float32 = 1.0;
    bloom_strength: float32 = 0.08;
    exposure: float32 = 1.0;
    output_mode: s32 = 0; // 0 = exponential tonemap, 1 = Standard linear-to-sRGB
    blur_iterations: s32 = 6;
    initialized := false;
}

init :: (using hdr: *HDR_Post_Process, initial_width: s32, initial_height: s32) {
    bright_vs_loaded, fullscreen_vs := load_asset("modules/tbx/opengl/shaders/out/fullscreen_quad_texture.vert");
    assert(bright_vs_loaded, "Failed to load fullscreen quad vertex shader");

    bright_fs_loaded, bright_fs := load_asset("modules/tbx/opengl/shaders/out/hdr_bright_extract.frag");
    assert(bright_fs_loaded, "Failed to load HDR bright extract shader");
    bright_program, bright_ok := create_shader_program(fullscreen_vs, bright_fs);
    assert(bright_ok, "Failed to create HDR bright extract shader program");
    bright_extract_shader = bright_program;

    blur_fs_loaded, blur_fs := load_asset("modules/tbx/opengl/shaders/out/hdr_blur.frag");
    assert(blur_fs_loaded, "Failed to load HDR blur shader");
    blur_program, blur_ok := create_shader_program(fullscreen_vs, blur_fs);
    assert(blur_ok, "Failed to create HDR blur shader program");
    blur_shader = blur_program;

    tone_fs_loaded, tone_fs := load_asset("modules/tbx/opengl/shaders/out/hdr_tone_map.frag");
    assert(tone_fs_loaded, "Failed to load HDR tone map shader");
    tone_program, tone_ok := create_shader_program(fullscreen_vs, tone_fs);
    assert(tone_ok, "Failed to create HDR tone map shader program");
    tone_map_shader = tone_program;

    fullscreen_vertex_array = gl_create_vertex_array();

    gl_bind_shader_program(bright_extract_shader);
    gl_set_uniform_on_bound_shader_program(GL_Uniform_Location(GL_Texture_Unit).{value = gl_get_uniform_location_in_shader_program(bright_extract_shader, "hdr_scene_texture")}, 0);
    gl_bind_shader_program(blur_shader);
    gl_set_uniform_on_bound_shader_program(GL_Uniform_Location(GL_Texture_Unit).{value = gl_get_uniform_location_in_shader_program(blur_shader, "source_texture")}, 0);
    gl_bind_shader_program(tone_map_shader);
    gl_set_uniform_on_bound_shader_program(GL_Uniform_Location(GL_Texture_Unit).{value = gl_get_uniform_location_in_shader_program(tone_map_shader, "hdr_scene_texture")}, 0);
    gl_set_uniform_on_bound_shader_program(GL_Uniform_Location(GL_Texture_Unit).{value = gl_get_uniform_location_in_shader_program(tone_map_shader, "bloom_texture")}, 1);
    gl_unbind_shader_program();

    initialized = true;
    resize(hdr, initial_width, initial_height);
}

resize :: (using hdr: *HDR_Post_Process, new_width: s32, new_height: s32) {
    if !initialized return;
    if new_width == width && new_height == height return;

    width = new_width;
    height = new_height;

    delete_framebuffer_textures(hdr);

    scene_framebuffer = gl_create_framebuffer();
    gl_bind_framebuffer_to_binding_target(.FRAMEBUFFER, scene_framebuffer);

    scene_color_texture = create_hdr_color_texture(width, height, true);
    gl_attach_2d_texture_image_to_framebuffer_bound_to_binding_target(.FRAMEBUFFER, .COLOR_ATTACHMENT0, .TEXTURE_2D, scene_color_texture, 0);

    scene_depth_texture = create_depth_texture(width, height);
    gl_attach_2d_texture_image_to_framebuffer_bound_to_binding_target(.FRAMEBUFFER, .DEPTH_ATTACHMENT, .TEXTURE_2D, scene_depth_texture, 0);

    gl_set_draw_buffer_for_bound_draw_framebuffer(.COLOR_ATTACHMENT0);

    if glCheckFramebufferStatus(GL_FRAMEBUFFER) != GL_FRAMEBUFFER_COMPLETE {
        log_error("HDR scene framebuffer is incomplete");
    }

    for i: 0..1 {
        bloom_framebuffers[i] = gl_create_framebuffer();
        gl_bind_framebuffer_to_binding_target(.FRAMEBUFFER, bloom_framebuffers[i]);
        bloom_textures[i] = create_hdr_color_texture(width, height, true);
        gl_attach_2d_texture_image_to_framebuffer_bound_to_binding_target(.FRAMEBUFFER, .COLOR_ATTACHMENT0, .TEXTURE_2D, bloom_textures[i], 0);

        if glCheckFramebufferStatus(GL_FRAMEBUFFER) != GL_FRAMEBUFFER_COMPLETE {
            log_error("HDR bloom framebuffer % is incomplete", i);
        }
    }

    gl_bind_default_framebuffer(.FRAMEBUFFER);
}

delete_framebuffer_textures :: (using hdr: *HDR_Post_Process) {
    if scene_framebuffer != 0 gl_delete_framebuffer(scene_framebuffer);
    if scene_color_texture.value != 0 gl_delete_texture(scene_color_texture);
    if scene_depth_texture.value != 0 gl_delete_texture(scene_depth_texture);

    for i: 0..1 {
        if bloom_framebuffers[i] != 0 gl_delete_framebuffer(bloom_framebuffers[i]);
        if bloom_textures[i].value != 0 gl_delete_texture(bloom_textures[i]);
        bloom_framebuffers[i] = 0;
        bloom_textures[i] = .{};
    }

    scene_framebuffer = 0;
    scene_color_texture = .{};
    scene_depth_texture = .{};
}

create_hdr_color_texture :: (width: s32, height: s32, linear_filter: bool) -> GL_Texture_Handle(.TEXTURE_2D) {
    result: GL_Texture_Handle(.TEXTURE_2D);
    result = gl_create_texture(.TEXTURE_2D);
    gl_bind_texture_to_binding_target_of_active_texture_unit(.TEXTURE_2D, result);
    gl_define_texture_2d_image_for_active_texture_unit(GL_TEXTURE_2D, 0, GL_RGBA16F, xx width, xx height, 0, GL_RGBA, GL_FLOAT, null);
    filter: GLint = xx GL_NEAREST;
    if linear_filter filter = xx GL_LINEAR;
    gl_set_integer_parameter_for_texture_bound_to_binding_target_of_active_texture_unit(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, filter);
    gl_set_integer_parameter_for_texture_bound_to_binding_target_of_active_texture_unit(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, filter);
    gl_set_integer_parameter_for_texture_bound_to_binding_target_of_active_texture_unit(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
    gl_set_integer_parameter_for_texture_bound_to_binding_target_of_active_texture_unit(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
    return result;
}

create_depth_texture :: (width: s32, height: s32) -> GL_Texture_Handle(.TEXTURE_2D) {
    result: GL_Texture_Handle(.TEXTURE_2D);
    result = gl_create_texture(.TEXTURE_2D);
    gl_bind_texture_to_binding_target_of_active_texture_unit(.TEXTURE_2D, result);
    gl_define_texture_2d_image_for_active_texture_unit(GL_TEXTURE_2D, 0, GL_DEPTH_COMPONENT24, xx width, xx height, 0, GL_DEPTH_COMPONENT, GL_FLOAT, null);
    gl_set_integer_parameter_for_texture_bound_to_binding_target_of_active_texture_unit(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_NEAREST);
    gl_set_integer_parameter_for_texture_bound_to_binding_target_of_active_texture_unit(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_NEAREST);
    gl_set_integer_parameter_for_texture_bound_to_binding_target_of_active_texture_unit(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
    gl_set_integer_parameter_for_texture_bound_to_binding_target_of_active_texture_unit(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
    return result;
}

begin_hdr_scene :: (using hdr: *HDR_Post_Process, clear_color: Vector4) {
    gl_bind_framebuffer_to_binding_target(.FRAMEBUFFER, scene_framebuffer);
    gl_set_viewport_rectangle(0, 0, xx width, xx height);
    gl_set_color_buffer_clear_value(clear_color.x, clear_color.y, clear_color.z, clear_color.w);
    glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);
}

render_hdr_to_default :: (using hdr: *HDR_Post_Process) {
    gl_keep_fragments_that_fail_depth_test();
    gl_set_depth_writes(GL_FALSE);

    if enable_bloom {
        render_bloom(hdr);
    }

    gl_bind_default_framebuffer(.FRAMEBUFFER);
    gl_set_viewport_rectangle(0, 0, xx width, xx height);
    glClear(GL_COLOR_BUFFER_BIT);

    gl_set_active_texture_unit(0);
    gl_bind_texture_to_binding_target_of_active_texture_unit(.TEXTURE_2D, scene_color_texture);
    gl_set_active_texture_unit(1);
    gl_bind_texture_to_binding_target_of_active_texture_unit(.TEXTURE_2D, bloom_textures[0]);

    gl_bind_shader_program(tone_map_shader);
    gl_set_uniform_on_bound_shader_program(GL_Uniform_Location(bool).{value = gl_get_uniform_location_in_shader_program(tone_map_shader, "enable_bloom")}, xx enable_bloom);
    gl_set_uniform_on_bound_shader_program(GL_Uniform_Location(float32).{value = gl_get_uniform_location_in_shader_program(tone_map_shader, "bloom_strength")}, bloom_strength);
    gl_set_uniform_on_bound_shader_program(GL_Uniform_Location(float32).{value = gl_get_uniform_location_in_shader_program(tone_map_shader, "exposure")}, exposure);
    gl_set_uniform_on_bound_shader_program(GL_Uniform_Location(s32).{value = gl_get_uniform_location_in_shader_program(tone_map_shader, "output_mode")}, output_mode);
    draw_fullscreen_quad(hdr);

    gl_unbind_shader_program();
    gl_set_depth_writes(GL_TRUE);
    gl_discard_fragments_that_fail_depth_test();
}

render_bloom :: (using hdr: *HDR_Post_Process) {
    gl_bind_framebuffer_to_binding_target(.FRAMEBUFFER, bloom_framebuffers[0]);
    glClear(GL_COLOR_BUFFER_BIT);

    gl_set_active_texture_unit(0);
    gl_bind_texture_to_binding_target_of_active_texture_unit(.TEXTURE_2D, scene_color_texture);

    gl_bind_shader_program(bright_extract_shader);
    gl_set_uniform_on_bound_shader_program(GL_Uniform_Location(float32).{value = gl_get_uniform_location_in_shader_program(bright_extract_shader, "bloom_threshold")}, bloom_threshold);
    draw_fullscreen_quad(hdr);

    horizontal := true;
    for 0..blur_iterations - 1 {
        target_index := ifx horizontal then 1 else 0;
        source_index := ifx horizontal then 0 else 1;

        gl_bind_framebuffer_to_binding_target(.FRAMEBUFFER, bloom_framebuffers[target_index]);
        glClear(GL_COLOR_BUFFER_BIT);
        gl_set_active_texture_unit(0);
        gl_bind_texture_to_binding_target_of_active_texture_unit(.TEXTURE_2D, bloom_textures[source_index]);

        gl_bind_shader_program(blur_shader);
        if horizontal {
            gl_set_uniform_on_bound_shader_program(GL_Uniform_Location(Vector2).{value = gl_get_uniform_location_in_shader_program(blur_shader, "texel_step")}, .{1.0 / cast(float32) width, 0.0});
        } else {
            gl_set_uniform_on_bound_shader_program(GL_Uniform_Location(Vector2).{value = gl_get_uniform_location_in_shader_program(blur_shader, "texel_step")}, .{0.0, 1.0 / cast(float32) height});
        }
        draw_fullscreen_quad(hdr);

        horizontal = !horizontal;
    }

    if (blur_iterations % 2) != 0 {
        gl_bind_framebuffer_to_binding_target(.READ_FRAMEBUFFER, bloom_framebuffers[1]);
        gl_bind_framebuffer_to_binding_target(.DRAW_FRAMEBUFFER, bloom_framebuffers[0]);
        glBlitFramebuffer(0, 0, width, height, 0, 0, width, height, GL_COLOR_BUFFER_BIT, GL_LINEAR);
    }
}

draw_fullscreen_quad :: (using hdr: *HDR_Post_Process) {
    gl_bind_vertex_array(fullscreen_vertex_array);
    gl_draw_vertices_from_bound_vertex_array(.TRIANGLES, 0, 6);
    gl_unbind_vertex_array();
}

deinit :: (using hdr: *HDR_Post_Process) {
    delete_framebuffer_textures(hdr);
    if fullscreen_vertex_array != 0 gl_delete_vertex_array(fullscreen_vertex_array);
    if bright_extract_shader != 0 gl_delete_shader_program(bright_extract_shader);
    if blur_shader != 0 gl_delete_shader_program(blur_shader);
    if tone_map_shader != 0 gl_delete_shader_program(tone_map_shader);
}
