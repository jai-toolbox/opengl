/*

Here we have deferred rendering, we use it like this per frame:

gl_bind_shader_program(deferred_lighting.geometry_pass_renderer.shader_program_gl_handle);
set_uniform(*deferred_lighting.geometry_pass_renderer, deferred_lighting.geometry_pass_renderer.uniform_bindings.world_to_camera, windowed_program_3d.camera.world_to_camera);
set_uniform(*deferred_lighting.geometry_pass_renderer, deferred_lighting.geometry_pass_renderer.uniform_bindings.camera_to_clip, windowed_program_3d.camera.camera_to_clip);
gl_unbind_shader_program();

gl_bind_shader_program(deferred_lighting.compute_light_pass_renderer.shader_program_gl_handle);
set_uniform(*deferred_lighting.compute_light_pass_renderer, deferred_lighting.compute_light_pass_renderer.uniform_bindings.aspect_ratio, Vector2.{xx windowed_program_3d.window_width, xx windowed_program_3d.window_height});
gl_unbind_shader_program();

for map_renderables queue_render(*deferred_lighting.geometry_pass_renderer, it.object_index);

... 

render(*deferred_lighting, windowed_program_3d.camera.position);

*/


Light :: struct {
    position : Vector3;
    color : Vector3;
}

MAX_LIGHTS :: 32;

// Stage declared light members so the generated draw flush cannot overwrite them.
set_lights_uniform :: (renderer:*Camera_Per_Object_Transform_Deferred_Lighting_Compute_Light_Pass_Renderer, lights:[]Light) {
    assert(lights.count<=MAX_LIGHTS);
    for light,index:lights {
        set_uniform(renderer,*renderer.uniform_bindings.lights[index].position,light.position);
        set_uniform(renderer,*renderer.uniform_bindings.lights[index].color,light.color);
    }
}

set_sampler_uniforms :: (using deferred_lighting : *Deferred_Lighting) {
    gl_bind_shader_program(compute_light_pass_renderer.shader_program_gl_handle);

    set_uniform(*compute_light_pass_renderer, *compute_light_pass_renderer.uniform_bindings.position_texture, 0);
    set_uniform(*compute_light_pass_renderer, *compute_light_pass_renderer.uniform_bindings.normal_texture, 1);
    set_uniform(*compute_light_pass_renderer, *compute_light_pass_renderer.uniform_bindings.color_texture, 2);

    gl_unbind_shader_program();
}

Deferred_Lighting :: struct {
    geometry_pass_renderer : Camera_Per_Object_Transform_Deferred_Lighting_Geometry_Pass_Renderer;
    compute_light_pass_renderer : Camera_Per_Object_Transform_Deferred_Lighting_Compute_Light_Pass_Renderer;

    deferred_lighting_frame_buffer : GL_Framebuffer_Handle;
    position_texture : GL_Texture_Handle(.TEXTURE_2D);
    normal_texture : GL_Texture_Handle(.TEXTURE_2D);
    color_texture : GL_Texture_Handle(.TEXTURE_2D);
    depth_render_buffer : GL_Renderbuffer_Handle;

    // the fullscreen quad used in the lighting pass
    deferred_lighting_screen : Camera_Per_Object_Transform_Deferred_Lighting_Compute_Light_Pass_Renderable;

    window_width : s32;
    window_height : s32;

    lights : [MAX_LIGHTS] Light;
    num_active_lights : s32 = 0;
}

