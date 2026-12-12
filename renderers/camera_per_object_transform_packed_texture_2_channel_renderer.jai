// auto-generated renderer for shader: Camera_Per_Object_Transform_Packed_Texture_2_Channel
// do not edit manually.

#scope_file
vertex_source :: #import "tbx/virtual_gpu_rendering/shaders/packed_passes";
fragment_source :: #import "tbx/virtual_gpu_rendering/shaders/packed_passes";
#scope_export
Camera_Per_Object_Transform_Packed_Texture_2_Channel_original_vertex_shader :: vertex_source.packed_two_channel_vertex_shader;
Camera_Per_Object_Transform_Packed_Texture_2_Channel_original_fragment_shader :: fragment_source.packed_two_channel_fragment_shader;

#scope_file
Uniform_Bindings :: struct {
    camera_to_clip: Cached_Uniform(Matrix4);
    world_to_camera: Cached_Uniform(Matrix4);
    packed_textures: Cached_Uniform(GL_Texture_Unit);
    packed_texture_bounding_boxes: Cached_Uniform(GL_Texture_Unit);
    local_to_world_matrices: [1024] Cached_Uniform(Matrix4);
}
#scope_export


Camera_Per_Object_Transform_Packed_Texture_2_Channel_Renderer :: struct {
    using #as psr : Per_Shader_Renderer = .{max_num_elements_in_each_buffer = 100000};


    local_to_world_matrix_indices: Index_Pool(1024);

    local_to_world_index_buffer_gl_handle : GL_Buffer_Handle;


    uniform_bindings: Uniform_Bindings;

    positions_buffer_gl_handle: GL_Buffer_Handle;
    passthrough_texture_coordinates_0_buffer_gl_handle: GL_Buffer_Handle;
    passthrough_packed_texture_indices_0_buffer_gl_handle: GL_Buffer_Handle;
    passthrough_packed_texture_bounding_box_indices_0_buffer_gl_handle: GL_Buffer_Handle;
    passthrough_texture_coordinates_1_buffer_gl_handle: GL_Buffer_Handle;
    passthrough_packed_texture_indices_1_buffer_gl_handle: GL_Buffer_Handle;
    passthrough_packed_texture_bounding_box_indices_1_buffer_gl_handle: GL_Buffer_Handle;


}


init :: (using renderer : *Camera_Per_Object_Transform_Packed_Texture_2_Channel_Renderer) -> bool {
    vertex_shader_source := Camera_Per_Object_Transform_Packed_Texture_2_Channel_Vertex_Source;
    fragment_shader_source := Camera_Per_Object_Transform_Packed_Texture_2_Channel_Fragment_Source;

    if !init(*renderer.psr, vertex_shader_source, fragment_shader_source, max_num_elements_in_each_buffer) return false;
    init_buffers_no_data(renderer);

    assert(init(*renderer.local_to_world_matrix_indices, reserved_count = 1));

    cache_uniform_bindings(renderer);
    for *matrix: renderer.uniform_bindings.local_to_world_matrices if !set_cached_uniform(renderer.shader_program_gl_handle, matrix, Matrix4_Identity) return false;

    return true;
}


deinit :: (using renderer : *Camera_Per_Object_Transform_Packed_Texture_2_Channel_Renderer) {
    renderer.uniform_bindings=.{};
    deinit(*local_to_world_matrix_indices);

    deinit(*psr);

    gl_delete_buffer(positions_buffer_gl_handle);
    gl_delete_buffer(passthrough_texture_coordinates_0_buffer_gl_handle);
    gl_delete_buffer(passthrough_packed_texture_indices_0_buffer_gl_handle);
    gl_delete_buffer(passthrough_packed_texture_bounding_box_indices_0_buffer_gl_handle);
    gl_delete_buffer(passthrough_texture_coordinates_1_buffer_gl_handle);
    gl_delete_buffer(passthrough_packed_texture_indices_1_buffer_gl_handle);
    gl_delete_buffer(passthrough_packed_texture_bounding_box_indices_1_buffer_gl_handle);
    gl_delete_buffer(local_to_world_index_buffer_gl_handle);
}

