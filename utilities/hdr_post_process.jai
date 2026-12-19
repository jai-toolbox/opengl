HDR_Post_Process :: struct {
    scene_framebuffer: GL_Framebuffer_Handle;
    scene_color_texture: GL_Texture_Handle(.TEXTURE_2D);
    scene_depth_texture: GL_Texture_Handle(.TEXTURE_2D);

    bloom_framebuffers: [2] GL_Framebuffer_Handle;
    bloom_textures: [2] GL_Texture_Handle(.TEXTURE_2D);

    bright_extract_renderer: Hdr_Bright_Extract_Renderer;
    blur_renderer: Hdr_Blur_Renderer;
    tone_map_renderer: Hdr_Tone_Map_Renderer;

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
    assert(init(*bright_extract_renderer), "Failed to initialize HDR bright extraction");
    assert(init(*blur_renderer), "Failed to initialize HDR blur");
    assert(init(*tone_map_renderer), "Failed to initialize HDR tone mapping");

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

    if gl_get_status_of_framebuffer_bound_to_binding_target(GL_FRAMEBUFFER) != GL_FRAMEBUFFER_COMPLETE {
        log_error("HDR scene framebuffer is incomplete");
    }

    for i: 0..1 {
        bloom_framebuffers[i] = gl_create_framebuffer();
        gl_bind_framebuffer_to_binding_target(.FRAMEBUFFER, bloom_framebuffers[i]);
        bloom_textures[i] = create_hdr_color_texture(width, height, true);
        gl_attach_2d_texture_image_to_framebuffer_bound_to_binding_target(.FRAMEBUFFER, .COLOR_ATTACHMENT0, .TEXTURE_2D, bloom_textures[i], 0);

        if gl_get_status_of_framebuffer_bound_to_binding_target(GL_FRAMEBUFFER) != GL_FRAMEBUFFER_COMPLETE {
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
    gl_clear_color_and_depth_buffers();
}

render_hdr_to_default :: (using hdr: *HDR_Post_Process) {
    gl_keep_fragments_that_fail_depth_test();
    gl_disable_depth_writes();

    if enable_bloom {
        render_bloom(hdr);
    }

    gl_bind_default_framebuffer(.FRAMEBUFFER);
    gl_set_viewport_rectangle(0, 0, xx width, xx height);
    gl_clear_color_buffer();

    renderer := *tone_map_renderer;
    bind_texture_to_unit_selected_by_sampler_uniform(renderer, *renderer.uniform_bindings.hdr_scene_texture, scene_color_texture);
    bind_texture_to_unit_selected_by_sampler_uniform(renderer, *renderer.uniform_bindings.bloom_texture, bloom_textures[0]);
    set_uniform(renderer, *renderer.uniform_bindings.enable_bloom, enable_bloom);
    set_uniform(renderer, *renderer.uniform_bindings.bloom_strength, bloom_strength);
    set_uniform(renderer, *renderer.uniform_bindings.exposure, exposure);
    set_uniform(renderer, *renderer.uniform_bindings.output_mode, output_mode);
    render(renderer);

    gl_enable_depth_writes();
    gl_discard_fragments_that_fail_depth_test();
}

render_bloom :: (using hdr: *HDR_Post_Process) {
    gl_bind_framebuffer_to_binding_target(.FRAMEBUFFER, bloom_framebuffers[0]);
    gl_clear_color_buffer();

    bright := *bright_extract_renderer;
    bind_texture_to_unit_selected_by_sampler_uniform(bright, *bright.uniform_bindings.hdr_scene_texture, scene_color_texture);
    set_uniform(bright, *bright.uniform_bindings.bloom_threshold, bloom_threshold);
    render(bright);

    horizontal := true;
    for 0..blur_iterations - 1 {
        target_index := ifx horizontal then 1 else 0;
        source_index := ifx horizontal then 0 else 1;

        gl_bind_framebuffer_to_binding_target(.FRAMEBUFFER, bloom_framebuffers[target_index]);
        gl_clear_color_buffer();
        blur := *blur_renderer;
        bind_texture_to_unit_selected_by_sampler_uniform(blur, *blur.uniform_bindings.source_texture, bloom_textures[source_index]);
        step := ifx horizontal then Vector2.{1.0 / cast(float32) width, 0.0}
            else Vector2.{0.0, 1.0 / cast(float32) height};
        set_uniform(blur, *blur.uniform_bindings.texel_step, step);
        render(blur);

        horizontal = !horizontal;
    }

    if (blur_iterations % 2) != 0 {
        gl_bind_framebuffer_to_binding_target(.READ_FRAMEBUFFER, bloom_framebuffers[1]);
        gl_bind_framebuffer_to_binding_target(.DRAW_FRAMEBUFFER, bloom_framebuffers[0]);
        gl_blit_bound_framebuffers(.{0,0,xx width,xx height},.{0,0,xx width,xx height},GL_COLOR_BUFFER_BIT,.LINEAR);
    }
}

deinit :: (using hdr: *HDR_Post_Process) {
    delete_framebuffer_textures(hdr);
    deinit(*tone_map_renderer);
    deinit(*blur_renderer);
    deinit(*bright_extract_renderer);
    hdr.* = .{};
}