init :: (using deferred_lighting : *Deferred_Lighting, width: s32, height: s32) {
    window_width = width;
    window_height = height;

    init(*geometry_pass_renderer);
    init(*compute_light_pass_renderer);

    deferred_lighting_frame_buffer = gl_create_framebuffer();
    gl_bind_framebuffer_to_binding_target(.FRAMEBUFFER, deferred_lighting_frame_buffer);

    // position texture (GL_COLOR_ATTACHMENT0)
    position_texture = gl_create_texture(.TEXTURE_2D);
    gl_bind_texture_to_binding_target_of_active_texture_unit(.TEXTURE_2D, position_texture);
    gl_define_texture_2d_image_for_active_texture_unit(GL_TEXTURE_2D, 0, GL_RGBA16F, xx window_width, xx window_height, 0, GL_RGBA, GL_FLOAT, null);
    gl_set_integer_parameter_for_texture_bound_to_binding_target_of_active_texture_unit(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_NEAREST);
    gl_set_integer_parameter_for_texture_bound_to_binding_target_of_active_texture_unit(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_NEAREST);
    gl_attach_2d_texture_image_to_framebuffer_bound_to_binding_target(.FRAMEBUFFER, .COLOR_ATTACHMENT0, .TEXTURE_2D, position_texture, 0);

    // normal texture (GL_COLOR_ATTACHMENT1)
    normal_texture = gl_create_texture(.TEXTURE_2D);
    gl_bind_texture_to_binding_target_of_active_texture_unit(.TEXTURE_2D, normal_texture);
    gl_define_texture_2d_image_for_active_texture_unit(GL_TEXTURE_2D, 0, GL_RGBA16F, xx window_width, xx window_height, 0, GL_RGBA, GL_FLOAT, null);
    gl_set_integer_parameter_for_texture_bound_to_binding_target_of_active_texture_unit(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_NEAREST);
    gl_set_integer_parameter_for_texture_bound_to_binding_target_of_active_texture_unit(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_NEAREST);
    gl_attach_2d_texture_image_to_framebuffer_bound_to_binding_target(.FRAMEBUFFER, .COLOR_ATTACHMENT1, .TEXTURE_2D, normal_texture, 0);

    // color texture (GL_COLOR_ATTACHMENT2)
    color_texture = gl_create_texture(.TEXTURE_2D);
    gl_bind_texture_to_binding_target_of_active_texture_unit(.TEXTURE_2D, color_texture);
    gl_define_texture_2d_image_for_active_texture_unit(GL_TEXTURE_2D, 0, GL_RGBA, xx window_width, xx window_height, 0, GL_RGBA, GL_UNSIGNED_BYTE, null);
    gl_set_integer_parameter_for_texture_bound_to_binding_target_of_active_texture_unit(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_NEAREST);
    gl_set_integer_parameter_for_texture_bound_to_binding_target_of_active_texture_unit(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_NEAREST);
    gl_attach_2d_texture_image_to_framebuffer_bound_to_binding_target(.FRAMEBUFFER, .COLOR_ATTACHMENT2, .TEXTURE_2D, color_texture, 0);

    // tell OpenGL which color attachments we'll use for rendering
    attachments := GL_Draw_Buffer.[.COLOR_ATTACHMENT0, .COLOR_ATTACHMENT1, .COLOR_ATTACHMENT2];
    gl_set_draw_buffers_for_bound_draw_framebuffer(attachments);

    // depth renderbuffer
    depth_render_buffer = gl_create_renderbuffer();
    gl_bind_renderbuffer(depth_render_buffer);
    gl_allocate_storage_for_bound_renderbuffer( GL_DEPTH_COMPONENT, xx window_width, xx window_height);
    gl_attach_renderbuffer_to_framebuffer_bound_to_binding_target(.FRAMEBUFFER, .DEPTH_ATTACHMENT, depth_render_buffer);

    // document what it means for a framebuffer to not be complete
    if glCheckFramebufferStatus(GL_FRAMEBUFFER) != GL_FRAMEBUFFER_COMPLETE {
        log("Framebuffer not complete!");
    }

    gl_bind_default_framebuffer(.FRAMEBUFFER);

    set_sampler_uniforms(deferred_lighting);

    init_deferred_lighting_screen(deferred_lighting);
}