// Refresh destinations after linking; existing owned CPU values survive a rebind.
cache_uniform_bindings :: (using renderer:*Camera_Per_Object_Transform_Packed_Texture_2_Channel_Renderer) {
    initialize_sampler_units:=uniform_bindings.packed_textures.binding.reference.program==0;
    rebind_cached_uniform(*uniform_bindings.camera_to_clip,shader_program_gl_handle,"camera_to_clip");
    rebind_cached_uniform(*uniform_bindings.world_to_camera,shader_program_gl_handle,"world_to_camera");
    rebind_cached_uniform(*uniform_bindings.packed_textures,shader_program_gl_handle,"packed_textures");
    rebind_cached_uniform(*uniform_bindings.packed_texture_bounding_boxes,shader_program_gl_handle,"packed_texture_bounding_boxes");
    for i:0..1024-1 {
        rebind_cached_uniform_array_element(*uniform_bindings.local_to_world_matrices[i],shader_program_gl_handle,"local_to_world_matrices",cast(s32)i);
    }
    if initialize_sampler_units {
    next_unit:GL_Texture_Unit;
    if gl_uniform_binding_is_valid(renderer.uniform_bindings.packed_textures.binding) { set_cached_uniform(shader_program_gl_handle,*renderer.uniform_bindings.packed_textures,next_unit); next_unit += 1; }
    if gl_uniform_binding_is_valid(renderer.uniform_bindings.packed_texture_bounding_boxes.binding) { set_cached_uniform(shader_program_gl_handle,*renderer.uniform_bindings.packed_texture_bounding_boxes,next_unit); next_unit += 1; }
    }
}

// Draws flush automatically. Call explicitly before a manual draw or native readback.
// A borrowed matrix view uploads values without copying ownership.
flush_uniforms :: (renderer:*Camera_Per_Object_Transform_Packed_Texture_2_Channel_Renderer, borrowed_local_to_world_matrices: []Cached_Uniform(Matrix4) = .[])->bool {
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
    return true;
}

// Stage one owned value. Draws or flush_uniforms upload pending values.
set_uniform :: (renderer:*Camera_Per_Object_Transform_Packed_Texture_2_Channel_Renderer, uniform:*Cached_Uniform($T), value:T)->bool {
    return set_cached_uniform(renderer.shader_program_gl_handle,uniform,value);
}

bind_texture_to_unit_selected_by_sampler_uniform :: (renderer:*Camera_Per_Object_Transform_Packed_Texture_2_Channel_Renderer, sampler_uniform:*Cached_Uniform(GL_Texture_Unit), texture_handle:GL_Texture_Handle($Kind)) {
    // Binding a texture needs the current sampler unit before the draw flush.
    if !flush_cached_uniform(renderer.shader_program_gl_handle,sampler_uniform) return;
    if !gl_uniform_binding_is_valid(sampler_uniform.binding) return;
    gl_bind_texture_to_unit_selected_by_sampler_uniform(renderer.shader_program_gl_handle,gl_native_uniform_location(sampler_uniform.binding),texture_handle);
}



init_buffers_no_data :: (using apcr : *Camera_Per_Object_Transform_Packed_Texture_2_Channel_Renderer) { // todo change renderer name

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

    generate_buffer_for_vertex_attribute(*passthrough_texture_coordinates_0_buffer_gl_handle, Vector2, max_num_elements_in_each_buffer);
    init_vertex_attribute(shader_program_gl_handle, vertex_attribute_array_gl_handle, passthrough_texture_coordinates_0_buffer_gl_handle, "passthrough_texture_coordinate_0", 2, GL_FLOAT, GL_FALSE, 0, null);

    generate_buffer_for_vertex_attribute(*passthrough_packed_texture_indices_0_buffer_gl_handle, s32, max_num_elements_in_each_buffer);
    init_vertex_attribute(shader_program_gl_handle, vertex_attribute_array_gl_handle, passthrough_packed_texture_indices_0_buffer_gl_handle, "passthrough_packed_texture_index_0", 1, GL_INT, GL_FALSE, 0, null);

    generate_buffer_for_vertex_attribute(*passthrough_packed_texture_bounding_box_indices_0_buffer_gl_handle, s32, max_num_elements_in_each_buffer);
    init_vertex_attribute(shader_program_gl_handle, vertex_attribute_array_gl_handle, passthrough_packed_texture_bounding_box_indices_0_buffer_gl_handle, "passthrough_packed_texture_bounding_box_index_0", 1, GL_INT, GL_FALSE, 0, null);

    generate_buffer_for_vertex_attribute(*passthrough_texture_coordinates_1_buffer_gl_handle, Vector2, max_num_elements_in_each_buffer);
    init_vertex_attribute(shader_program_gl_handle, vertex_attribute_array_gl_handle, passthrough_texture_coordinates_1_buffer_gl_handle, "passthrough_texture_coordinate_1", 2, GL_FLOAT, GL_FALSE, 0, null);

    generate_buffer_for_vertex_attribute(*passthrough_packed_texture_indices_1_buffer_gl_handle, s32, max_num_elements_in_each_buffer);
    init_vertex_attribute(shader_program_gl_handle, vertex_attribute_array_gl_handle, passthrough_packed_texture_indices_1_buffer_gl_handle, "passthrough_packed_texture_index_1", 1, GL_INT, GL_FALSE, 0, null);

    generate_buffer_for_vertex_attribute(*passthrough_packed_texture_bounding_box_indices_1_buffer_gl_handle, s32, max_num_elements_in_each_buffer);
    init_vertex_attribute(shader_program_gl_handle, vertex_attribute_array_gl_handle, passthrough_packed_texture_bounding_box_indices_1_buffer_gl_handle, "passthrough_packed_texture_bounding_box_index_1", 1, GL_INT, GL_FALSE, 0, null);



	gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, 0);
}

