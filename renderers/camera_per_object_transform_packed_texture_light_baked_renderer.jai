// auto-generated renderer for shader: Camera_Per_Object_Transform_Packed_Texture_Light_Baked
// do not edit manually.

#scope_file
Uniform_Bindings :: struct {
    camera_to_clip: Cached_Uniform(Matrix4);
    world_to_camera: Cached_Uniform(Matrix4);
    packed_textures: Cached_Uniform(GL_Texture_Unit);
    packed_texture_bounding_boxes: Cached_Uniform(GL_Texture_Unit);
    packed_texture_max_mip_level: Cached_Uniform(float32);
    camera_position: Cached_Uniform(Vector3);
    exposure: Cached_Uniform(float32);
    lightmap_textures: Cached_Uniform(GL_Texture_Unit);
    reflection_probe_cubemaps: Cached_Uniform(GL_Texture_Unit);
    reflection_probe_count: Cached_Uniform(s32);
    reflection_probe_max_mip: Cached_Uniform(float32);
    dynamic_point_light_count: Cached_Uniform(s32);
    use_light_volume: Cached_Uniform(bool);
    light_volume_coefficients: [9] Cached_Uniform(Vector3);
    dynamic_point_lights: [16] struct {
        position: Cached_Uniform(Vector3);
        color: Cached_Uniform(Vector3);
        intensity: Cached_Uniform(float32);
        range: Cached_Uniform(float32);
    };
    reflection_probes: [64] struct {
        position: Cached_Uniform(Vector3);
        influence_radius: Cached_Uniform(float32);
        average_brightness: Cached_Uniform(float32);
    };
    local_to_world_matrices: [1024] Cached_Uniform(Matrix4);
}
#scope_export


Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Renderer :: struct {
    using #as psr : Per_Shader_Renderer = .{max_num_elements_in_each_buffer = 100000};


    local_to_world_matrix_indices: Index_Pool(1024);

    local_to_world_index_buffer_gl_handle : GL_Buffer_Handle;


    uniform_bindings: Uniform_Bindings;

    positions_buffer_gl_handle: GL_Buffer_Handle;
    passthrough_normals_buffer_gl_handle: GL_Buffer_Handle;
    passthrough_tangents_buffer_gl_handle: GL_Buffer_Handle;
    passthrough_base_color_factors_buffer_gl_handle: GL_Buffer_Handle;
    passthrough_material_parameters_buffer_gl_handle: GL_Buffer_Handle;
    passthrough_alpha_parameters_buffer_gl_handle: GL_Buffer_Handle;
    passthrough_base_color_and_normal_texture_coordinates_buffer_gl_handle: GL_Buffer_Handle;
    passthrough_metallic_roughness_and_ambient_occlusion_texture_coordinates_buffer_gl_handle: GL_Buffer_Handle;
    passthrough_emissive_and_lightmap_texture_coordinates_buffer_gl_handle: GL_Buffer_Handle;
    passthrough_emissive_factors_buffer_gl_handle: GL_Buffer_Handle;
    passthrough_base_color_and_normal_texture_indices_buffer_gl_handle: GL_Buffer_Handle;
    passthrough_metallic_roughness_and_ambient_occlusion_texture_indices_buffer_gl_handle: GL_Buffer_Handle;
    passthrough_emissive_and_lightmap_texture_indices_buffer_gl_handle: GL_Buffer_Handle;


}


init :: (using renderer : *Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Renderer) -> bool {
    vertex_shader_source := #run read_entire_file(tprint("%../shaders/out/camera_per_object_transform_packed_texture_light_baked.vert", #filepath));
    fragment_shader_source := #run read_entire_file(tprint("%../shaders/out/camera_per_object_transform_packed_texture_light_baked.frag", #filepath));

    if !init(*renderer.psr, vertex_shader_source, fragment_shader_source, max_num_elements_in_each_buffer) return false;
    init_buffers_no_data(renderer);

    assert(init(*renderer.local_to_world_matrix_indices, reserved_count = 1));

    cache_uniform_bindings(renderer);
    for *matrix: renderer.uniform_bindings.local_to_world_matrices if !set_cached_uniform(renderer.shader_program_gl_handle, matrix, Matrix4_Identity) return false;

    return true;
}