init_deferred_lighting_screen :: (using deferred_lighting: *Deferred_Lighting) {
    // a fullscreen quad in ndc (normalized device coordinates)
    // two triangles covering [-1, 1] x [-1, 1]
    array_add(*deferred_lighting_screen.positions,
        .{-1.0, -1.0, 0.0},
        .{ 1.0, -1.0, 0.0},
        .{ 1.0,  1.0, 0.0},
        .{-1.0,  1.0, 0.0}
    );

    // texture coordinates flipped vertically 
    array_add(*deferred_lighting_screen.texture_coordinates,
        .{0.0, 0.0},
        .{1.0, 0.0},
        .{1.0, 1.0},
        .{0.0, 1.0}
    );

    array_add(*deferred_lighting_screen.indices, 0, 1, 2, 0, 2, 3);

    success := buffer_object(*compute_light_pass_renderer, *deferred_lighting_screen);
    if !success log("Failed to buffer deferred lighting screen quad");
}

render :: (using deferred_lighting: *Deferred_Lighting, camera_position: Vector3) {
    render_geometry_pass(deferred_lighting);
    render_lighting_pass(deferred_lighting, camera_position);
    copy_depth_information_into_default_framebuffer(deferred_lighting);
}

render_geometry_pass :: (using deferred_lighting: *Deferred_Lighting) {
    gl_bind_framebuffer_to_binding_target(.FRAMEBUFFER, deferred_lighting_frame_buffer);
    glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);

    render(*geometry_pass_renderer);

    gl_bind_default_framebuffer(.FRAMEBUFFER);
}

render_lighting_pass :: (using deferred_lighting: *Deferred_Lighting, camera_position: Vector3) {
    glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);

    // this is usually know as the g-buffer, or geometry buffer
    gl_set_active_texture_unit(0);
    gl_bind_texture_to_binding_target_of_active_texture_unit(.TEXTURE_2D, position_texture);
    gl_set_active_texture_unit(1);
    gl_bind_texture_to_binding_target_of_active_texture_unit(.TEXTURE_2D, normal_texture);
    gl_set_active_texture_unit(2);
    gl_bind_texture_to_binding_target_of_active_texture_unit(.TEXTURE_2D, color_texture);

    shader := compute_light_pass_renderer.shader_program_gl_handle;
    gl_bind_shader_program(shader);

    set_uniform(*compute_light_pass_renderer,*compute_light_pass_renderer.uniform_bindings.camera_position,camera_position);
    set_lights_uniform(*compute_light_pass_renderer, array_view(lights, 0, num_active_lights));

    gl_unbind_shader_program();

    queue_render(*compute_light_pass_renderer.psr, deferred_lighting_screen.object_index);
    render(*compute_light_pass_renderer);
}

copy_depth_information_into_default_framebuffer :: (using deferred_lighting: *Deferred_Lighting) {
    gl_bind_framebuffer_to_binding_target(.READ_FRAMEBUFFER, deferred_lighting_frame_buffer);
    gl_bind_default_framebuffer(.DRAW_FRAMEBUFFER);

    glBlitFramebuffer(
        0, 0, xx window_width, xx window_height,
        0, 0, xx window_width, xx window_height,
        GL_DEPTH_BUFFER_BIT, GL_NEAREST
    );

    gl_bind_default_framebuffer(.FRAMEBUFFER);
}

deinit :: (using deferred_lighting: *Deferred_Lighting) {
    gl_delete_framebuffer(deferred_lighting_frame_buffer);
    gl_delete_texture(position_texture);
    gl_delete_texture(normal_texture);
    gl_delete_texture(color_texture);
    gl_delete_renderbuffer(depth_render_buffer);

    deinit(*deferred_lighting_screen, *compute_light_pass_renderer);
}

add_light :: (using deferred_lighting: *Deferred_Lighting, position: Vector3, color: Vector3) -> light_index: s32, success: bool {
    if num_active_lights >= MAX_LIGHTS {
        log("Cannot add light: maximum of % lights reached", MAX_LIGHTS);
        return 0, false;
    }

    lights[num_active_lights] = .{position = position, color = color};
    index := num_active_lights;
    num_active_lights += 1;
    return index, true;
}

set_light_position :: (using deferred_lighting: *Deferred_Lighting, light_index: s32, position: Vector3) {
    lights[light_index].position = position;
}

set_light_color :: (using deferred_lighting: *Deferred_Lighting, light_index: s32, color: Vector3) {
    lights[light_index].color = color;
}
