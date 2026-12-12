// auto-generated renderer for shader: Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Depth_Prepass
// do not edit manually.

#scope_file
vertex_source :: #import "tbx/virtual_gpu_rendering/shaders/light_baked_surface";
fragment_source :: #import "tbx/virtual_gpu_rendering/shaders/light_baked_surface";
#scope_export
Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Depth_Prepass_original_vertex_shader :: vertex_source.light_baked_vertex_shader;
Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Depth_Prepass_original_fragment_shader :: fragment_source.light_baked_depth_fragment_shader;

#scope_file
Uniform_Bindings :: struct {
    camera_to_clip: Cached_Uniform(Matrix4);
    world_to_camera: Cached_Uniform(Matrix4);
    packed_textures: Cached_Uniform(GL_Texture_Unit);
    packed_texture_bounding_boxes: Cached_Uniform(GL_Texture_Unit);
    local_to_world_matrices: [1024] Cached_Uniform(Matrix4);
    packed_texture_max_mip_level: Cached_Uniform(float32);
}
#scope_export


Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Depth_Prepass_Renderer :: struct {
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


init :: (using renderer : *Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Depth_Prepass_Renderer) -> bool {
    vertex_shader_source := Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Depth_Prepass_Vertex_Source;
    fragment_shader_source := Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Depth_Prepass_Fragment_Source;

    if !init(*renderer.psr, vertex_shader_source, fragment_shader_source, max_num_elements_in_each_buffer) return false;
    init_buffers_no_data(renderer);

    assert(init(*renderer.local_to_world_matrix_indices, reserved_count = 1));

    cache_uniform_bindings(renderer);
    for *matrix: renderer.uniform_bindings.local_to_world_matrices if !set_cached_uniform(renderer.shader_program_gl_handle, matrix, Matrix4_Identity) return false;

    return true;
}


deinit :: (using renderer : *Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Depth_Prepass_Renderer) {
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
cache_uniform_bindings :: (using renderer:*Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Depth_Prepass_Renderer) {
    initialize_sampler_units:=uniform_bindings.packed_textures.binding.reference.program==0;
    rebind_cached_uniform(*uniform_bindings.camera_to_clip,shader_program_gl_handle,"camera_to_clip");
    rebind_cached_uniform(*uniform_bindings.world_to_camera,shader_program_gl_handle,"world_to_camera");
    rebind_cached_uniform(*uniform_bindings.packed_textures,shader_program_gl_handle,"packed_textures");
    rebind_cached_uniform(*uniform_bindings.packed_texture_bounding_boxes,shader_program_gl_handle,"packed_texture_bounding_boxes");
    for i:0..1024-1 {
        rebind_cached_uniform_array_element(*uniform_bindings.local_to_world_matrices[i],shader_program_gl_handle,"local_to_world_matrices",cast(s32)i);
    }
    rebind_cached_uniform(*uniform_bindings.packed_texture_max_mip_level,shader_program_gl_handle,"packed_texture_max_mip_level");
    if initialize_sampler_units {
    next_unit:GL_Texture_Unit;
    if gl_uniform_binding_is_valid(renderer.uniform_bindings.packed_textures.binding) { set_cached_uniform(shader_program_gl_handle,*renderer.uniform_bindings.packed_textures,next_unit); next_unit += 1; }
    if gl_uniform_binding_is_valid(renderer.uniform_bindings.packed_texture_bounding_boxes.binding) { set_cached_uniform(shader_program_gl_handle,*renderer.uniform_bindings.packed_texture_bounding_boxes,next_unit); next_unit += 1; }
    }
}

// Draws flush automatically. Call explicitly before a manual draw or native readback.
// A borrowed matrix view uploads values without copying ownership.
flush_uniforms :: (renderer:*Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Depth_Prepass_Renderer, borrowed_local_to_world_matrices: []Cached_Uniform(Matrix4) = .[])->bool {
    if !set_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.local_to_world_matrices[0],Matrix4_Identity) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.camera_to_clip) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.world_to_camera) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.packed_textures) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.packed_texture_bounding_boxes) return false;
    if borrowed_local_to_world_matrices.count {
        if !flush_borrowed_local_to_world_matrices(renderer.shader_program_gl_handle,*renderer.uniform_bindings.local_to_world_matrices,borrowed_local_to_world_matrices) return false;
    } else {
        for *cached_element_1: renderer.uniform_bindings.local_to_world_matrices {
            if !flush_cached_uniform(renderer.shader_program_gl_handle,cached_element_1) return false;
        }
    }
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.packed_texture_max_mip_level) return false;
    return true;
}