deinit :: (using renderer : *Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Renderer) {
    renderer.uniform_bindings=.{};
    deinit(*local_to_world_matrix_indices);

    deinit(*psr);

    gl_delete_buffer(positions_buffer_gl_handle);
    gl_delete_buffer(passthrough_normals_buffer_gl_handle);
    gl_delete_buffer(passthrough_tangents_buffer_gl_handle);
    gl_delete_buffer(passthrough_base_color_factors_buffer_gl_handle);
    gl_delete_buffer(passthrough_material_parameters_buffer_gl_handle);
    gl_delete_buffer(passthrough_alpha_parameters_buffer_gl_handle);
    gl_delete_buffer(passthrough_base_color_and_normal_texture_coordinates_buffer_gl_handle);
    gl_delete_buffer(passthrough_metallic_roughness_and_ambient_occlusion_texture_coordinates_buffer_gl_handle);
    gl_delete_buffer(passthrough_emissive_and_lightmap_texture_coordinates_buffer_gl_handle);
    gl_delete_buffer(passthrough_emissive_factors_buffer_gl_handle);
    gl_delete_buffer(passthrough_base_color_and_normal_texture_indices_buffer_gl_handle);
    gl_delete_buffer(passthrough_metallic_roughness_and_ambient_occlusion_texture_indices_buffer_gl_handle);
    gl_delete_buffer(passthrough_emissive_and_lightmap_texture_indices_buffer_gl_handle);
    gl_delete_buffer(local_to_world_index_buffer_gl_handle);
}

// Refresh destinations after linking; existing owned CPU values survive a rebind.
cache_uniform_bindings :: (using renderer:*Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Renderer) {
    initialize_sampler_units:=uniform_bindings.packed_textures.binding.reference.program==0;
    rebind_cached_uniform(*uniform_bindings.camera_to_clip,shader_program_gl_handle,"camera_to_clip");
    rebind_cached_uniform(*uniform_bindings.world_to_camera,shader_program_gl_handle,"world_to_camera");
    rebind_cached_uniform(*uniform_bindings.packed_textures,shader_program_gl_handle,"packed_textures");
    rebind_cached_uniform(*uniform_bindings.packed_texture_bounding_boxes,shader_program_gl_handle,"packed_texture_bounding_boxes");
    rebind_cached_uniform(*uniform_bindings.packed_texture_max_mip_level,shader_program_gl_handle,"packed_texture_max_mip_level");
    rebind_cached_uniform(*uniform_bindings.camera_position,shader_program_gl_handle,"camera_position");
    rebind_cached_uniform(*uniform_bindings.exposure,shader_program_gl_handle,"exposure");
    rebind_cached_uniform(*uniform_bindings.lightmap_textures,shader_program_gl_handle,"lightmap_textures");
    rebind_cached_uniform(*uniform_bindings.reflection_probe_cubemaps,shader_program_gl_handle,"reflection_probe_cubemaps");
    rebind_cached_uniform(*uniform_bindings.reflection_probe_count,shader_program_gl_handle,"reflection_probe_count");
    rebind_cached_uniform(*uniform_bindings.reflection_probe_max_mip,shader_program_gl_handle,"reflection_probe_max_mip");
    rebind_cached_uniform(*uniform_bindings.dynamic_point_light_count,shader_program_gl_handle,"dynamic_point_light_count");
    rebind_cached_uniform(*uniform_bindings.use_light_volume,shader_program_gl_handle,"use_light_volume");
    for i:0..9-1 {
        rebind_cached_uniform_array_element(*uniform_bindings.light_volume_coefficients[i],shader_program_gl_handle,"light_volume_coefficients",cast(s32)i);
    }
    for i:0..16-1 {
        rebind_cached_uniform(*uniform_bindings.dynamic_point_lights[i].position,shader_program_gl_handle,tprint("dynamic_point_lights[%].position", i));
        rebind_cached_uniform(*uniform_bindings.dynamic_point_lights[i].color,shader_program_gl_handle,tprint("dynamic_point_lights[%].color", i));
        rebind_cached_uniform(*uniform_bindings.dynamic_point_lights[i].intensity,shader_program_gl_handle,tprint("dynamic_point_lights[%].intensity", i));
        rebind_cached_uniform(*uniform_bindings.dynamic_point_lights[i].range,shader_program_gl_handle,tprint("dynamic_point_lights[%].range", i));
    }
    for i:0..64-1 {
        rebind_cached_uniform(*uniform_bindings.reflection_probes[i].position,shader_program_gl_handle,tprint("reflection_probes[%].position", i));
        rebind_cached_uniform(*uniform_bindings.reflection_probes[i].influence_radius,shader_program_gl_handle,tprint("reflection_probes[%].influence_radius", i));
        rebind_cached_uniform(*uniform_bindings.reflection_probes[i].average_brightness,shader_program_gl_handle,tprint("reflection_probes[%].average_brightness", i));
    }
    for i:0..1024-1 {
        rebind_cached_uniform_array_element(*uniform_bindings.local_to_world_matrices[i],shader_program_gl_handle,"local_to_world_matrices",cast(s32)i);
    }
    if initialize_sampler_units {
    next_unit:GL_Texture_Unit;
    if gl_uniform_binding_is_valid(renderer.uniform_bindings.packed_textures.binding) { set_cached_uniform(shader_program_gl_handle,*renderer.uniform_bindings.packed_textures,next_unit); next_unit += 1; }
    if gl_uniform_binding_is_valid(renderer.uniform_bindings.packed_texture_bounding_boxes.binding) { set_cached_uniform(shader_program_gl_handle,*renderer.uniform_bindings.packed_texture_bounding_boxes,next_unit); next_unit += 1; }
    if gl_uniform_binding_is_valid(renderer.uniform_bindings.lightmap_textures.binding) { set_cached_uniform(shader_program_gl_handle,*renderer.uniform_bindings.lightmap_textures,next_unit); next_unit += 1; }
    if gl_uniform_binding_is_valid(renderer.uniform_bindings.reflection_probe_cubemaps.binding) { set_cached_uniform(shader_program_gl_handle,*renderer.uniform_bindings.reflection_probe_cubemaps,next_unit); next_unit += 1; }
    }
}