// todo ability to specify the transform matrix upon buffering?
buffer_object :: (
        using renderer: *Camera_Per_Object_Transform_Packed_Texture_2_Channel_Renderer,
        indices : [] u32,
        positions : [] Vector3,
        texture_coordinates_0 : [] Vector2,
        packed_texture_index_0 : [] s32,
        packed_texture_bounding_box_index_0 : [] s32,
        texture_coordinates_1 : [] Vector2,
        packed_texture_index_1 : [] s32,
        packed_texture_bounding_box_index_1 : [] s32,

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



    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_texture_coordinates_0_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(budgeter, GL_ARRAY_BUFFER, index * size_of(Vector2), texture_coordinates_0.count * size_of(Vector2), texture_coordinates_0.data);



    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_packed_texture_indices_0_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(budgeter, GL_ARRAY_BUFFER, index * size_of(s32), packed_texture_index_0.count * size_of(s32), packed_texture_index_0.data);



    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_packed_texture_bounding_box_indices_0_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(budgeter, GL_ARRAY_BUFFER, index * size_of(s32), packed_texture_bounding_box_index_0.count * size_of(s32), packed_texture_bounding_box_index_0.data);



    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_texture_coordinates_1_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(budgeter, GL_ARRAY_BUFFER, index * size_of(Vector2), texture_coordinates_1.count * size_of(Vector2), texture_coordinates_1.data);



    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_packed_texture_indices_1_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(budgeter, GL_ARRAY_BUFFER, index * size_of(s32), packed_texture_index_1.count * size_of(s32), packed_texture_index_1.data);



    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_packed_texture_bounding_box_indices_1_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(budgeter, GL_ARRAY_BUFFER, index * size_of(s32), packed_texture_bounding_box_index_1.count * size_of(s32), packed_texture_bounding_box_index_1.data);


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
rebuffer_object :: (using renderer : *Camera_Per_Object_Transform_Packed_Texture_2_Channel_Renderer, renderable : $T/interface Camera_Per_Object_Transform_Packed_Texture_2_Channel_Renderable) {

    gl_bind_vertex_array(vertex_attribute_array_gl_handle);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, positions_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, renderable.object_index * size_of(Vector3), renderable.positions.count * size_of(Vector3), renderable.positions.data);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_texture_coordinates_0_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, renderable.object_index * size_of(Vector2), renderable.texture_coordinates_0.count * size_of(Vector2), renderable.texture_coordinates_0.data);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_packed_texture_indices_0_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, renderable.object_index * size_of(s32), renderable.packed_texture_index_0.count * size_of(s32), renderable.packed_texture_index_0.data);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_packed_texture_bounding_box_indices_0_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, renderable.object_index * size_of(s32), renderable.packed_texture_bounding_box_index_0.count * size_of(s32), renderable.packed_texture_bounding_box_index_0.data);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_texture_coordinates_1_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, renderable.object_index * size_of(Vector2), renderable.texture_coordinates_1.count * size_of(Vector2), renderable.texture_coordinates_1.data);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_packed_texture_indices_1_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, renderable.object_index * size_of(s32), renderable.packed_texture_index_1.count * size_of(s32), renderable.packed_texture_index_1.data);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_packed_texture_bounding_box_indices_1_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, renderable.object_index * size_of(s32), renderable.packed_texture_bounding_box_index_1.count * size_of(s32), renderable.packed_texture_bounding_box_index_1.data);


    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, 0);
    gl_unbind_vertex_array();
}