// Stage one owned value. Draws or flush_uniforms upload pending values.
set_uniform :: (renderer:*Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Depth_Prepass_Renderer, uniform:*Cached_Uniform($T), value:T)->bool {
    return set_cached_uniform(renderer.shader_program_gl_handle,uniform,value);
}

bind_texture_to_unit_selected_by_sampler_uniform :: (renderer:*Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Depth_Prepass_Renderer, sampler_uniform:*Cached_Uniform(GL_Texture_Unit), texture_handle:GL_Texture_Handle($Kind)) {
    // Binding a texture needs the current sampler unit before the draw flush.
    if !flush_cached_uniform(renderer.shader_program_gl_handle,sampler_uniform) return;
    if !gl_uniform_binding_is_valid(sampler_uniform.binding) return;
    gl_bind_texture_to_unit_selected_by_sampler_uniform(renderer.shader_program_gl_handle,gl_native_uniform_location(sampler_uniform.binding),texture_handle);
}



init_buffers_no_data :: (using apcr : *Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Depth_Prepass_Renderer) { // todo change renderer name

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
        using renderer: *Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Depth_Prepass_Renderer,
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
rebuffer_object :: (using renderer : *Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Depth_Prepass_Renderer, renderable : $T/interface Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Depth_Prepass_Renderable) {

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
update_object_indices :: (renderer : *Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Depth_Prepass_Renderer, object_index : u32, indices : [] u32) -> bool {
    return update_object_indices(*renderer.psr, object_index, indices);
}

update_object_indices :: (renderer : *Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Depth_Prepass_Renderer, renderable : $T/interface Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Depth_Prepass_Renderable, indices : [] u32) -> bool {
    return update_object_indices(renderer, renderable.object_index, indices);
}

queue_render :: (renderer : *Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Depth_Prepass_Renderer, object_index : u32) {
    queue_render(*renderer.psr, object_index);
}


// Custom passes borrow this owner's authoritative cached values. Native upload
// needs contiguous matrices; stage only this temporary upload, never a second store.
upload_local_to_world_matrices_to_bound_shader_program :: (renderer: *Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Depth_Prepass_Renderer) -> bool {
    if gl_state.bound_shader_program == renderer.shader_program_gl_handle return flush_uniforms(renderer);
    if !set_cached_uniform(renderer.shader_program_gl_handle, *renderer.uniform_bindings.local_to_world_matrices[0], Matrix4_Identity) return false;
    count := renderer.local_to_world_matrix_indices.current_index;
    matrices := NewArray(count, Matrix4,, allocator = temp);
    for i: 0..count-1 matrices[i] = renderer.uniform_bindings.local_to_world_matrices[i].value;
    return gl_upload_matrix_array_to_bound_shader_program("local_to_world_matrices", matrices);
}

set_local_to_world_matrix :: (renderer: *Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Depth_Prepass_Renderer, renderable: Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Depth_Prepass_Renderable, matrix: Matrix4) {
    index := renderable.local_to_world_index;
    if index == 0 {
        set_cached_uniform(renderer.shader_program_gl_handle, *renderer.uniform_bindings.local_to_world_matrices[0], Matrix4_Identity);
        return;
    }
    if index_is_allocated(*renderer.local_to_world_matrix_indices, index)
        set_cached_uniform(renderer.shader_program_gl_handle, *renderer.uniform_bindings.local_to_world_matrices[index], matrix);
}

render :: (using renderer : *Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Depth_Prepass_Renderer, primitive_mode: GL_Primitive_Topology = .TRIANGLES) {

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


Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Depth_Prepass_Renderable :: struct {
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


Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Depth_Prepass_Geometry :: struct {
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

assign_geometry_copy :: (renderable: *Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Depth_Prepass_Renderable, geometry: $T/interface Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Depth_Prepass_Geometry) {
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

assign_geometry :: (renderable: *Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Depth_Prepass_Renderable, geometry: $T/interface Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Depth_Prepass_Geometry) {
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


deinit :: (renderable: *Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Depth_Prepass_Renderable) {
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
deinit :: (renderable: *Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Depth_Prepass_Renderable, renderer: *Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Depth_Prepass_Renderer) {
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
    using renderer : *Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Depth_Prepass_Renderer,
    renderable : *$T/interface Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Depth_Prepass_Renderable,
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


unbuffer_object :: (renderer: *Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Depth_Prepass_Renderer, renderable: *Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Depth_Prepass_Renderable) {
    unbuffer_object(*renderer.psr, renderable.object_index);
    if free_index(*renderer.local_to_world_matrix_indices, renderable.local_to_world_index) set_cached_uniform(renderer.shader_program_gl_handle, *renderer.uniform_bindings.local_to_world_matrices[renderable.local_to_world_index], Matrix4_Identity);
    renderable.local_to_world_index = 0;
    renderable.object_index = 0;
}


queue_render :: (using renderer: *Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Depth_Prepass_Renderer, renderable: Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Depth_Prepass_Renderable) {
    queue_render(*renderer.psr, renderable.object_index);
}

Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Depth_Prepass_Vertex_Source :: #string END_Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Depth_Prepass_Vertex_Source
#version 330 core
// Generated from Jai procedure light_baked_vertex_shader.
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

#line 3 0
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

END_Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Depth_Prepass_Vertex_Source

Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Depth_Prepass_Fragment_Source :: #string END_Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Depth_Prepass_Fragment_Source
#version 330 core
// Generated from Jai procedure light_baked_depth_fragment_shader.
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

#line 3 0
struct Shader_Vector2_Gradient {
    vec2 value;
    vec2 dx;
    vec2 dy;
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
uniform TextureUnitSampler2DArray packed_textures;
uniform TextureUnitSampler1D packed_texture_bounding_boxes;
uniform float packed_texture_max_mip_level;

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

void main() {
    Shader_Vector2_Gradient gradient_base_uv = Shader_Vector2_Gradient(passthrough_base_uv, dFdx(passthrough_base_uv), dFdy(passthrough_base_uv));
    Shader_Vector2_Gradient gradient_normal_uv = Shader_Vector2_Gradient(passthrough_normal_uv, dFdx(passthrough_normal_uv), dFdy(passthrough_normal_uv));
    Shader_Vector2_Gradient gradient_metallic_uv = Shader_Vector2_Gradient(passthrough_metallic_uv, dFdx(passthrough_metallic_uv), dFdy(passthrough_metallic_uv));
    Shader_Vector2_Gradient gradient_occlusion_uv = Shader_Vector2_Gradient(passthrough_occlusion_uv, dFdx(passthrough_occlusion_uv), dFdy(passthrough_occlusion_uv));
    Shader_Vector2_Gradient gradient_emission_uv = Shader_Vector2_Gradient(passthrough_emission_uv, dFdx(passthrough_emission_uv), dFdy(passthrough_emission_uv));
    bool jai_fragment_discarded = false;
    if ((passthrough_alpha_settings.x != 1.0)) {
        if (jai_fragment_discarded) discard;
        return;
    }
    vec4 base = jai_light_baked_texture(packed_textures, packed_texture_bounding_boxes, packed_texture_max_mip_level, gradient_base_uv, passthrough_base_page, passthrough_base_bounds, vec4(1.0, 1.0, 1.0, 1.0));
    if (((base.w * passthrough_base_factor.w) < passthrough_alpha_settings.y)) {
        jai_fragment_discarded = true;
    }
    if (jai_fragment_discarded) discard;
}

END_Camera_Per_Object_Transform_Packed_Texture_Light_Baked_Depth_Prepass_Fragment_Source
