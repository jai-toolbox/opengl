// auto-generated renderer for shader: Camera_Per_Object_Transform_Packed_Texture_Light_Baked
// do not edit manually.

#scope_file
vertex_source :: #import "tbx/virtual_gpu_rendering/shaders/light_baked_surface";
fragment_source :: #import "tbx/virtual_gpu_rendering/shaders/light_baked_lighting";
#scope_export
Camera_Per_Object_Transform_Packed_Texture_Light_Baked_original_vertex_shader :: vertex_source.light_baked_vertex_shader;
Camera_Per_Object_Transform_Packed_Texture_Light_Baked_original_fragment_shader :: fragment_source.light_baked_fragment_shader;

#scope_file
Uniform_Bindings :: struct {
    camera_to_clip: Cached_Uniform(Matrix4);
    world_to_camera: Cached_Uniform(Matrix4);
    camera_position: Cached_Uniform(Vector3);
    packed_textures: Cached_Uniform(GL_Texture_Unit);
    packed_texture_bounding_boxes: Cached_Uniform(GL_Texture_Unit);
    exposure: Cached_Uniform(float32);
    local_to_world_matrices: [1024] Cached_Uniform(Matrix4);
    packed_texture_max_mip_level: Cached_Uniform(float32);
    lightmap_textures: Cached_Uniform(GL_Texture_Unit);
    reflection_probe_cubemaps: Cached_Uniform(GL_Texture_Unit);
    reflection_probes: [64] struct {
        position: Cached_Uniform(Vector3);
        influence_radius: Cached_Uniform(float32);
        average_brightness: Cached_Uniform(float32);
    };
    reflection_probe_count: Cached_Uniform(s32);
    reflection_probe_max_mip: Cached_Uniform(float32);
    dynamic_point_lights: [16] struct {
        position: Cached_Uniform(Vector3);
        color: Cached_Uniform(Vector3);
        intensity: Cached_Uniform(float32);
        range: Cached_Uniform(float32);
    };
    dynamic_point_light_count: Cached_Uniform(s32);
    use_light_volume: Cached_Uniform(bool);
    light_volume_coefficients: [9] Cached_Uniform(Vector3);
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
    vertex_shader_source := Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Vertex_Source;
    fragment_shader_source := Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Fragment_Source;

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
    rebind_cached_uniform(*uniform_bindings.camera_position,shader_program_gl_handle,"camera_position");
    rebind_cached_uniform(*uniform_bindings.packed_textures,shader_program_gl_handle,"packed_textures");
    rebind_cached_uniform(*uniform_bindings.packed_texture_bounding_boxes,shader_program_gl_handle,"packed_texture_bounding_boxes");
    rebind_cached_uniform(*uniform_bindings.exposure,shader_program_gl_handle,"exposure");
    for i:0..1024-1 {
        rebind_cached_uniform_array_element(*uniform_bindings.local_to_world_matrices[i],shader_program_gl_handle,"local_to_world_matrices",cast(s32)i);
    }
    rebind_cached_uniform(*uniform_bindings.packed_texture_max_mip_level,shader_program_gl_handle,"packed_texture_max_mip_level");
    rebind_cached_uniform(*uniform_bindings.lightmap_textures,shader_program_gl_handle,"lightmap_textures");
    rebind_cached_uniform(*uniform_bindings.reflection_probe_cubemaps,shader_program_gl_handle,"reflection_probe_cubemaps");
    for i:0..64-1 {
        rebind_cached_uniform(*uniform_bindings.reflection_probes[i].position,shader_program_gl_handle,tprint("reflection_probes[%].position", i));
        rebind_cached_uniform(*uniform_bindings.reflection_probes[i].influence_radius,shader_program_gl_handle,tprint("reflection_probes[%].influence_radius", i));
        rebind_cached_uniform(*uniform_bindings.reflection_probes[i].average_brightness,shader_program_gl_handle,tprint("reflection_probes[%].average_brightness", i));
    }
    rebind_cached_uniform(*uniform_bindings.reflection_probe_count,shader_program_gl_handle,"reflection_probe_count");
    rebind_cached_uniform(*uniform_bindings.reflection_probe_max_mip,shader_program_gl_handle,"reflection_probe_max_mip");
    for i:0..16-1 {
        rebind_cached_uniform(*uniform_bindings.dynamic_point_lights[i].position,shader_program_gl_handle,tprint("dynamic_point_lights[%].position", i));
        rebind_cached_uniform(*uniform_bindings.dynamic_point_lights[i].color,shader_program_gl_handle,tprint("dynamic_point_lights[%].color", i));
        rebind_cached_uniform(*uniform_bindings.dynamic_point_lights[i].intensity,shader_program_gl_handle,tprint("dynamic_point_lights[%].intensity", i));
        rebind_cached_uniform(*uniform_bindings.dynamic_point_lights[i].range,shader_program_gl_handle,tprint("dynamic_point_lights[%].range", i));
    }
    rebind_cached_uniform(*uniform_bindings.dynamic_point_light_count,shader_program_gl_handle,"dynamic_point_light_count");
    rebind_cached_uniform(*uniform_bindings.use_light_volume,shader_program_gl_handle,"use_light_volume");
    for i:0..9-1 {
        rebind_cached_uniform_array_element(*uniform_bindings.light_volume_coefficients[i],shader_program_gl_handle,"light_volume_coefficients",cast(s32)i);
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
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.camera_position) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.packed_textures) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.packed_texture_bounding_boxes) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.exposure) return false;
    if borrowed_local_to_world_matrices.count {
        if !flush_borrowed_local_to_world_matrices(renderer.shader_program_gl_handle,*renderer.uniform_bindings.local_to_world_matrices,borrowed_local_to_world_matrices) return false;
    } else {
        for *cached_element_1: renderer.uniform_bindings.local_to_world_matrices {
            if !flush_cached_uniform(renderer.shader_program_gl_handle,cached_element_1) return false;
        }
    }
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.packed_texture_max_mip_level) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.lightmap_textures) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.reflection_probe_cubemaps) return false;
    for *cached_element_0: renderer.uniform_bindings.reflection_probes {
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.position) return false;
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.influence_radius) return false;
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.average_brightness) return false;
    }
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.reflection_probe_count) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.reflection_probe_max_mip) return false;
    for *cached_element_0: renderer.uniform_bindings.dynamic_point_lights {
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.position) return false;
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.color) return false;
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.intensity) return false;
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.range) return false;
    }
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.dynamic_point_light_count) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.use_light_volume) return false;
    for *cached_element_0: renderer.uniform_bindings.light_volume_coefficients {
        if !flush_cached_uniform(renderer.shader_program_gl_handle,cached_element_0) return false;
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

Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Vertex_Source :: #string END_Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Vertex_Source
#version 330 core
// Generated from Jai procedure light_baked_vertex_shader.
#extension GL_ARB_texture_cube_map_array : require
// GLSL source 1 is tbx/virtual_gpu_rendering/glsl/better_api.glsl.
#line 1 1
// These macros give the native GLSL sampler types more descriptive names.
// They are naming aliases. A sampler uniform holds a texture-unit index,
// and its sampler type selects the matching target binding on that unit.
#ifndef TBX_BETTER_API_GLSL
#define TBX_BETTER_API_GLSL
#define TextureUnitSampler1D sampler1D
#define TextureUnitSampler2D sampler2D
#define TextureUnitSampler3D sampler3D
#define TextureUnitSampler2DArray sampler2DArray
#define TextureUnitSamplerCube samplerCube
#define TextureUnitSamplerCubeArray samplerCubeArray
#define TextureUnitSamplerBuffer samplerBuffer
#endif

#line 4 0
in vec3 position;
in vec3 passthrough_normal;
in vec4 passthrough_tangent;
in vec4 passthrough_base_color_and_normal_texture_coordinates;
in vec4 passthrough_metallic_roughness_and_ambient_occlusion_texture_coordinates;
in vec4 passthrough_emissive_and_lightmap_texture_coordinates;
in vec4 passthrough_base_color_factor;
in vec4 passthrough_material_parameters;
in vec3 passthrough_emissive_factor;
in vec2 passthrough_alpha_parameters;
in uvec4 passthrough_base_color_and_normal_texture_indices;
in uvec4 passthrough_metallic_roughness_and_ambient_occlusion_texture_indices;
in uvec4 passthrough_emissive_and_lightmap_texture_indices;
in uint local_to_world_index;
out vec3 passthrough_world_position;
out vec3 passthrough_world_normal;
out vec4 passthrough_world_tangent;
out vec2 passthrough_base_uv;
out vec2 passthrough_normal_uv;
out vec2 passthrough_metallic_uv;
out vec2 passthrough_occlusion_uv;
out vec2 passthrough_emission_uv;
out vec2 passthrough_lightmap_uv;
flat out vec4 passthrough_base_factor;
flat out vec4 passthrough_material_values;
flat out vec3 passthrough_emission_factor;
flat out vec2 passthrough_alpha_settings;
flat out uint passthrough_base_page;
flat out uint passthrough_base_bounds;
flat out uint passthrough_normal_page;
flat out uint passthrough_normal_bounds;
flat out uint passthrough_metallic_page;
flat out uint passthrough_metallic_bounds;
flat out uint passthrough_occlusion_page;
flat out uint passthrough_occlusion_bounds;
flat out uint passthrough_emission_page;
flat out uint passthrough_emission_bounds;
flat out uint passthrough_lightmap_atlas;
uniform mat4 camera_to_clip;
uniform mat4 world_to_camera;
uniform mat4 local_to_world_matrices[1024];

void main() {
    mat4 matrix = local_to_world_matrices[local_to_world_index];
    vec4 local_position = (matrix * vec4(position.x, position.y, position.z, 1.0));
    vec4 normal = (matrix * vec4(passthrough_normal.x, passthrough_normal.y, passthrough_normal.z, 0.0));
    vec4 tangent = (matrix * vec4(passthrough_tangent.x, passthrough_tangent.y, passthrough_tangent.z, 0.0));
    vec3 tangent3 = normalize(tangent.xyz);
    gl_Position = ((camera_to_clip * world_to_camera) * local_position);
    passthrough_world_position = local_position.xyz;
    passthrough_world_normal = normalize(normal.xyz);
    passthrough_world_tangent = vec4(tangent3.x, tangent3.y, tangent3.z, passthrough_tangent.w);
    passthrough_base_uv = passthrough_base_color_and_normal_texture_coordinates.xy;
    passthrough_normal_uv = passthrough_base_color_and_normal_texture_coordinates.zw;
    passthrough_metallic_uv = passthrough_metallic_roughness_and_ambient_occlusion_texture_coordinates.xy;
    passthrough_occlusion_uv = passthrough_metallic_roughness_and_ambient_occlusion_texture_coordinates.zw;
    passthrough_emission_uv = passthrough_emissive_and_lightmap_texture_coordinates.xy;
    passthrough_lightmap_uv = passthrough_emissive_and_lightmap_texture_coordinates.zw;
    passthrough_base_factor = passthrough_base_color_factor;
    passthrough_material_values = passthrough_material_parameters;
    passthrough_emission_factor = passthrough_emissive_factor;
    passthrough_alpha_settings = passthrough_alpha_parameters;
    passthrough_base_page = passthrough_base_color_and_normal_texture_indices.x;
    passthrough_base_bounds = passthrough_base_color_and_normal_texture_indices.y;
    passthrough_normal_page = passthrough_base_color_and_normal_texture_indices.z;
    passthrough_normal_bounds = passthrough_base_color_and_normal_texture_indices.w;
    passthrough_metallic_page = passthrough_metallic_roughness_and_ambient_occlusion_texture_indices.x;
    passthrough_metallic_bounds = passthrough_metallic_roughness_and_ambient_occlusion_texture_indices.y;
    passthrough_occlusion_page = passthrough_metallic_roughness_and_ambient_occlusion_texture_indices.z;
    passthrough_occlusion_bounds = passthrough_metallic_roughness_and_ambient_occlusion_texture_indices.w;
    passthrough_emission_page = passthrough_emissive_and_lightmap_texture_indices.x;
    passthrough_emission_bounds = passthrough_emissive_and_lightmap_texture_indices.y;
    passthrough_lightmap_atlas = passthrough_emissive_and_lightmap_texture_indices.z;
}

END_Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Vertex_Source

Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Fragment_Source :: #string END_Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Fragment_Source
#version 330 core
// Generated from Jai procedure light_baked_fragment_shader.
#extension GL_ARB_texture_cube_map_array : require
// GLSL source 1 is tbx/virtual_gpu_rendering/glsl/better_api.glsl.
#line 1 1
// These macros give the native GLSL sampler types more descriptive names.
// They are naming aliases. A sampler uniform holds a texture-unit index,
// and its sampler type selects the matching target binding on that unit.
#ifndef TBX_BETTER_API_GLSL
#define TBX_BETTER_API_GLSL
#define TextureUnitSampler1D sampler1D
#define TextureUnitSampler2D sampler2D
#define TextureUnitSampler3D sampler3D
#define TextureUnitSampler2DArray sampler2DArray
#define TextureUnitSamplerCube samplerCube
#define TextureUnitSamplerCubeArray samplerCubeArray
#define TextureUnitSamplerBuffer samplerBuffer
#endif

#line 4 0
struct Light_Baked_Surface {
    vec3 base_color;
    vec3 emissive;
    float alpha;
    float alpha_mode;
    float alpha_cutoff;
    float metallic;
    float roughness;
    float ambient_occlusion;
};
struct GLSL_Fragment_Shader_Input_Built_In_Variables {
    vec4 fragment_coord;
    bool front_facing;
    vec2 point_coord;
};
struct Shader_Vector2_Gradient {
    vec2 value;
    vec2 dx;
    vec2 dy;
};
struct GLSL_Flat_Interpolation_Fields {
    int jai_empty_marker;
};
struct Light_Baked_Material_Varyings {
    GLSL_Flat_Interpolation_Fields interpolation;
    vec4 base_factor;
    vec4 material_values;
    vec3 emission_factor;
    vec2 alpha_settings;
    uint base_page;
    uint base_bounds;
    uint normal_page;
    uint normal_bounds;
    uint metallic_page;
    uint metallic_bounds;
    uint occlusion_page;
    uint occlusion_bounds;
    uint emission_page;
    uint emission_bounds;
    uint lightmap_atlas;
};
struct Light_Baked_Fragment_Input {
    GLSL_Fragment_Shader_Input_Built_In_Variables gpu;
    vec3 world_position;
    vec3 world_normal;
    vec4 world_tangent;
    Shader_Vector2_Gradient base_uv;
    Shader_Vector2_Gradient normal_uv;
    Shader_Vector2_Gradient metallic_uv;
    Shader_Vector2_Gradient occlusion_uv;
    Shader_Vector2_Gradient emission_uv;
    vec2 lightmap_uv;
    Light_Baked_Material_Varyings material;
};
struct Light_Baked_Point_Light {
    vec3 position;
    vec3 color;
    float intensity;
    float range;
};
struct Light_Baked_Reflection_Probe {
    vec3 position;
    float influence_radius;
    float average_brightness;
};
in vec3 passthrough_world_position;
in vec3 passthrough_world_normal;
in vec4 passthrough_world_tangent;
in vec2 passthrough_base_uv;
in vec2 passthrough_normal_uv;
in vec2 passthrough_metallic_uv;
in vec2 passthrough_occlusion_uv;
in vec2 passthrough_emission_uv;
in vec2 passthrough_lightmap_uv;
flat in vec4 passthrough_base_factor;
flat in vec4 passthrough_material_values;
flat in vec3 passthrough_emission_factor;
flat in vec2 passthrough_alpha_settings;
flat in uint passthrough_base_page;
flat in uint passthrough_base_bounds;
flat in uint passthrough_normal_page;
flat in uint passthrough_normal_bounds;
flat in uint passthrough_metallic_page;
flat in uint passthrough_metallic_bounds;
flat in uint passthrough_occlusion_page;
flat in uint passthrough_occlusion_bounds;
flat in uint passthrough_emission_page;
flat in uint passthrough_emission_bounds;
flat in uint passthrough_lightmap_atlas;
layout(location=0) out vec4 gpu_rendering_pipeline_stage_attachment_color;
uniform TextureUnitSampler2DArray packed_textures;
uniform TextureUnitSampler1D packed_texture_bounding_boxes;
uniform float packed_texture_max_mip_level;
uniform TextureUnitSampler2DArray lightmap_textures;
uniform TextureUnitSamplerCubeArray reflection_probe_cubemaps;
uniform Light_Baked_Reflection_Probe reflection_probes[64];
uniform int reflection_probe_count;
uniform float reflection_probe_max_mip;
uniform Light_Baked_Point_Light dynamic_point_lights[16];
uniform int dynamic_point_light_count;
uniform vec3 camera_position;
uniform float exposure;
uniform bool use_light_volume;
uniform vec3 light_volume_coefficients[9];

vec4 jai_sample_packed_color(TextureUnitSampler2DArray textures, TextureUnitSampler1D boxes, float max_mip, Shader_Vector2_Gradient tc, int page, int box, vec4 fallback) {
    if (((page < 0) || (box < 0))) {
        return fallback;
    }
    vec4 bounds = texture(boxes, (float(box) / 1024.0));
    ivec3 size = textureSize(textures, 0);
    vec2 atlas = vec2(float(size.x), float(size.y));
    vec2 gx = (tc.dx * bounds.zw);
    vec2 gy = (tc.dy * bounds.zw);
    vec2 px = (gx * atlas);
    vec2 py = (gy * atlas);
    float footprint = max(dot(px, px), dot(py, py));
    float requested = max(float((0.5 * log2(max(footprint, 1.0)))), 0.0);
    vec2 source_size = max((bounds.zw * atlas), vec2(1.0, 1.0));
    float region_mip = floor(log2(min(source_size.x, source_size.y)));
    float mip = min(ceil(requested), min(region_mip, max_mip));
    vec2 packed_uv = (bounds.xy + (fract(tc.value) * bounds.zw));
    vec2 inset = ((vec2(0.5, 0.5) * exp2(mip)) / atlas);
    packed_uv = clamp(packed_uv, (bounds.xy + inset), ((bounds.xy + bounds.zw) - inset));
    float scale = exp2(min(float((mip - requested)), 0.0));
    return textureGrad(textures, vec3(packed_uv.x, packed_uv.y, float(page)), (gx * scale), (gy * scale));
}

vec4 jai_light_baked_texture(TextureUnitSampler2DArray textures, TextureUnitSampler1D boxes, float max_mip, Shader_Vector2_Gradient uv, uint page, uint bounds, vec4 fallback) {
    if (((page == 0xffffffffu) || (bounds == 0xffffffffu))) {
        return fallback;
    }
    return jai_sample_packed_color(textures, boxes, max_mip, uv, int(page), int(bounds), fallback);
}

float jai_srgb_decode_component(float encoded) {
    if ((encoded <= 0.04045)) {
        return (encoded / 12.92);
    }
    return pow(((encoded + 0.055) / 1.055), 2.4);
}

vec3 jai_srgb_to_linear(vec3 value) {
    return vec3(jai_srgb_decode_component(value.x), jai_srgb_decode_component(value.y), jai_srgb_decode_component(value.z));
}

Light_Baked_Surface jai_sample_light_baked_surface(TextureUnitSampler2DArray textures, TextureUnitSampler1D boxes, float max_mip, Light_Baked_Fragment_Input jai_var_input) {
    vec4 base = jai_light_baked_texture(textures, boxes, max_mip, jai_var_input.base_uv, jai_var_input.material.base_page, jai_var_input.material.base_bounds, vec4(1.0, 1.0, 1.0, 1.0));
    vec4 metallic = jai_light_baked_texture(textures, boxes, max_mip, jai_var_input.metallic_uv, jai_var_input.material.metallic_page, jai_var_input.material.metallic_bounds, vec4(1.0, 1.0, 1.0, 1.0));
    vec4 occlusion = jai_light_baked_texture(textures, boxes, max_mip, jai_var_input.occlusion_uv, jai_var_input.material.occlusion_page, jai_var_input.material.occlusion_bounds, vec4(1.0, 1.0, 1.0, 1.0));
    vec4 emission = jai_light_baked_texture(textures, boxes, max_mip, jai_var_input.emission_uv, jai_var_input.material.emission_page, jai_var_input.material.emission_bounds, vec4(1.0, 1.0, 1.0, 1.0));
    Light_Baked_Surface result;
    result.base_color = jai_var_input.material.base_factor.xyz;
    if ((jai_var_input.material.base_page != 0xffffffffu)) {
        result.base_color = (jai_srgb_to_linear(base.xyz) * jai_var_input.material.base_factor.xyz);
    }
    result.emissive = jai_var_input.material.emission_factor;
    if ((jai_var_input.material.emission_page != 0xffffffffu)) {
        result.emissive = (jai_srgb_to_linear(emission.xyz) * jai_var_input.material.emission_factor);
    }
    result.alpha = (base.w * jai_var_input.material.base_factor.w);
    result.alpha_mode = jai_var_input.material.alpha_settings.x;
    result.alpha_cutoff = jai_var_input.material.alpha_settings.y;
    result.metallic = clamp((metallic.z * jai_var_input.material.material_values.x), 0.0, 1.0);
    result.roughness = clamp((metallic.y * jai_var_input.material.material_values.y), 0.04, 1.0);
    result.ambient_occlusion = mix(1.0, clamp(occlusion.x, 0.0, 1.0), clamp(jai_var_input.material.material_values.w, 0.0, 1.0));
    return result;
}

vec3 jai_light_baked_normal(vec3 sampled, vec3 world_normal, vec4 world_tangent, float scale) {
    vec3 normal = normalize(world_normal);
    vec3 tangent = normalize((world_tangent.xyz - (normal * dot(normal, world_tangent.xyz))));
    vec3 bitangent = (normalize(cross(normal, tangent)) * world_tangent.w);
    vec3 mapped = ((sampled * 2.0) - vec3(1.0, 1.0, 1.0));
    mapped.x *= scale;
    mapped.y *= scale;
    return normalize((((tangent * mapped.x) + (bitangent * mapped.y)) + (normal * mapped.z)));
}

float jai_light_baked_geometry(float no_direction, float k) {
    float denominator = ((no_direction * (1.0 - k)) + k);
    return (no_direction / max(denominator, 0.0001));
}

vec3 jai_sample_lightmap_irradiance(TextureUnitSampler2DArray lightmaps, vec2 uv, uint atlas) {
    vec2 coordinate = clamp(uv, 0.0, 1.0);
    return max(texture(lightmaps, vec3(coordinate.x, coordinate.y, float(atlas))).xyz, vec3(0.0));
}

vec3 jai_light_volume_irradiance(vec3 coefficients[9], vec3 given_normal) {
    float pi = 3.1415927;
    vec3 n = normalize(given_normal);
    float basis[9];
    basis[0] = 0.282095;
    basis[1] = (0.488603 * n.y);
    basis[2] = (0.488603 * n.z);
    basis[3] = (0.488603 * n.x);
    basis[4] = ((1.092548 * n.x) * n.y);
    basis[5] = ((1.092548 * n.y) * n.z);
    basis[6] = (0.315392 * (((3.0 * n.z) * n.z) - 1.0));
    basis[7] = ((1.092548 * n.x) * n.z);
    basis[8] = (0.546274 * ((n.x * n.x) - (n.y * n.y)));
    vec3 result = (coefficients[0] * (basis[0] * pi));
    for (int i = 1, jai_glsl_range_end_1 = 3; i <= jai_glsl_range_end_1; ++i) {
        result += (coefficients[i] * (basis[i] * ((2.0 * pi) / 3.0)));
    }
    for (int i = 4, jai_glsl_range_end_2 = 8; i <= jai_glsl_range_end_2; ++i) {
        result += (coefficients[i] * (basis[i] * (pi / 4.0)));
    }
    return max(result, vec3(0.0));
}

vec3 jai_light_baked_fresnel(float cosine, vec3 f0) {
    float complement = (1.0 - cosine);
    complement = clamp(complement, 0.0, 1.0);
    float squared = (complement * complement);
    return (f0 + ((vec3(1.0, 1.0, 1.0) - f0) * ((squared * squared) * complement)));
}

float jai_environment_distribution_ggx(float normal_dot_halfway, float alpha_squared) {
    float pi = 3.1415927;
    float denominator = (((normal_dot_halfway * normal_dot_halfway) * (alpha_squared - 1.0)) + 1.0);
    return (alpha_squared / max(float(((pi * denominator) * denominator)), float(0.0000001)));
}

vec3 jai_light_baked_point_direct(Light_Baked_Point_Light light, vec3 position, vec3 normal, vec3 view, vec3 base, float metallic, vec3 f0, float no_view, float alpha_squared, float k, float geometry_view) {
    float pi = 3.1415927;
    vec3 to_light = (light.position - position);
    float distance_squared = dot(to_light, to_light);
    if ((distance_squared <= 0.00000001)) {
        return vec3(0.0);
    }
    float range_squared = (light.range * light.range);
    if ((distance_squared >= range_squared)) {
        return vec3(0.0);
    }
    vec3 direction = (to_light * inversesqrt(distance_squared));
    float no_light = max(dot(normal, direction), 0.0);
    if ((no_light <= 0.0)) {
        return vec3(0.0);
    }
    float relative = (distance_squared / range_squared);
    float fade = (1.0 - (relative * relative));
    fade *= fade;
    vec3 radiance = (light.color * ((light.intensity * fade) / (distance_squared + 0.0001)));
    float view_light = dot(view, direction);
    float halfway_length_squared = (2.0 + (2.0 * view_light));
    float inverse_halfway = inversesqrt(max(halfway_length_squared, 0.00000001));
    float no_halfway = ((no_view + no_light) * inverse_halfway);
    float halfway_view = ((1.0 + view_light) * inverse_halfway);
    no_halfway = max(no_halfway, 0.0);
    halfway_view = max(halfway_view, 0.0);
    vec3 fresnel = jai_light_baked_fresnel(halfway_view, f0);
    vec3 diffuse = (((vec3(1.0, 1.0, 1.0) - fresnel) * base) * ((1.0 - metallic) / pi));
    float distribution = jai_environment_distribution_ggx(no_halfway, alpha_squared);
    float geometry = (geometry_view * jai_light_baked_geometry(no_light, k));
    float denominator = (((4.0 * no_view) * no_light) + 0.0001);
    vec3 specular = (fresnel * ((distribution * geometry) / denominator));
    return (((diffuse + specular) * radiance) * no_light);
}

vec3 jai_light_baked_environment_brdf(vec3 f0, float roughness, float no_view) {
    vec4 r = ((vec4(-(1.0), -(0.0275), -(0.572), 0.022) * roughness) + vec4(1.0, 0.0425, 1.04, -(0.04)));
    float a004 = ((min((r.x * r.x), exp2((-(9.28) * no_view))) * r.x) + r.y);
    vec2 ab = ((vec2(-(1.04), 1.04) * a004) + r.zw);
    float f90 = clamp((50.0 * f0.y), 0.0, 1.0);
    float bias = (f90 * ab.y);
    return ((f0 * ab.x) + vec3(bias, bias, bias));
}

vec3 jai_light_baked_probe_specular(Light_Baked_Reflection_Probe probes[64], TextureUnitSamplerCubeArray cubemaps, int count, float max_mip, vec3 position, vec3 normal, vec3 view, vec3 f0, float roughness, float occlusion, vec3 irradiance) {
    if ((count <= 0)) {
        return vec3(0.0);
    }
    float alpha = (roughness * roughness);
    vec3 reflected = ((normal * (2.0 * dot(view, normal))) - view);
    vec3 direction = mix(normal, reflected, ((1.0 - alpha) * (sqrt((1.0 - alpha)) + alpha)));
    float level = (1.0 - (1.2 * log2(max(roughness, 0.001))));
    float mip_request = ((max_mip - 1.0) - level);
    float mip = clamp(mip_request, 0.0, max_mip);
    vec3 weighted = vec3(0.0);
    float brightness = 0.0;
    float weight_sum = 0.0;
    float coverage_sum = 0.0;
    float no_view = max(dot(normal, view), 0.001);
    float specular_weight = ((pow((no_view + occlusion), alpha) - 1.0) + occlusion);
    specular_weight = clamp(specular_weight, 0.0, 1.0);
    for (int i = 0, jai_glsl_range_end_3 = 63; i <= jai_glsl_range_end_3; ++i) {
        if ((i >= count)) {
            break;
        }
        Light_Baked_Reflection_Probe probe = probes[i];
        vec3 local = (position - probe.position);
        float relative = (length(local) / max(probe.influence_radius, 0.0001));
        if ((relative >= 1.0)) {
            continue;
        }
        float proximity_value = (1.0 - relative);
        float proximity = max(proximity_value, 0.0);
        float squared = (proximity * proximity);
        float weight = (squared * squared);
        float coverage = (1.0 - smoothstep(0.9, 1.0, relative));
        float projection = dot(direction, local);
        float sphere = (dot(local, local) - (probe.influence_radius * probe.influence_radius));
        float determinant = ((projection * projection) - sphere);
        if ((determinant < 0.0)) {
            continue;
        }
        float distance = (sqrt(determinant) - projection);
        vec3 lookup = (local + (direction * distance));
        weighted += (textureLod(cubemaps, vec4(lookup.x, lookup.y, lookup.z, float(i)), mip).xyz * weight);
        brightness += (probe.average_brightness * weight);
        weight_sum += weight;
        coverage_sum = max(coverage_sum, coverage);
    }
    if ((weight_sum <= 0.000000000001)) {
        return vec3(0.0);
    }
    vec3 accumulated = ((weighted / weight_sum) * (coverage_sum * specular_weight));
    float average = ((brightness / weight_sum) * coverage_sum);
    float luminance = dot(max(irradiance, vec3(0.0)), vec3(0.2126, 0.7152, 0.0722));
    float mix_value = ((roughness * 5.0) - 0.5);
    float mix_alpha = smoothstep(0.0, 1.0, clamp(mix_value, 0.0, 1.0));
    float mix_weight = min((luminance / max(average, 0.0001)), 10000.0);
    accumulated *= mix(1.0, mix_weight, mix_alpha);
    return (accumulated * jai_light_baked_environment_brdf(f0, roughness, no_view));
}

float jai_srgb_encode_component(float linear) {
    if ((linear <= 0.0031308)) {
        return (linear * 12.92);
    }
    return ((1.055 * pow(linear, (1.0 / 2.4))) - 0.055);
}

vec3 jai_linear_to_srgb(vec3 value) {
    return vec3(jai_srgb_encode_component(value.x), jai_srgb_encode_component(value.y), jai_srgb_encode_component(value.z));
}

void main() {
    Shader_Vector2_Gradient gradient_base_uv = Shader_Vector2_Gradient(passthrough_base_uv, dFdx(passthrough_base_uv), dFdy(passthrough_base_uv));
    Shader_Vector2_Gradient gradient_normal_uv = Shader_Vector2_Gradient(passthrough_normal_uv, dFdx(passthrough_normal_uv), dFdy(passthrough_normal_uv));
    Shader_Vector2_Gradient gradient_metallic_uv = Shader_Vector2_Gradient(passthrough_metallic_uv, dFdx(passthrough_metallic_uv), dFdy(passthrough_metallic_uv));
    Shader_Vector2_Gradient gradient_occlusion_uv = Shader_Vector2_Gradient(passthrough_occlusion_uv, dFdx(passthrough_occlusion_uv), dFdy(passthrough_occlusion_uv));
    Shader_Vector2_Gradient gradient_emission_uv = Shader_Vector2_Gradient(passthrough_emission_uv, dFdx(passthrough_emission_uv), dFdy(passthrough_emission_uv));
    bool jai_fragment_discarded = false;
    Light_Baked_Fragment_Input jai_var_input;
    jai_var_input.gpu.fragment_coord = gl_FragCoord;
    jai_var_input.gpu.front_facing = gl_FrontFacing;
    jai_var_input.gpu.point_coord = gl_PointCoord;
    jai_var_input.world_position = passthrough_world_position;
    jai_var_input.world_normal = passthrough_world_normal;
    jai_var_input.world_tangent = passthrough_world_tangent;
    jai_var_input.base_uv = gradient_base_uv;
    jai_var_input.normal_uv = gradient_normal_uv;
    jai_var_input.metallic_uv = gradient_metallic_uv;
    jai_var_input.occlusion_uv = gradient_occlusion_uv;
    jai_var_input.emission_uv = gradient_emission_uv;
    jai_var_input.lightmap_uv = passthrough_lightmap_uv;
    jai_var_input.material.base_factor = passthrough_base_factor;
    jai_var_input.material.material_values = passthrough_material_values;
    jai_var_input.material.emission_factor = passthrough_emission_factor;
    jai_var_input.material.alpha_settings = passthrough_alpha_settings;
    jai_var_input.material.base_page = passthrough_base_page;
    jai_var_input.material.base_bounds = passthrough_base_bounds;
    jai_var_input.material.normal_page = passthrough_normal_page;
    jai_var_input.material.normal_bounds = passthrough_normal_bounds;
    jai_var_input.material.metallic_page = passthrough_metallic_page;
    jai_var_input.material.metallic_bounds = passthrough_metallic_bounds;
    jai_var_input.material.occlusion_page = passthrough_occlusion_page;
    jai_var_input.material.occlusion_bounds = passthrough_occlusion_bounds;
    jai_var_input.material.emission_page = passthrough_emission_page;
    jai_var_input.material.emission_bounds = passthrough_emission_bounds;
    jai_var_input.material.lightmap_atlas = passthrough_lightmap_atlas;
    jai_var_input.material.interpolation.jai_empty_marker = 0;
    Light_Baked_Surface surface = jai_sample_light_baked_surface(packed_textures, packed_texture_bounding_boxes, packed_texture_max_mip_level, jai_var_input);
    vec4 sampled_normal = jai_light_baked_texture(packed_textures, packed_texture_bounding_boxes, packed_texture_max_mip_level, jai_var_input.normal_uv, jai_var_input.material.normal_page, jai_var_input.material.normal_bounds, vec4(0.5, 0.5, 1.0, 1.0));
    vec3 normal = jai_light_baked_normal(sampled_normal.xyz, jai_var_input.world_normal, jai_var_input.world_tangent, jai_var_input.material.material_values.z);
    vec3 view = normalize((camera_position - jai_var_input.world_position));
    vec3 f0 = mix(vec3(0.04, 0.04, 0.04), surface.base_color, surface.metallic);
    float no_view = max(dot(normal, view), 0.0);
    float alpha = (surface.roughness * surface.roughness);
    float one_plus = (surface.roughness + 1.0);
    float k = ((one_plus * one_plus) / 8.0);
    float geometry = jai_light_baked_geometry(no_view, k);
    vec3 irradiance = jai_sample_lightmap_irradiance(lightmap_textures, jai_var_input.lightmap_uv, jai_var_input.material.lightmap_atlas);
    if (use_light_volume) {
        irradiance = jai_light_volume_irradiance(light_volume_coefficients, normal);
    }
    vec3 baked = ((irradiance * surface.base_color) * ((1.0 - surface.metallic) * surface.ambient_occlusion));
    vec3 direct = vec3(0.0);
    for (int i = 0, jai_glsl_range_end_0 = 15; i <= jai_glsl_range_end_0; ++i) {
        if ((i >= dynamic_point_light_count)) {
            break;
        }
        direct += jai_light_baked_point_direct(dynamic_point_lights[i], jai_var_input.world_position, normal, view, surface.base_color, surface.metallic, f0, no_view, (alpha * alpha), k, geometry);
    }
    vec3 specular = jai_light_baked_probe_specular(reflection_probes, reflection_probe_cubemaps, reflection_probe_count, reflection_probe_max_mip, jai_var_input.world_position, normal, view, f0, surface.roughness, surface.ambient_occlusion, irradiance);
    vec3 hdr = max((((baked + direct) + specular) + surface.emissive), vec3(0.0));
    vec3 mapped = (vec3(1.0, 1.0, 1.0) - exp((hdr * -(exposure))));
    vec3 display = jai_linear_to_srgb(max(mapped, vec3(0.0)));
    gpu_rendering_pipeline_stage_attachment_color = vec4(display.x, display.y, display.z, surface.alpha);
    if (jai_fragment_discarded) discard;
}

END_Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Fragment_Source