// Indices are relative to this buffered object's first vertex.
update_object_indices :: (renderer : *Camera_Per_Object_Transform_Packed_Texture_2_Channel_Renderer, object_index : u32, indices : [] u32) -> bool {
    return update_object_indices(*renderer.psr, object_index, indices);
}

update_object_indices :: (renderer : *Camera_Per_Object_Transform_Packed_Texture_2_Channel_Renderer, renderable : $T/interface Camera_Per_Object_Transform_Packed_Texture_2_Channel_Renderable, indices : [] u32) -> bool {
    return update_object_indices(renderer, renderable.object_index, indices);
}

queue_render :: (renderer : *Camera_Per_Object_Transform_Packed_Texture_2_Channel_Renderer, object_index : u32) {
    queue_render(*renderer.psr, object_index);
}


// Custom passes borrow this owner's authoritative cached values. Native upload
// needs contiguous matrices; stage only this temporary upload, never a second store.
upload_local_to_world_matrices_to_bound_shader_program :: (renderer: *Camera_Per_Object_Transform_Packed_Texture_2_Channel_Renderer) -> bool {
    if gl_state.bound_shader_program == renderer.shader_program_gl_handle return flush_uniforms(renderer);
    if !set_cached_uniform(renderer.shader_program_gl_handle, *renderer.uniform_bindings.local_to_world_matrices[0], Matrix4_Identity) return false;
    count := renderer.local_to_world_matrix_indices.current_index;
    matrices := NewArray(count, Matrix4,, allocator = temp);
    for i: 0..count-1 matrices[i] = renderer.uniform_bindings.local_to_world_matrices[i].value;
    return gl_upload_matrix_array_to_bound_shader_program("local_to_world_matrices", matrices);
}

set_local_to_world_matrix :: (renderer: *Camera_Per_Object_Transform_Packed_Texture_2_Channel_Renderer, renderable: Camera_Per_Object_Transform_Packed_Texture_2_Channel_Renderable, matrix: Matrix4) {
    index := renderable.local_to_world_index;
    if index == 0 {
        set_cached_uniform(renderer.shader_program_gl_handle, *renderer.uniform_bindings.local_to_world_matrices[0], Matrix4_Identity);
        return;
    }
    if index_is_allocated(*renderer.local_to_world_matrix_indices, index)
        set_cached_uniform(renderer.shader_program_gl_handle, *renderer.uniform_bindings.local_to_world_matrices[index], matrix);
}