// Draws flush automatically. Call explicitly before a manual draw or native readback.
// A borrowed matrix view uploads values without copying ownership.
flush_uniforms :: (renderer:*Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Renderer, borrowed_local_to_world_matrices: []Cached_Uniform(Matrix4) = .[])->bool {
    if !set_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.local_to_world_matrices[0],Matrix4_Identity) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.camera_to_clip) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.world_to_camera) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.packed_textures) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.packed_texture_bounding_boxes) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.packed_texture_max_mip_level) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.camera_position) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.exposure) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.lightmap_textures) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.reflection_probe_cubemaps) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.reflection_probe_count) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.reflection_probe_max_mip) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.dynamic_point_light_count) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.use_light_volume) return false;
    for *cached_element_0: renderer.uniform_bindings.light_volume_coefficients {
        if !flush_cached_uniform(renderer.shader_program_gl_handle,cached_element_0) return false;
    }
    for *cached_element_0: renderer.uniform_bindings.dynamic_point_lights {
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.position) return false;
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.color) return false;
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.intensity) return false;
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.range) return false;
    }
    for *cached_element_0: renderer.uniform_bindings.reflection_probes {
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.position) return false;
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.influence_radius) return false;
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.average_brightness) return false;
    }
    if borrowed_local_to_world_matrices.count {
        if !flush_borrowed_local_to_world_matrices(renderer.shader_program_gl_handle,*renderer.uniform_bindings.local_to_world_matrices,borrowed_local_to_world_matrices) return false;
    } else {
        for *cached_element_1: renderer.uniform_bindings.local_to_world_matrices {
            if !flush_cached_uniform(renderer.shader_program_gl_handle,cached_element_1) return false;
        }
    }
    return true;
}

// Stage one owned value. Draws or flush_uniforms upload pending values.
set_uniform :: (renderer:*Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Renderer, uniform:*Cached_Uniform($T), value:T)->bool {
    return set_cached_uniform(renderer.shader_program_gl_handle,uniform,value);
}

bind_texture_to_unit_selected_by_sampler_uniform :: (renderer:*Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Renderer, sampler_uniform:*Cached_Uniform(GL_Texture_Unit), texture_handle:GL_Texture_Handle($Kind)) {
    // Binding a texture needs the current sampler unit before the draw flush.
    if !flush_cached_uniform(renderer.shader_program_gl_handle,sampler_uniform) return;
    if !gl_uniform_binding_is_valid(sampler_uniform.binding) return;
    gl_bind_texture_to_unit_selected_by_sampler_uniform(renderer.shader_program_gl_handle,gl_native_uniform_location(sampler_uniform.binding),texture_handle);
}



