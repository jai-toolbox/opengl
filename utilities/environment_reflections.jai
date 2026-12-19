// Owns the two halves of split-sum specular IBL: GGX-filtered radiance and
// the integrated BRDF (NdotV, perceptual roughness). The visible sky stays sharp.
Environment_Reflections :: struct {
    cubemap: Cubemap;
    brdf_lut_gl_handle: GL_Texture_Handle(.TEXTURE_2D);
    mip_count: s32;
}

deinit :: (environment: *Environment_Reflections) {
    deinit(*environment.cubemap);
    if environment.brdf_lut_gl_handle.value != 0 gl_delete_texture(environment.brdf_lut_gl_handle);
    environment.* = .{};
}

// Source needs ordinary mipmaps for importance-sample footprints;
// create_cubemap_rgb32f supplies these. The output mips represent roughness.
create_environment_reflections :: (source: Cubemap, face_size: s32 = 128) -> Environment_Reflections, bool {
    result: Environment_Reflections;
    if source.texture_gl_handle.value == 0 || face_size < 2 || (face_size & (face_size - 1)) != 0 return result, false;

    changes:=gl_start_state_recording();
    defer gl_restore_state_changes(changes);

    filter: Reflection_Probe_Ggx_Prefilter_Renderer;
    if !init(*filter) return result, false;
    defer deinit(*filter);
    brdf: Environment_Brdf_Renderer;
    if !init(*brdf) return result, false;
    defer deinit(*brdf);

    framebuffer := gl_create_framebuffer();
    defer gl_delete_framebuffer(framebuffer);
    succeeded := false;
    defer if !succeeded deinit(*result);
    gl_bind_framebuffer_to_binding_target(.FRAMEBUFFER, framebuffer);
    gl_set_draw_buffer_for_bound_draw_framebuffer( .COLOR_ATTACHMENT0);
    gl_set_read_buffer_for_bound_read_framebuffer( .COLOR_ATTACHMENT0);
    gl_keep_fragments_that_fail_depth_test();
    gl_disable_blending(); gl_disable_face_culling();
    gl_disable_scissor_test(); gl_disable_framebuffer_srgb();
    gl_set_color_writes(GL_TRUE, GL_TRUE, GL_TRUE, GL_TRUE);
    gl_enable_seamless_cubemap_sampling();

    gl_bind_texture_to_binding_target_of_active_texture_unit(.TEXTURE_CUBE_MAP, source.texture_gl_handle);
    source_size: GLint;
    gl_get_integer_parameter_for_texture_level_bound_to_binding_target_of_active_texture_unit(GL_TEXTURE_CUBE_MAP_POSITIVE_X, 0, GL_TEXTURE_WIDTH, *source_size);
    if source_size <= 0 return result, false;
    result.mip_count = reflection_capture_mip_count(face_size);
    result.cubemap.texture_gl_handle = gl_create_texture(.TEXTURE_CUBE_MAP);
    gl_bind_texture_to_binding_target_of_active_texture_unit(.TEXTURE_CUBE_MAP, result.cubemap.texture_gl_handle);
    for mip: 0..result.mip_count - 1 {
        size := max(1, face_size >> mip);
        for face: 0..5 gl_define_texture_2d_image_for_active_texture_unit(GL_TEXTURE_CUBE_MAP_POSITIVE_X + cast(GLenum) face,
            cast(GLint) mip, GL_RGB16F, cast(GLsizei) size, cast(GLsizei) size, 0, GL_RGB, GL_FLOAT, null);
    }
    gl_set_integer_parameter_for_texture_bound_to_binding_target_of_active_texture_unit(GL_TEXTURE_CUBE_MAP, GL_TEXTURE_MIN_FILTER, GL_LINEAR_MIPMAP_LINEAR);
    gl_set_integer_parameter_for_texture_bound_to_binding_target_of_active_texture_unit(GL_TEXTURE_CUBE_MAP, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
    gl_set_integer_parameter_for_texture_bound_to_binding_target_of_active_texture_unit(GL_TEXTURE_CUBE_MAP, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
    gl_set_integer_parameter_for_texture_bound_to_binding_target_of_active_texture_unit(GL_TEXTURE_CUBE_MAP, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
    gl_set_integer_parameter_for_texture_bound_to_binding_target_of_active_texture_unit(GL_TEXTURE_CUBE_MAP, GL_TEXTURE_WRAP_R, GL_CLAMP_TO_EDGE);
    gl_set_integer_parameter_for_texture_bound_to_binding_target_of_active_texture_unit(GL_TEXTURE_CUBE_MAP, GL_TEXTURE_MAX_LEVEL, result.mip_count - 1);
    gl_bind_texture_to_binding_target_of_active_texture_unit(.TEXTURE_CUBE_MAP, source.texture_gl_handle);
    bind_texture_to_unit_selected_by_sampler_uniform(*filter, *filter.uniform_bindings.source_cubemap, source.texture_gl_handle);
    set_uniform(*filter, *filter.uniform_bindings.sample_count, 256);
    set_uniform(*filter, *filter.uniform_bindings.source_resolution, cast(float32) source_size);
    for mip: 0..result.mip_count - 1 {
        size := max(1, face_size >> mip);
        gl_set_viewport_rectangle(0, 0, cast(GLsizei) size, cast(GLsizei) size);
        set_uniform(*filter, *filter.uniform_bindings.roughness, cast(float32) mip / cast(float32) (result.mip_count - 1));
        set_uniform(*filter, *filter.uniform_bindings.mip_size, cast(float32) size);
        for image_target, face: GL_CUBEMAP_FRAMEBUFFER_IMAGE_TARGETS {
            set_uniform(*filter, *filter.uniform_bindings.cube_face, cast(s32) face);
            gl_attach_2d_texture_image_to_framebuffer_bound_to_binding_target(.FRAMEBUFFER, .COLOR_ATTACHMENT0,
                image_target, result.cubemap.texture_gl_handle, cast(GLint) mip);
            if gl_get_status_of_framebuffer_bound_to_binding_target(.FRAMEBUFFER) != GL_FRAMEBUFFER_COMPLETE return result, false;
            render(*filter);
        }
    }

    // This small lookup is independent of the sky and shared by all materials.
    lut_size :: 128;
    result.brdf_lut_gl_handle = gl_create_texture(.TEXTURE_2D);
    gl_bind_texture_to_binding_target_of_active_texture_unit(.TEXTURE_2D, result.brdf_lut_gl_handle);
    gl_define_texture_2d_image_for_active_texture_unit(GL_TEXTURE_2D, 0, GL_RG16F, lut_size, lut_size, 0, GL_RG, GL_FLOAT, null);
    gl_set_integer_parameter_for_texture_bound_to_binding_target_of_active_texture_unit(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
    gl_set_integer_parameter_for_texture_bound_to_binding_target_of_active_texture_unit(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
    gl_set_integer_parameter_for_texture_bound_to_binding_target_of_active_texture_unit(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
    gl_set_integer_parameter_for_texture_bound_to_binding_target_of_active_texture_unit(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
    gl_attach_2d_texture_image_to_framebuffer_bound_to_binding_target(.FRAMEBUFFER, .COLOR_ATTACHMENT0, .TEXTURE_2D, result.brdf_lut_gl_handle, 0);
    if gl_get_status_of_framebuffer_bound_to_binding_target(.FRAMEBUFFER) != GL_FRAMEBUFFER_COMPLETE return result, false;
    gl_set_viewport_rectangle(0, 0, lut_size, lut_size);
    render(*brdf);
    succeeded = true;
    return result, true;
}