render :: (using renderer : *Camera_Per_Object_Transform_Packed_Texture_2_Channel_Renderer, primitive_mode: GL_Primitive_Topology = .TRIANGLES) {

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


Camera_Per_Object_Transform_Packed_Texture_2_Channel_Renderable :: struct {
    indices : [..] u32;
    object_index : u32;

    local_to_world_index : u32;

    positions: [..] Vector3;
    texture_coordinates_0: [..] Vector2;
    packed_texture_index_0: [..] s32;
    packed_texture_bounding_box_index_0: [..] s32;
    texture_coordinates_1: [..] Vector2;
    packed_texture_index_1: [..] s32;
    packed_texture_bounding_box_index_1: [..] s32;

}


Camera_Per_Object_Transform_Packed_Texture_2_Channel_Geometry :: struct {
    indices : [..] u32;
    positions: [..] Vector3;
    texture_coordinates_0: [..] Vector2;
    packed_texture_index_0: [..] s32;
    packed_texture_bounding_box_index_0: [..] s32;
    texture_coordinates_1: [..] Vector2;
    packed_texture_index_1: [..] s32;
    packed_texture_bounding_box_index_1: [..] s32;
}

assign_geometry_copy :: (renderable: *Camera_Per_Object_Transform_Packed_Texture_2_Channel_Renderable, geometry: $T/interface Camera_Per_Object_Transform_Packed_Texture_2_Channel_Geometry) {
    array_copy(*renderable.indices, geometry.indices);
    array_copy(*renderable.positions, geometry.positions);
    array_copy(*renderable.texture_coordinates_0, geometry.texture_coordinates_0);
    array_copy(*renderable.packed_texture_index_0, geometry.packed_texture_index_0);
    array_copy(*renderable.packed_texture_bounding_box_index_0, geometry.packed_texture_bounding_box_index_0);
    array_copy(*renderable.texture_coordinates_1, geometry.texture_coordinates_1);
    array_copy(*renderable.packed_texture_index_1, geometry.packed_texture_index_1);
    array_copy(*renderable.packed_texture_bounding_box_index_1, geometry.packed_texture_bounding_box_index_1);
}

assign_geometry :: (renderable: *Camera_Per_Object_Transform_Packed_Texture_2_Channel_Renderable, geometry: $T/interface Camera_Per_Object_Transform_Packed_Texture_2_Channel_Geometry) {
    renderable.indices = geometry.indices;
    renderable.positions = geometry.positions;
    renderable.texture_coordinates_0 = geometry.texture_coordinates_0;
    renderable.packed_texture_index_0 = geometry.packed_texture_index_0;
    renderable.packed_texture_bounding_box_index_0 = geometry.packed_texture_bounding_box_index_0;
    renderable.texture_coordinates_1 = geometry.texture_coordinates_1;
    renderable.packed_texture_index_1 = geometry.packed_texture_index_1;
    renderable.packed_texture_bounding_box_index_1 = geometry.packed_texture_bounding_box_index_1;
}


deinit :: (renderable: *Camera_Per_Object_Transform_Packed_Texture_2_Channel_Renderable) {
    array_free(renderable.indices);
    array_free(renderable.positions);
    array_free(renderable.texture_coordinates_0);
    array_free(renderable.packed_texture_index_0);
    array_free(renderable.packed_texture_bounding_box_index_0);
    array_free(renderable.texture_coordinates_1);
    array_free(renderable.packed_texture_index_1);
    array_free(renderable.packed_texture_bounding_box_index_1);
}

/*

so deinit exists but also unbuffer object exists, the difference is that deinit takes in a renderable and frees its CPU-side arrays and resets its transform slot, whereas unbuffer_object only frees the GPU-side virtual allocation, leaving the CPU data intact for potential re-buffering later.

*/
deinit :: (renderable: *Camera_Per_Object_Transform_Packed_Texture_2_Channel_Renderable, renderer: *Camera_Per_Object_Transform_Packed_Texture_2_Channel_Renderer) {
    unbuffer_object(*renderer.psr, renderable.object_index);
    if free_index(*renderer.local_to_world_matrix_indices, renderable.local_to_world_index) set_cached_uniform(renderer.shader_program_gl_handle, *renderer.uniform_bindings.local_to_world_matrices[renderable.local_to_world_index], Matrix4_Identity);
    renderable.local_to_world_index = 0;
    renderable.object_index = 0;
    array_free(renderable.indices);
    array_free(renderable.positions);
    array_free(renderable.texture_coordinates_0);
    array_free(renderable.packed_texture_index_0);
    array_free(renderable.packed_texture_bounding_box_index_0);
    array_free(renderable.texture_coordinates_1);
    array_free(renderable.packed_texture_index_1);
    array_free(renderable.packed_texture_bounding_box_index_1);
}


buffer_object :: (
    using renderer : *Camera_Per_Object_Transform_Packed_Texture_2_Channel_Renderer,
    renderable : *$T/interface Camera_Per_Object_Transform_Packed_Texture_2_Channel_Renderable,
    budgeter: *GL_Budgeter = null,
) -> success: bool {


    object_index, local_to_world_index, success := buffer_object(renderer,
            renderable.indices,

            renderable.positions,
            renderable.texture_coordinates_0,
            renderable.packed_texture_index_0,
            renderable.packed_texture_bounding_box_index_0,
            renderable.texture_coordinates_1,
            renderable.packed_texture_index_1,
            renderable.packed_texture_bounding_box_index_1,
            budgeter
    );

    if success {
        renderable.object_index = object_index;
        renderable.local_to_world_index = local_to_world_index;

    };
    return success;
}


unbuffer_object :: (renderer: *Camera_Per_Object_Transform_Packed_Texture_2_Channel_Renderer, renderable: *Camera_Per_Object_Transform_Packed_Texture_2_Channel_Renderable) {
    unbuffer_object(*renderer.psr, renderable.object_index);
    if free_index(*renderer.local_to_world_matrix_indices, renderable.local_to_world_index) set_cached_uniform(renderer.shader_program_gl_handle, *renderer.uniform_bindings.local_to_world_matrices[renderable.local_to_world_index], Matrix4_Identity);
    renderable.local_to_world_index = 0;
    renderable.object_index = 0;
}


queue_render :: (using renderer: *Camera_Per_Object_Transform_Packed_Texture_2_Channel_Renderer, renderable: Camera_Per_Object_Transform_Packed_Texture_2_Channel_Renderable) {
    queue_render(*renderer.psr, renderable.object_index);
}

Camera_Per_Object_Transform_Packed_Texture_2_Channel_Vertex_Source :: #string END_Camera_Per_Object_Transform_Packed_Texture_2_Channel_Vertex_Source
#version 330 core
// Generated from Jai procedure packed_two_channel_vertex_shader.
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
in vec2 passthrough_texture_coordinate_0;
in int passthrough_packed_texture_index_0;
in int passthrough_packed_texture_bounding_box_index_0;
in vec2 passthrough_texture_coordinate_1;
in int passthrough_packed_texture_index_1;
in int passthrough_packed_texture_bounding_box_index_1;
in uint local_to_world_index;
out vec2 passthrough_uv0;
flat out int passthrough_page0;
flat out int passthrough_bounds0;
out vec2 passthrough_uv1;
flat out int passthrough_page1;
flat out int passthrough_bounds1;
uniform mat4 camera_to_clip;
uniform mat4 world_to_camera;
uniform mat4 local_to_world_matrices[1024];

vec4 jai_camera_object_clip_position(mat4 camera_to_clip, mat4 world_to_camera, mat4 local_to_world, vec3 position) {
    return (((camera_to_clip * world_to_camera) * local_to_world) * vec4(position.x, position.y, position.z, 1.0));
}

void main() {
    gl_Position = jai_camera_object_clip_position(camera_to_clip, world_to_camera, local_to_world_matrices[local_to_world_index], position);
    passthrough_uv0 = passthrough_texture_coordinate_0;
    passthrough_page0 = passthrough_packed_texture_index_0;
    passthrough_bounds0 = passthrough_packed_texture_bounding_box_index_0;
    passthrough_uv1 = passthrough_texture_coordinate_1;
    passthrough_page1 = passthrough_packed_texture_index_1;
    passthrough_bounds1 = passthrough_packed_texture_bounding_box_index_1;
}

END_Camera_Per_Object_Transform_Packed_Texture_2_Channel_Vertex_Source

Camera_Per_Object_Transform_Packed_Texture_2_Channel_Fragment_Source :: #string END_Camera_Per_Object_Transform_Packed_Texture_2_Channel_Fragment_Source
#version 330 core
// Generated from Jai procedure packed_two_channel_fragment_shader.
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
in vec2 passthrough_uv0;
flat in int passthrough_page0;
flat in int passthrough_bounds0;
in vec2 passthrough_uv1;
flat in int passthrough_page1;
flat in int passthrough_bounds1;
layout(location=0) out vec4 gpu_rendering_pipeline_stage_attachment_color;
uniform TextureUnitSampler2DArray packed_textures;
uniform TextureUnitSampler1D packed_texture_bounding_boxes;

vec4 jai_sample_packed_channel(TextureUnitSampler2DArray textures, TextureUnitSampler1D bounding_boxes, vec2 uv, int page, int bounds_index) {
    vec4 bounds = texture(bounding_boxes, (float(bounds_index) / 1024.0));
    vec2 wrapped = vec2((mod((uv.x - bounds.x), bounds.z) + bounds.x), (mod((uv.y - bounds.y), bounds.w) + bounds.y));
    return texture(textures, vec3(wrapped.x, wrapped.y, float(page)));
}

void main() {
    vec4 a = jai_sample_packed_channel(packed_textures, packed_texture_bounding_boxes, passthrough_uv0, passthrough_page0, passthrough_bounds0);
    vec4 b = jai_sample_packed_channel(packed_textures, packed_texture_bounding_boxes, passthrough_uv1, passthrough_page1, passthrough_bounds1);
    gpu_rendering_pipeline_stage_attachment_color = vec4((a.x * b.x), (a.y * b.y), (a.z * b.z), a.w);
}

END_Camera_Per_Object_Transform_Packed_Texture_2_Channel_Fragment_Source