init_buffers_no_data :: (using apcr : *Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Renderer) { // todo change renderer name

    vertex_attribute_array_gl_handle = gl_create_vertex_array();
    gl_bind_vertex_array(vertex_attribute_array_gl_handle);


    generate_buffer_for_vertex_attribute(*local_to_world_index_buffer_gl_handle, u32, max_num_elements_in_each_buffer);
    init_vertex_attribute(shader_program_gl_handle, vertex_attribute_array_gl_handle, local_to_world_index_buffer_gl_handle, "local_to_world_index", 1, GL_UNSIGNED_INT, GL_FALSE, 0, null);



    index_buffer_gl_handle = gl_create_buffer();
    gl_bind_buffer_to_binding_target(GL_ELEMENT_ARRAY_BUFFER, index_buffer_gl_handle);
    // note: it's probably wrong to use  max_num_elements_in_each_buffer because as noted before the number of indices
    // could be larger than this value if we try and render all objects, but we won't care about that until it's a problem.
    gl_allocate_storage_for_buffer_bound_to_binding_target(GL_ELEMENT_ARRAY_BUFFER, size_of(u32) * max_num_elements_in_each_buffer, null, GL_DYNAMIC_DRAW);
    index_buffer_capacity_in_indices = cast(int) max_num_elements_in_each_buffer;
    // note: we don't have to init the vertex attribute for indices because they used in the shader program for rendering, they're just used during glDrawElements.

    generate_buffer_for_vertex_attribute(*positions_buffer_gl_handle, Vector3, max_num_elements_in_each_buffer);
    init_vertex_attribute(shader_program_gl_handle, vertex_attribute_array_gl_handle, positions_buffer_gl_handle, "position", 3, GL_FLOAT, GL_FALSE, 0, null);

    generate_buffer_for_vertex_attribute(*passthrough_normals_buffer_gl_handle, Vector3, max_num_elements_in_each_buffer);
    init_vertex_attribute(shader_program_gl_handle, vertex_attribute_array_gl_handle, passthrough_normals_buffer_gl_handle, "passthrough_normal", 3, GL_FLOAT, GL_FALSE, 0, null);

    generate_buffer_for_vertex_attribute(*passthrough_tangents_buffer_gl_handle, Vector4, max_num_elements_in_each_buffer);
    init_vertex_attribute(shader_program_gl_handle, vertex_attribute_array_gl_handle, passthrough_tangents_buffer_gl_handle, "passthrough_tangent", 4, GL_FLOAT, GL_FALSE, 0, null);

    generate_buffer_for_vertex_attribute(*passthrough_base_color_factors_buffer_gl_handle, Vector4, max_num_elements_in_each_buffer);
    init_vertex_attribute(shader_program_gl_handle, vertex_attribute_array_gl_handle, passthrough_base_color_factors_buffer_gl_handle, "passthrough_base_color_factor", 4, GL_FLOAT, GL_FALSE, 0, null);

    generate_buffer_for_vertex_attribute(*passthrough_material_parameters_buffer_gl_handle, Vector4, max_num_elements_in_each_buffer);
    init_vertex_attribute(shader_program_gl_handle, vertex_attribute_array_gl_handle, passthrough_material_parameters_buffer_gl_handle, "passthrough_material_parameters", 4, GL_FLOAT, GL_FALSE, 0, null);

    generate_buffer_for_vertex_attribute(*passthrough_alpha_parameters_buffer_gl_handle, Vector2, max_num_elements_in_each_buffer);
    init_vertex_attribute(shader_program_gl_handle, vertex_attribute_array_gl_handle, passthrough_alpha_parameters_buffer_gl_handle, "passthrough_alpha_parameters", 2, GL_FLOAT, GL_FALSE, 0, null);

    generate_buffer_for_vertex_attribute(*passthrough_base_color_and_normal_texture_coordinates_buffer_gl_handle, Vector4, max_num_elements_in_each_buffer);
    init_vertex_attribute(shader_program_gl_handle, vertex_attribute_array_gl_handle, passthrough_base_color_and_normal_texture_coordinates_buffer_gl_handle, "passthrough_base_color_and_normal_texture_coordinates", 4, GL_FLOAT, GL_FALSE, 0, null);

    generate_buffer_for_vertex_attribute(*passthrough_metallic_roughness_and_ambient_occlusion_texture_coordinates_buffer_gl_handle, Vector4, max_num_elements_in_each_buffer);
    init_vertex_attribute(shader_program_gl_handle, vertex_attribute_array_gl_handle, passthrough_metallic_roughness_and_ambient_occlusion_texture_coordinates_buffer_gl_handle, "passthrough_metallic_roughness_and_ambient_occlusion_texture_coordinates", 4, GL_FLOAT, GL_FALSE, 0, null);

    generate_buffer_for_vertex_attribute(*passthrough_emissive_and_lightmap_texture_coordinates_buffer_gl_handle, Vector4, max_num_elements_in_each_buffer);
    init_vertex_attribute(shader_program_gl_handle, vertex_attribute_array_gl_handle, passthrough_emissive_and_lightmap_texture_coordinates_buffer_gl_handle, "passthrough_emissive_and_lightmap_texture_coordinates", 4, GL_FLOAT, GL_FALSE, 0, null);

    generate_buffer_for_vertex_attribute(*passthrough_emissive_factors_buffer_gl_handle, Vector3, max_num_elements_in_each_buffer);
    init_vertex_attribute(shader_program_gl_handle, vertex_attribute_array_gl_handle, passthrough_emissive_factors_buffer_gl_handle, "passthrough_emissive_factor", 3, GL_FLOAT, GL_FALSE, 0, null);

    generate_buffer_for_vertex_attribute(*passthrough_base_color_and_normal_texture_indices_buffer_gl_handle, [4] u32, max_num_elements_in_each_buffer);
    init_vertex_attribute(shader_program_gl_handle, vertex_attribute_array_gl_handle, passthrough_base_color_and_normal_texture_indices_buffer_gl_handle, "passthrough_base_color_and_normal_texture_indices", 4, GL_UNSIGNED_INT, GL_FALSE, 0, null);

    generate_buffer_for_vertex_attribute(*passthrough_metallic_roughness_and_ambient_occlusion_texture_indices_buffer_gl_handle, [4] u32, max_num_elements_in_each_buffer);
    init_vertex_attribute(shader_program_gl_handle, vertex_attribute_array_gl_handle, passthrough_metallic_roughness_and_ambient_occlusion_texture_indices_buffer_gl_handle, "passthrough_metallic_roughness_and_ambient_occlusion_texture_indices", 4, GL_UNSIGNED_INT, GL_FALSE, 0, null);

    generate_buffer_for_vertex_attribute(*passthrough_emissive_and_lightmap_texture_indices_buffer_gl_handle, [4] u32, max_num_elements_in_each_buffer);
    init_vertex_attribute(shader_program_gl_handle, vertex_attribute_array_gl_handle, passthrough_emissive_and_lightmap_texture_indices_buffer_gl_handle, "passthrough_emissive_and_lightmap_texture_indices", 4, GL_UNSIGNED_INT, GL_FALSE, 0, null);



	gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, 0);
}

