#import "Basic";
#import "GL";
#import "Math";
#import "stb_image";

#import "tbx/assets";

Cubemap :: struct {
    texture_gl_handle: GL_Texture_Handle(.TEXTURE_CUBE_MAP);
}

Skybox_Renderer :: struct {
    shader_program_gl_handle: GL_Shader_Program_Handle;
    vertex_array_gl_handle: GL_Vertex_Array_Handle;
    position_buffer_gl_handle: GL_Buffer_Handle;

    world_to_camera_uniform_location: GL_Uniform_Location(Matrix4);
    camera_to_clip_uniform_location: GL_Uniform_Location(Matrix4);
    skybox_cubemap_uniform_location: GL_Uniform_Location(GL_Texture_Unit);
    exposure_uniform_location: GL_Uniform_Location(float32);
}

/*
upload six tightly-packed, linear RGB float faces in OpenGL cubemap order:
+X, -X, +Y, -Y, +Z, -Z. Preserve the generated float32 values on the GPU;
this preserves the generated HDR values without half-float quantization.
*/
create_cubemap_rgb32f :: (face_size: s32, face_pixels: [6] *float32) -> Cubemap {
    assert(face_size > 0, "Cubemap face size must be positive");
    for pixels: face_pixels assert(pixels != null, "Cubemap face pixels must not be null");

    result: Cubemap;
    result.texture_gl_handle = gl_create_texture(.TEXTURE_CUBE_MAP);
    gl_bind_texture_to_binding_target_of_active_texture_unit(.TEXTURE_CUBE_MAP, result.texture_gl_handle);
    gl_set_integer_pixel_storage_parameter(GL_UNPACK_ALIGNMENT, 4);

    for pixels, face_index: face_pixels {
        face_target := GL_TEXTURE_CUBE_MAP_POSITIVE_X + cast(GLenum) face_index;
        gl_define_texture_2d_image_for_active_texture_unit(
            face_target,
            0,
            GL_RGB32F,
            xx face_size,
            xx face_size,
            0,
            GL_RGB,
            GL_FLOAT,
            pixels,
        );
    }

    gl_set_integer_parameter_for_texture_bound_to_binding_target_of_active_texture_unit(GL_TEXTURE_CUBE_MAP, GL_TEXTURE_MIN_FILTER, GL_LINEAR_MIPMAP_LINEAR);
    gl_set_integer_parameter_for_texture_bound_to_binding_target_of_active_texture_unit(GL_TEXTURE_CUBE_MAP, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
    gl_set_integer_parameter_for_texture_bound_to_binding_target_of_active_texture_unit(GL_TEXTURE_CUBE_MAP, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
    gl_set_integer_parameter_for_texture_bound_to_binding_target_of_active_texture_unit(GL_TEXTURE_CUBE_MAP, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
    gl_set_integer_parameter_for_texture_bound_to_binding_target_of_active_texture_unit(GL_TEXTURE_CUBE_MAP, GL_TEXTURE_WRAP_R, GL_CLAMP_TO_EDGE);
    gl_generate_mipmap_levels_for_texture_bound_to_binding_target_of_active_texture_unit(GL_TEXTURE_CUBE_MAP);
    gl_unbind_texture_from_binding_target_of_active_texture_unit(.TEXTURE_CUBE_MAP);

    return result;
}

deinit :: (cubemap: *Cubemap) {
    if cubemap.texture_gl_handle.value != 0 {
        gl_delete_texture(cubemap.texture_gl_handle);
        cubemap.texture_gl_handle = .{};
    }
}

load_cubemap :: (
    positive_x: string,
    negative_x: string,
    positive_y: string,
    negative_y: string,
    positive_z: string,
    negative_z: string
) -> Cubemap, bool {
    result: Cubemap;

    face_paths := string.[
        positive_x,
        negative_x,
        positive_y,
        negative_y,
        positive_z,
        negative_z,
    ];

    gl_set_integer_pixel_storage_parameter(GL_UNPACK_ALIGNMENT, 1);
    stbi_set_flip_vertically_on_load(0);

    result.texture_gl_handle = gl_create_texture(.TEXTURE_CUBE_MAP);
    gl_bind_texture_to_binding_target_of_active_texture_unit(.TEXTURE_CUBE_MAP, result.texture_gl_handle);

    for face_path, face_index: face_paths {
        image_loaded, image_data := load_asset(face_path);
        if !image_loaded {
            log_error("Failed to load cubemap face: %", face_path);
            gl_unbind_texture_from_binding_target_of_active_texture_unit(.TEXTURE_CUBE_MAP);
            return result, false;
        }

        w, h, channels: s32;
        pixels := stbi_load_from_memory(image_data.data, xx image_data.count, *w, *h, *channels, 4);
        if pixels == null {
            log_error("Failed to decode cubemap face: %", face_path);
            gl_unbind_texture_from_binding_target_of_active_texture_unit(.TEXTURE_CUBE_MAP);
            return result, false;
        }

        face_target := GL_TEXTURE_CUBE_MAP_POSITIVE_X + cast(GLenum) face_index;
        gl_define_texture_2d_image_for_active_texture_unit(face_target, 0, GL_RGBA8, xx w, xx h, 0, GL_RGBA, GL_UNSIGNED_BYTE, pixels);
        stbi_image_free(pixels);
    }

    gl_set_integer_parameter_for_texture_bound_to_binding_target_of_active_texture_unit(GL_TEXTURE_CUBE_MAP, GL_TEXTURE_MIN_FILTER, GL_LINEAR_MIPMAP_LINEAR);
    gl_set_integer_parameter_for_texture_bound_to_binding_target_of_active_texture_unit(GL_TEXTURE_CUBE_MAP, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
    gl_set_integer_parameter_for_texture_bound_to_binding_target_of_active_texture_unit(GL_TEXTURE_CUBE_MAP, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
    gl_set_integer_parameter_for_texture_bound_to_binding_target_of_active_texture_unit(GL_TEXTURE_CUBE_MAP, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
    gl_set_integer_parameter_for_texture_bound_to_binding_target_of_active_texture_unit(GL_TEXTURE_CUBE_MAP, GL_TEXTURE_WRAP_R, GL_CLAMP_TO_EDGE);
    gl_generate_mipmap_levels_for_texture_bound_to_binding_target_of_active_texture_unit(GL_TEXTURE_CUBE_MAP);

    gl_unbind_texture_from_binding_target_of_active_texture_unit(.TEXTURE_CUBE_MAP);
    gl_set_integer_pixel_storage_parameter(GL_UNPACK_ALIGNMENT, 4);

    return result, true;
}

load_nature_cubemap :: () -> Cubemap, bool {
    cubemap, success := load_cubemap(
        "data/cubemaps/nature/posx.jpg",
        "data/cubemaps/nature/negx.jpg",
        "data/cubemaps/nature/posy.jpg",
        "data/cubemaps/nature/negy.jpg",
        "data/cubemaps/nature/posz.jpg",
        "data/cubemaps/nature/negz.jpg"
    );
    return cubemap, success;
}

init :: (using renderer: *Skybox_Renderer) {
    vertex_shader_source := #run read_entire_file(tprint("%../shaders/out/skybox.vert", #filepath));
    fragment_shader_source := #run read_entire_file(tprint("%../shaders/out/skybox.frag", #filepath));

    shader_program_handle, success := create_shader_program(vertex_shader_source, fragment_shader_source);
    assert(success, "Failed to create skybox shader program");
    shader_program_gl_handle = shader_program_handle;

    world_to_camera_uniform_location.value = gl_get_uniform_location_in_shader_program(shader_program_gl_handle, "world_to_camera");
    camera_to_clip_uniform_location.value = gl_get_uniform_location_in_shader_program(shader_program_gl_handle, "camera_to_clip");
    skybox_cubemap_uniform_location.value = gl_get_uniform_location_in_shader_program(shader_program_gl_handle, "skybox_cubemap");
    exposure_uniform_location.value = gl_get_uniform_location_in_shader_program(shader_program_gl_handle, "exposure");

    vertices := Vector3.[
        .{-1,  1, -1}, .{-1, -1, -1}, .{ 1, -1, -1}, .{ 1, -1, -1}, .{ 1,  1, -1}, .{-1,  1, -1},
        .{-1, -1,  1}, .{-1, -1, -1}, .{-1,  1, -1}, .{-1,  1, -1}, .{-1,  1,  1}, .{-1, -1,  1},
        .{ 1, -1, -1}, .{ 1, -1,  1}, .{ 1,  1,  1}, .{ 1,  1,  1}, .{ 1,  1, -1}, .{ 1, -1, -1},
        .{-1, -1,  1}, .{-1,  1,  1}, .{ 1,  1,  1}, .{ 1,  1,  1}, .{ 1, -1,  1}, .{-1, -1,  1},
        .{-1,  1, -1}, .{ 1,  1, -1}, .{ 1,  1,  1}, .{ 1,  1,  1}, .{-1,  1,  1}, .{-1,  1, -1},
        .{-1, -1, -1}, .{-1, -1,  1}, .{ 1, -1, -1}, .{ 1, -1, -1}, .{-1, -1,  1}, .{ 1, -1,  1},
    ];

    vertex_array_gl_handle = gl_create_vertex_array();
    gl_bind_vertex_array(vertex_array_gl_handle);

    position_buffer_gl_handle = gl_create_buffer();
    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, position_buffer_gl_handle);
    gl_allocate_storage_for_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, vertices.count * size_of(Vector3), vertices.data, GL_STATIC_DRAW);

    position_location := gl_get_vertex_attribute_location_in_shader_program(shader_program_gl_handle, "position");
    gl_enable_vertex_attribute_array(xx position_location);
    gl_define_vertex_attribute_pointer(xx position_location, 3, GL_FLOAT, GL_FALSE, 0, null);

    gl_unbind_vertex_array();
}

render_skybox :: (
    using renderer: *Skybox_Renderer,
    cubemap: Cubemap,
    world_to_camera: Matrix4,
    camera_to_clip: Matrix4,
    exposure: float32 = 1.0,
) {
    view_without_translation := world_to_camera;
    view_without_translation.coef[0][3] = 0;
    view_without_translation.coef[1][3] = 0;
    view_without_translation.coef[2][3] = 0;

    gl_set_depth_test_pass_condition(.LESS_OR_EQUAL);
    gl_set_depth_writes(GL_FALSE);

    gl_bind_shader_program(shader_program_gl_handle);
    gl_set_uniform_on_bound_shader_program(world_to_camera_uniform_location, view_without_translation);
    gl_set_uniform_on_bound_shader_program(camera_to_clip_uniform_location, camera_to_clip);
    gl_set_uniform_on_bound_shader_program(skybox_cubemap_uniform_location, 2);
    gl_set_uniform_on_bound_shader_program(exposure_uniform_location, exposure);

    gl_set_active_texture_unit(2);
    gl_bind_texture_to_binding_target_of_active_texture_unit(.TEXTURE_CUBE_MAP, cubemap.texture_gl_handle);

    gl_bind_vertex_array(vertex_array_gl_handle);
    gl_draw_vertices_from_bound_vertex_array(.TRIANGLES, 0, 36);
    gl_unbind_vertex_array();

    gl_unbind_shader_program();
    gl_set_depth_writes(GL_TRUE);
    gl_set_depth_test_pass_condition(.LESS);
}

deinit :: (using renderer: *Skybox_Renderer) {
    gl_delete_shader_program(shader_program_gl_handle);
    gl_delete_vertex_array(vertex_array_gl_handle);
    gl_delete_buffer(position_buffer_gl_handle);
}