// todo ability to specify the transform matrix upon buffering?
buffer_object :: (
        using renderer: *Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Renderer,
        indices : [] u32,
        positions : [] Vector3,
        normals : [] Vector3,
        tangents : [] Vector4,
        base_color_factors : [] Vector4,
        material_parameters : [] Vector4,
        alpha_parameters : [] Vector2,
        base_color_and_normal_texture_coordinates : [] Vector4,
        metallic_roughness_and_ambient_occlusion_texture_coordinates : [] Vector4,
        emissive_and_lightmap_texture_coordinates : [] Vector4,
        emissive_factors : [] Vector3,
        base_color_and_normal_texture_indices : [] [4] u32,
        metallic_roughness_and_ambient_occlusion_texture_indices : [] [4] u32,
        emissive_and_lightmap_texture_indices : [] [4] u32,

        budgeter: *GL_Budgeter = null

        ) -> object_index: u32, local_to_world_index: u32, success: bool {

    /*
    note: we use the positions as count, becaues that is the actual data that needs to be in the buffer
    the indices use duplicates sometimes to refer to the same vertex multiple times.
    */
    length := positions.count;
    if length == 0 { return 0, 0, false; }
    index, success := allocate_buffered_object(*renderer.psr, cast(u32) length, indices);
    if !success {
        log("ran out of virtual memory");
        return 0, 0, false;
    }

    ltw_index_we_used, ltw_success := alloc_index(*local_to_world_matrix_indices);
    if !ltw_success {
        log("ran out of local_to_world matrix slots");
        unbuffer_object(*renderer.psr, index);
        return 0, 0, false;
    }
    if !set_cached_uniform(shader_program_gl_handle, *uniform_bindings.local_to_world_matrices[ltw_index_we_used], Matrix4_Identity) {
        free_index(*local_to_world_matrix_indices, ltw_index_we_used);
        unbuffer_object(*renderer.psr, index);
        return 0, 0, false;
    }



    gl_bind_vertex_array(vertex_attribute_array_gl_handle);


    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, positions_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(budgeter, GL_ARRAY_BUFFER, index * size_of(Vector3), positions.count * size_of(Vector3), positions.data);



    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_normals_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(budgeter, GL_ARRAY_BUFFER, index * size_of(Vector3), normals.count * size_of(Vector3), normals.data);



    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_tangents_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(budgeter, GL_ARRAY_BUFFER, index * size_of(Vector4), tangents.count * size_of(Vector4), tangents.data);



    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_base_color_factors_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(budgeter, GL_ARRAY_BUFFER, index * size_of(Vector4), base_color_factors.count * size_of(Vector4), base_color_factors.data);



    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_material_parameters_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(budgeter, GL_ARRAY_BUFFER, index * size_of(Vector4), material_parameters.count * size_of(Vector4), material_parameters.data);



    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_alpha_parameters_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(budgeter, GL_ARRAY_BUFFER, index * size_of(Vector2), alpha_parameters.count * size_of(Vector2), alpha_parameters.data);



    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_base_color_and_normal_texture_coordinates_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(budgeter, GL_ARRAY_BUFFER, index * size_of(Vector4), base_color_and_normal_texture_coordinates.count * size_of(Vector4), base_color_and_normal_texture_coordinates.data);



    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_metallic_roughness_and_ambient_occlusion_texture_coordinates_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(budgeter, GL_ARRAY_BUFFER, index * size_of(Vector4), metallic_roughness_and_ambient_occlusion_texture_coordinates.count * size_of(Vector4), metallic_roughness_and_ambient_occlusion_texture_coordinates.data);



    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_emissive_and_lightmap_texture_coordinates_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(budgeter, GL_ARRAY_BUFFER, index * size_of(Vector4), emissive_and_lightmap_texture_coordinates.count * size_of(Vector4), emissive_and_lightmap_texture_coordinates.data);



    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_emissive_factors_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(budgeter, GL_ARRAY_BUFFER, index * size_of(Vector3), emissive_factors.count * size_of(Vector3), emissive_factors.data);



    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_base_color_and_normal_texture_indices_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(budgeter, GL_ARRAY_BUFFER, index * size_of([4] u32), base_color_and_normal_texture_indices.count * size_of([4] u32), base_color_and_normal_texture_indices.data);



    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_metallic_roughness_and_ambient_occlusion_texture_indices_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(budgeter, GL_ARRAY_BUFFER, index * size_of([4] u32), metallic_roughness_and_ambient_occlusion_texture_indices.count * size_of([4] u32), metallic_roughness_and_ambient_occlusion_texture_indices.data);



    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_emissive_and_lightmap_texture_indices_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(budgeter, GL_ARRAY_BUFFER, index * size_of([4] u32), emissive_and_lightmap_texture_indices.count * size_of([4] u32), emissive_and_lightmap_texture_indices.data);


    local_to_world_indices: [..] u32;
    for 0..positions.count-1 array_add(*local_to_world_indices, ltw_index_we_used);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, local_to_world_index_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(budgeter, GL_ARRAY_BUFFER, index * size_of(u32), local_to_world_indices.count * size_of(u32), local_to_world_indices.data, .COPY);

    array_free(local_to_world_indices);


    gl_unbind_vertex_array();

    return index, ltw_index_we_used, true;
}

/*

so this function is kinda sketchy right now, you can only rebuffer an object if it takes up the exact same size,
if you're rebuffering things and using up more space then you did before you'll start having undefined behavior in rendering and things
will go off the rails.

*/
rebuffer_object :: (using renderer : *Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Renderer, renderable : $T/interface Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Renderable) {

    gl_bind_vertex_array(vertex_attribute_array_gl_handle);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, positions_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, renderable.object_index * size_of(Vector3), renderable.positions.count * size_of(Vector3), renderable.positions.data);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_normals_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, renderable.object_index * size_of(Vector3), renderable.normals.count * size_of(Vector3), renderable.normals.data);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_tangents_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, renderable.object_index * size_of(Vector4), renderable.tangents.count * size_of(Vector4), renderable.tangents.data);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_base_color_factors_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, renderable.object_index * size_of(Vector4), renderable.base_color_factors.count * size_of(Vector4), renderable.base_color_factors.data);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_material_parameters_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, renderable.object_index * size_of(Vector4), renderable.material_parameters.count * size_of(Vector4), renderable.material_parameters.data);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_alpha_parameters_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, renderable.object_index * size_of(Vector2), renderable.alpha_parameters.count * size_of(Vector2), renderable.alpha_parameters.data);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_base_color_and_normal_texture_coordinates_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, renderable.object_index * size_of(Vector4), renderable.base_color_and_normal_texture_coordinates.count * size_of(Vector4), renderable.base_color_and_normal_texture_coordinates.data);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_metallic_roughness_and_ambient_occlusion_texture_coordinates_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, renderable.object_index * size_of(Vector4), renderable.metallic_roughness_and_ambient_occlusion_texture_coordinates.count * size_of(Vector4), renderable.metallic_roughness_and_ambient_occlusion_texture_coordinates.data);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_emissive_and_lightmap_texture_coordinates_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, renderable.object_index * size_of(Vector4), renderable.emissive_and_lightmap_texture_coordinates.count * size_of(Vector4), renderable.emissive_and_lightmap_texture_coordinates.data);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_emissive_factors_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, renderable.object_index * size_of(Vector3), renderable.emissive_factors.count * size_of(Vector3), renderable.emissive_factors.data);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_base_color_and_normal_texture_indices_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, renderable.object_index * size_of([4] u32), renderable.base_color_and_normal_texture_indices.count * size_of([4] u32), renderable.base_color_and_normal_texture_indices.data);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_metallic_roughness_and_ambient_occlusion_texture_indices_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, renderable.object_index * size_of([4] u32), renderable.metallic_roughness_and_ambient_occlusion_texture_indices.count * size_of([4] u32), renderable.metallic_roughness_and_ambient_occlusion_texture_indices.data);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_emissive_and_lightmap_texture_indices_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, renderable.object_index * size_of([4] u32), renderable.emissive_and_lightmap_texture_indices.count * size_of([4] u32), renderable.emissive_and_lightmap_texture_indices.data);


    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, 0);
    gl_unbind_vertex_array();
}

// Indices are relative to this buffered object's first vertex.
update_object_indices :: (renderer : *Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Renderer, object_index : u32, indices : [] u32) -> bool {
    return update_object_indices(*renderer.psr, object_index, indices);
}

update_object_indices :: (renderer : *Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Renderer, renderable : $T/interface Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Renderable, indices : [] u32) -> bool {
    return update_object_indices(renderer, renderable.object_index, indices);
}

queue_render :: (renderer : *Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Renderer, object_index : u32) {
    queue_render(*renderer.psr, object_index);
}


// Custom passes borrow this owner's authoritative cached values. Native upload
// needs contiguous matrices; stage only this temporary upload, never a second store.
upload_local_to_world_matrices_to_bound_shader_program :: (renderer: *Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Renderer) -> bool {
    if gl_state.bound_shader_program == renderer.shader_program_gl_handle return flush_uniforms(renderer);
    if !set_cached_uniform(renderer.shader_program_gl_handle, *renderer.uniform_bindings.local_to_world_matrices[0], Matrix4_Identity) return false;
    count := renderer.local_to_world_matrix_indices.current_index;
    matrices := NewArray(count, Matrix4,, allocator = temp);
    for i: 0..count-1 matrices[i] = renderer.uniform_bindings.local_to_world_matrices[i].value;
    return gl_upload_matrix_array_to_bound_shader_program("local_to_world_matrices", matrices);
}

set_local_to_world_matrix :: (renderer: *Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Renderer, renderable: Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Renderable, matrix: Matrix4) {
    index := renderable.local_to_world_index;
    if index == 0 {
        set_cached_uniform(renderer.shader_program_gl_handle, *renderer.uniform_bindings.local_to_world_matrices[0], Matrix4_Identity);
        return;
    }
    if index_is_allocated(*renderer.local_to_world_matrix_indices, index)
        set_cached_uniform(renderer.shader_program_gl_handle, *renderer.uniform_bindings.local_to_world_matrices[index], matrix);
}

render :: (using renderer : *Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Renderer, primitive_mode: GL_Primitive_Topology = .TRIANGLES) {

    // todo think about if we should be using temporary storage.

    gl_bind_shader_program(shader_program_gl_handle);



    gl_bind_vertex_array(vertex_attribute_array_gl_handle);
    index_count := prepare_index_buffer_for_queued_objects(*renderer.psr);
    if !flush_uniforms(renderer) {gl_unbind_vertex_array();gl_unbind_shader_program();return;}
    gl_draw_indexed_vertices_from_bound_vertex_array(
        primitive_mode,
        index_count,
        GL_UNSIGNED_INT,
        cast(*void) 0);
    array_reset(*object_indices_to_render_this_frame);

    gl_unbind_vertex_array();
    gl_unbind_shader_program();
}


Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Renderable :: struct {
    indices : [..] u32;
    object_index : u32;

    local_to_world_index : u32;

    positions: [..] Vector3;
    normals: [..] Vector3;
    tangents: [..] Vector4;
    base_color_factors: [..] Vector4;
    material_parameters: [..] Vector4;
    alpha_parameters: [..] Vector2;
    base_color_and_normal_texture_coordinates: [..] Vector4;
    metallic_roughness_and_ambient_occlusion_texture_coordinates: [..] Vector4;
    emissive_and_lightmap_texture_coordinates: [..] Vector4;
    emissive_factors: [..] Vector3;
    base_color_and_normal_texture_indices: [..] [4] u32;
    metallic_roughness_and_ambient_occlusion_texture_indices: [..] [4] u32;
    emissive_and_lightmap_texture_indices: [..] [4] u32;

}


Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Geometry :: struct {
    indices : [..] u32;
    positions: [..] Vector3;
    normals: [..] Vector3;
    tangents: [..] Vector4;
    base_color_factors: [..] Vector4;
    material_parameters: [..] Vector4;
    alpha_parameters: [..] Vector2;
    base_color_and_normal_texture_coordinates: [..] Vector4;
    metallic_roughness_and_ambient_occlusion_texture_coordinates: [..] Vector4;
    emissive_and_lightmap_texture_coordinates: [..] Vector4;
    emissive_factors: [..] Vector3;
    base_color_and_normal_texture_indices: [..] [4] u32;
    metallic_roughness_and_ambient_occlusion_texture_indices: [..] [4] u32;
    emissive_and_lightmap_texture_indices: [..] [4] u32;
}

assign_geometry_copy :: (renderable: *Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Renderable, geometry: $T/interface Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Geometry) {
    array_copy(*renderable.indices, geometry.indices);
    array_copy(*renderable.positions, geometry.positions);
    array_copy(*renderable.normals, geometry.normals);
    array_copy(*renderable.tangents, geometry.tangents);
    array_copy(*renderable.base_color_factors, geometry.base_color_factors);
    array_copy(*renderable.material_parameters, geometry.material_parameters);
    array_copy(*renderable.alpha_parameters, geometry.alpha_parameters);
    array_copy(*renderable.base_color_and_normal_texture_coordinates, geometry.base_color_and_normal_texture_coordinates);
    array_copy(*renderable.metallic_roughness_and_ambient_occlusion_texture_coordinates, geometry.metallic_roughness_and_ambient_occlusion_texture_coordinates);
    array_copy(*renderable.emissive_and_lightmap_texture_coordinates, geometry.emissive_and_lightmap_texture_coordinates);
    array_copy(*renderable.emissive_factors, geometry.emissive_factors);
    array_copy(*renderable.base_color_and_normal_texture_indices, geometry.base_color_and_normal_texture_indices);
    array_copy(*renderable.metallic_roughness_and_ambient_occlusion_texture_indices, geometry.metallic_roughness_and_ambient_occlusion_texture_indices);
    array_copy(*renderable.emissive_and_lightmap_texture_indices, geometry.emissive_and_lightmap_texture_indices);
}

assign_geometry :: (renderable: *Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Renderable, geometry: $T/interface Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Geometry) {
    renderable.indices = geometry.indices;
    renderable.positions = geometry.positions;
    renderable.normals = geometry.normals;
    renderable.tangents = geometry.tangents;
    renderable.base_color_factors = geometry.base_color_factors;
    renderable.material_parameters = geometry.material_parameters;
    renderable.alpha_parameters = geometry.alpha_parameters;
    renderable.base_color_and_normal_texture_coordinates = geometry.base_color_and_normal_texture_coordinates;
    renderable.metallic_roughness_and_ambient_occlusion_texture_coordinates = geometry.metallic_roughness_and_ambient_occlusion_texture_coordinates;
    renderable.emissive_and_lightmap_texture_coordinates = geometry.emissive_and_lightmap_texture_coordinates;
    renderable.emissive_factors = geometry.emissive_factors;
    renderable.base_color_and_normal_texture_indices = geometry.base_color_and_normal_texture_indices;
    renderable.metallic_roughness_and_ambient_occlusion_texture_indices = geometry.metallic_roughness_and_ambient_occlusion_texture_indices;
    renderable.emissive_and_lightmap_texture_indices = geometry.emissive_and_lightmap_texture_indices;
}


deinit :: (renderable: *Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Renderable) {
    array_free(renderable.indices);
    array_free(renderable.positions);
    array_free(renderable.normals);
    array_free(renderable.tangents);
    array_free(renderable.base_color_factors);
    array_free(renderable.material_parameters);
    array_free(renderable.alpha_parameters);
    array_free(renderable.base_color_and_normal_texture_coordinates);
    array_free(renderable.metallic_roughness_and_ambient_occlusion_texture_coordinates);
    array_free(renderable.emissive_and_lightmap_texture_coordinates);
    array_free(renderable.emissive_factors);
    array_free(renderable.base_color_and_normal_texture_indices);
    array_free(renderable.metallic_roughness_and_ambient_occlusion_texture_indices);
    array_free(renderable.emissive_and_lightmap_texture_indices);
}

/*

so deinit exists but also unbuffer object exists, the difference is that deinit takes in a renderable and frees its CPU-side arrays and resets its transform slot, whereas unbuffer_object only frees the GPU-side virtual allocation, leaving the CPU data intact for potential re-buffering later.

*/
deinit :: (renderable: *Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Renderable, renderer: *Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Renderer) {
    unbuffer_object(*renderer.psr, renderable.object_index);
    if free_index(*renderer.local_to_world_matrix_indices, renderable.local_to_world_index) set_cached_uniform(renderer.shader_program_gl_handle, *renderer.uniform_bindings.local_to_world_matrices[renderable.local_to_world_index], Matrix4_Identity);
    renderable.local_to_world_index = 0;
    renderable.object_index = 0;
    array_free(renderable.indices);
    array_free(renderable.positions);
    array_free(renderable.normals);
    array_free(renderable.tangents);
    array_free(renderable.base_color_factors);
    array_free(renderable.material_parameters);
    array_free(renderable.alpha_parameters);
    array_free(renderable.base_color_and_normal_texture_coordinates);
    array_free(renderable.metallic_roughness_and_ambient_occlusion_texture_coordinates);
    array_free(renderable.emissive_and_lightmap_texture_coordinates);
    array_free(renderable.emissive_factors);
    array_free(renderable.base_color_and_normal_texture_indices);
    array_free(renderable.metallic_roughness_and_ambient_occlusion_texture_indices);
    array_free(renderable.emissive_and_lightmap_texture_indices);
}


buffer_object :: (
    using renderer : *Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Renderer,
    renderable : *$T/interface Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Renderable,
    budgeter: *GL_Budgeter = null,
) -> success: bool {


    object_index, local_to_world_index, success := buffer_object(renderer,
            renderable.indices,

            renderable.positions,
            renderable.normals,
            renderable.tangents,
            renderable.base_color_factors,
            renderable.material_parameters,
            renderable.alpha_parameters,
            renderable.base_color_and_normal_texture_coordinates,
            renderable.metallic_roughness_and_ambient_occlusion_texture_coordinates,
            renderable.emissive_and_lightmap_texture_coordinates,
            renderable.emissive_factors,
            renderable.base_color_and_normal_texture_indices,
            renderable.metallic_roughness_and_ambient_occlusion_texture_indices,
            renderable.emissive_and_lightmap_texture_indices,
            budgeter
    );

    if success {
        renderable.object_index = object_index;
        renderable.local_to_world_index = local_to_world_index;

    };
    return success;
}


unbuffer_object :: (renderer: *Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Renderer, renderable: *Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Renderable) {
    unbuffer_object(*renderer.psr, renderable.object_index);
    if free_index(*renderer.local_to_world_matrix_indices, renderable.local_to_world_index) set_cached_uniform(renderer.shader_program_gl_handle, *renderer.uniform_bindings.local_to_world_matrices[renderable.local_to_world_index], Matrix4_Identity);
    renderable.local_to_world_index = 0;
    renderable.object_index = 0;
}


queue_render :: (using renderer: *Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Renderer, renderable: Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Renderable) {
    queue_render(*renderer.psr, renderable.object_index);
}
