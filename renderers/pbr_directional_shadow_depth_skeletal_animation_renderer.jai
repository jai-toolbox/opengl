// auto-generated renderer for shader: Pbr_Directional_Shadow_Depth_Skeletal_Animation
// do not edit manually.

#scope_file
vertex_source :: #import "tbx/virtual_gpu_rendering/shaders/pbr_shadows";
fragment_source :: #import "tbx/virtual_gpu_rendering/shaders/pbr_shadows";
#scope_export
Pbr_Directional_Shadow_Depth_Skeletal_Animation_original_vertex_shader :: vertex_source.skeletal_animation_shadow_depth_vertex_shader;
Pbr_Directional_Shadow_Depth_Skeletal_Animation_original_fragment_shader :: fragment_source.shadow_depth_fragment_shader;

#scope_file
Uniform_Bindings :: struct {
    world_to_light_clip: Cached_Uniform(Matrix4);
    bone_transforms: [100] Cached_Uniform(Matrix4);
    local_to_world_matrices: [1024] Cached_Uniform(Matrix4);
}
#scope_export


Pbr_Directional_Shadow_Depth_Skeletal_Animation_Renderer :: struct {
    using #as psr : Per_Shader_Renderer = .{max_num_elements_in_each_buffer = 100000};


    local_to_world_matrix_indices: Index_Pool(1024);

    local_to_world_index_buffer_gl_handle : GL_Buffer_Handle;


    uniform_bindings: Uniform_Bindings;

    positions_buffer_gl_handle: GL_Buffer_Handle;
    normals_buffer_gl_handle: GL_Buffer_Handle;
    tangents_buffer_gl_handle: GL_Buffer_Handle;
    uvs_buffer_gl_handle: GL_Buffer_Handle;
    material_indices_buffer_gl_handle: GL_Buffer_Handle;
    bone_indices_buffer_gl_handle: GL_Buffer_Handle;
    bone_weights_buffer_gl_handle: GL_Buffer_Handle;


}


init :: (using renderer : *Pbr_Directional_Shadow_Depth_Skeletal_Animation_Renderer) -> bool {
    vertex_shader_source := Pbr_Directional_Shadow_Depth_Skeletal_Animation_Vertex_Source;
    fragment_shader_source := Pbr_Directional_Shadow_Depth_Skeletal_Animation_Fragment_Source;

    if !init(*renderer.psr, vertex_shader_source, fragment_shader_source, max_num_elements_in_each_buffer) return false;
    init_buffers_no_data(renderer);

    assert(init(*renderer.local_to_world_matrix_indices, reserved_count = 1));

    cache_uniform_bindings(renderer);
    for *matrix: renderer.uniform_bindings.local_to_world_matrices if !set_cached_uniform(renderer.shader_program_gl_handle, matrix, Matrix4_Identity) return false;

    return true;
}


deinit :: (using renderer : *Pbr_Directional_Shadow_Depth_Skeletal_Animation_Renderer) {
    renderer.uniform_bindings=.{};
    deinit(*local_to_world_matrix_indices);

    deinit(*psr);

    gl_delete_buffer(positions_buffer_gl_handle);
    gl_delete_buffer(normals_buffer_gl_handle);
    gl_delete_buffer(tangents_buffer_gl_handle);
    gl_delete_buffer(uvs_buffer_gl_handle);
    gl_delete_buffer(material_indices_buffer_gl_handle);
    gl_delete_buffer(bone_indices_buffer_gl_handle);
    gl_delete_buffer(bone_weights_buffer_gl_handle);
    gl_delete_buffer(local_to_world_index_buffer_gl_handle);
}

// Refresh destinations after linking; existing owned CPU values survive a rebind.
cache_uniform_bindings :: (using renderer:*Pbr_Directional_Shadow_Depth_Skeletal_Animation_Renderer) {
    rebind_cached_uniform(*uniform_bindings.world_to_light_clip,shader_program_gl_handle,"world_to_light_clip");
    for i:0..100-1 {
        rebind_cached_uniform_array_element(*uniform_bindings.bone_transforms[i],shader_program_gl_handle,"bone_transforms",cast(s32)i);
    }
    for i:0..1024-1 {
        rebind_cached_uniform_array_element(*uniform_bindings.local_to_world_matrices[i],shader_program_gl_handle,"local_to_world_matrices",cast(s32)i);
    }
}

// Draws flush automatically. Call explicitly before a manual draw or native readback.
// A borrowed matrix view uploads values without copying ownership.
flush_uniforms :: (renderer:*Pbr_Directional_Shadow_Depth_Skeletal_Animation_Renderer, borrowed_local_to_world_matrices: []Cached_Uniform(Matrix4) = .[])->bool {
    if !set_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.local_to_world_matrices[0],Matrix4_Identity) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.world_to_light_clip) return false;
    for *cached_element_0: renderer.uniform_bindings.bone_transforms {
        if !flush_cached_uniform(renderer.shader_program_gl_handle,cached_element_0) return false;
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
set_uniform :: (renderer:*Pbr_Directional_Shadow_Depth_Skeletal_Animation_Renderer, uniform:*Cached_Uniform($T), value:T)->bool {
    return set_cached_uniform(renderer.shader_program_gl_handle,uniform,value);
}

bind_texture_to_unit_selected_by_sampler_uniform :: (renderer:*Pbr_Directional_Shadow_Depth_Skeletal_Animation_Renderer, sampler_uniform:*Cached_Uniform(GL_Texture_Unit), texture_handle:GL_Texture_Handle($Kind)) {
    // Binding a texture needs the current sampler unit before the draw flush.
    if !flush_cached_uniform(renderer.shader_program_gl_handle,sampler_uniform) return;
    if !gl_uniform_binding_is_valid(sampler_uniform.binding) return;
    gl_bind_texture_to_unit_selected_by_sampler_uniform(renderer.shader_program_gl_handle,gl_native_uniform_location(sampler_uniform.binding),texture_handle);
}



init_buffers_no_data :: (using apcr : *Pbr_Directional_Shadow_Depth_Skeletal_Animation_Renderer) { // todo change renderer name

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

    generate_buffer_for_vertex_attribute(*normals_buffer_gl_handle, Vector3, max_num_elements_in_each_buffer);
    init_vertex_attribute(shader_program_gl_handle, vertex_attribute_array_gl_handle, normals_buffer_gl_handle, "normal", 3, GL_FLOAT, GL_FALSE, 0, null);

    generate_buffer_for_vertex_attribute(*tangents_buffer_gl_handle, Vector3, max_num_elements_in_each_buffer);
    init_vertex_attribute(shader_program_gl_handle, vertex_attribute_array_gl_handle, tangents_buffer_gl_handle, "tangent", 3, GL_FLOAT, GL_FALSE, 0, null);

    generate_buffer_for_vertex_attribute(*uvs_buffer_gl_handle, Vector2, max_num_elements_in_each_buffer);
    init_vertex_attribute(shader_program_gl_handle, vertex_attribute_array_gl_handle, uvs_buffer_gl_handle, "uv", 2, GL_FLOAT, GL_FALSE, 0, null);

    generate_buffer_for_vertex_attribute(*material_indices_buffer_gl_handle, s32, max_num_elements_in_each_buffer);
    init_vertex_attribute(shader_program_gl_handle, vertex_attribute_array_gl_handle, material_indices_buffer_gl_handle, "material_index", 1, GL_INT, GL_FALSE, 0, null);

    generate_buffer_for_vertex_attribute(*bone_indices_buffer_gl_handle, Vector4ui, max_num_elements_in_each_buffer);
    init_vertex_attribute(shader_program_gl_handle, vertex_attribute_array_gl_handle, bone_indices_buffer_gl_handle, "bone_indices", 4, GL_UNSIGNED_INT, GL_FALSE, 0, null);

    generate_buffer_for_vertex_attribute(*bone_weights_buffer_gl_handle, Vector4, max_num_elements_in_each_buffer);
    init_vertex_attribute(shader_program_gl_handle, vertex_attribute_array_gl_handle, bone_weights_buffer_gl_handle, "bone_weights", 4, GL_FLOAT, GL_FALSE, 0, null);



	gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, 0);
}

// todo ability to specify the transform matrix upon buffering?
buffer_object :: (
        using renderer: *Pbr_Directional_Shadow_Depth_Skeletal_Animation_Renderer,
        indices : [] u32,
        positions : [] Vector3,
        normals : [] Vector3,
        tangents : [] Vector3,
        uvs : [] Vector2,
        material_indices : [] s32,
        bone_indices : [] Vector4ui,
        bone_weights : [] Vector4,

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



    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, normals_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(budgeter, GL_ARRAY_BUFFER, index * size_of(Vector3), normals.count * size_of(Vector3), normals.data);



    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, tangents_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(budgeter, GL_ARRAY_BUFFER, index * size_of(Vector3), tangents.count * size_of(Vector3), tangents.data);



    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, uvs_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(budgeter, GL_ARRAY_BUFFER, index * size_of(Vector2), uvs.count * size_of(Vector2), uvs.data);



    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, material_indices_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(budgeter, GL_ARRAY_BUFFER, index * size_of(s32), material_indices.count * size_of(s32), material_indices.data);



    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, bone_indices_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(budgeter, GL_ARRAY_BUFFER, index * size_of(Vector4ui), bone_indices.count * size_of(Vector4ui), bone_indices.data);



    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, bone_weights_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(budgeter, GL_ARRAY_BUFFER, index * size_of(Vector4), bone_weights.count * size_of(Vector4), bone_weights.data);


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
rebuffer_object :: (using renderer : *Pbr_Directional_Shadow_Depth_Skeletal_Animation_Renderer, renderable : $T/interface Pbr_Directional_Shadow_Depth_Skeletal_Animation_Renderable) {

    gl_bind_vertex_array(vertex_attribute_array_gl_handle);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, positions_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, renderable.object_index * size_of(Vector3), renderable.positions.count * size_of(Vector3), renderable.positions.data);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, normals_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, renderable.object_index * size_of(Vector3), renderable.normals.count * size_of(Vector3), renderable.normals.data);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, tangents_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, renderable.object_index * size_of(Vector3), renderable.tangents.count * size_of(Vector3), renderable.tangents.data);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, uvs_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, renderable.object_index * size_of(Vector2), renderable.uvs.count * size_of(Vector2), renderable.uvs.data);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, material_indices_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, renderable.object_index * size_of(s32), renderable.material_indices.count * size_of(s32), renderable.material_indices.data);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, bone_indices_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, renderable.object_index * size_of(Vector4ui), renderable.bone_indices.count * size_of(Vector4ui), renderable.bone_indices.data);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, bone_weights_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, renderable.object_index * size_of(Vector4), renderable.bone_weights.count * size_of(Vector4), renderable.bone_weights.data);


    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, 0);
    gl_unbind_vertex_array();
}

// Indices are relative to this buffered object's first vertex.
update_object_indices :: (renderer : *Pbr_Directional_Shadow_Depth_Skeletal_Animation_Renderer, object_index : u32, indices : [] u32) -> bool {
    return update_object_indices(*renderer.psr, object_index, indices);
}

update_object_indices :: (renderer : *Pbr_Directional_Shadow_Depth_Skeletal_Animation_Renderer, renderable : $T/interface Pbr_Directional_Shadow_Depth_Skeletal_Animation_Renderable, indices : [] u32) -> bool {
    return update_object_indices(renderer, renderable.object_index, indices);
}

queue_render :: (renderer : *Pbr_Directional_Shadow_Depth_Skeletal_Animation_Renderer, object_index : u32) {
    queue_render(*renderer.psr, object_index);
}


// Release the geometry and matrix slot returned by buffer_object(vertices, indices).
unbuffer_object :: (renderer: *Pbr_Directional_Shadow_Depth_Skeletal_Animation_Renderer, object_index: u32, local_to_world_index: u32) {
    unbuffer_object(*renderer.psr, object_index);
    if free_index(*renderer.local_to_world_matrix_indices, local_to_world_index) set_cached_uniform(renderer.shader_program_gl_handle, *renderer.uniform_bindings.local_to_world_matrices[local_to_world_index], Matrix4_Identity);
}

buffer_object :: (renderer : *Pbr_Directional_Shadow_Depth_Skeletal_Animation_Renderer, vertices : [] Skeletal_Animation_Lit_Material_Vertex, indices : [] u32) -> (object_index: u32, local_to_world_index: u32, success: bool) {
    positions := NewArray(vertices.count, Vector3, initialized = false,, allocator = temp);
    normals := NewArray(vertices.count, Vector3, initialized = false,, allocator = temp);
    tangents := NewArray(vertices.count, Vector3, initialized = false,, allocator = temp);
    uvs := NewArray(vertices.count, Vector2, initialized = false,, allocator = temp);
    material_indices := NewArray(vertices.count, s32, initialized = false,, allocator = temp);
    bone_indices := NewArray(vertices.count, Vector4ui, initialized = false,, allocator = temp);
    bone_weights := NewArray(vertices.count, Vector4, initialized = false,, allocator = temp);
    for vertex, i: vertices {
        positions[i] = vertex.lit_material.position;
        normals[i] = vertex.lit_material.normal;
        tangents[i] = vertex.lit_material.tangent;
        uvs[i] = vertex.lit_material.uv;
        material_indices[i] = vertex.lit_material.material_index;
        bone_indices[i] = vertex.bone_indices;
        bone_weights[i] = vertex.bone_weights;
    }
    index, matrix_slot, buffered := buffer_object(renderer, indices, positions, normals, tangents, uvs, material_indices, bone_indices, bone_weights, budgeter = null);
    return index, matrix_slot, buffered;
}


// Custom passes borrow this owner's authoritative cached values. Native upload
// needs contiguous matrices; stage only this temporary upload, never a second store.
upload_local_to_world_matrices_to_bound_shader_program :: (renderer: *Pbr_Directional_Shadow_Depth_Skeletal_Animation_Renderer) -> bool {
    if gl_state.bound_shader_program == renderer.shader_program_gl_handle return flush_uniforms(renderer);
    if !set_cached_uniform(renderer.shader_program_gl_handle, *renderer.uniform_bindings.local_to_world_matrices[0], Matrix4_Identity) return false;
    count := renderer.local_to_world_matrix_indices.current_index;
    matrices := NewArray(count, Matrix4,, allocator = temp);
    for i: 0..count-1 matrices[i] = renderer.uniform_bindings.local_to_world_matrices[i].value;
    return gl_upload_matrix_array_to_bound_shader_program("local_to_world_matrices", matrices);
}

set_local_to_world_matrix :: (renderer: *Pbr_Directional_Shadow_Depth_Skeletal_Animation_Renderer, renderable: Pbr_Directional_Shadow_Depth_Skeletal_Animation_Renderable, matrix: Matrix4) {
    index := renderable.local_to_world_index;
    if index == 0 {
        set_cached_uniform(renderer.shader_program_gl_handle, *renderer.uniform_bindings.local_to_world_matrices[0], Matrix4_Identity);
        return;
    }
    if index_is_allocated(*renderer.local_to_world_matrix_indices, index)
        set_cached_uniform(renderer.shader_program_gl_handle, *renderer.uniform_bindings.local_to_world_matrices[index], matrix);
}

render :: (using renderer : *Pbr_Directional_Shadow_Depth_Skeletal_Animation_Renderer, primitive_mode: GL_Primitive_Topology = .TRIANGLES) {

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


Pbr_Directional_Shadow_Depth_Skeletal_Animation_Renderable :: struct {
    indices : [..] u32;
    object_index : u32;

    local_to_world_index : u32;

    positions: [..] Vector3;
    normals: [..] Vector3;
    tangents: [..] Vector3;
    uvs: [..] Vector2;
    material_indices: [..] s32;
    bone_indices: [..] Vector4ui;
    bone_weights: [..] Vector4;

}


Pbr_Directional_Shadow_Depth_Skeletal_Animation_Geometry :: struct {
    indices : [..] u32;
    positions: [..] Vector3;
    normals: [..] Vector3;
    tangents: [..] Vector3;
    uvs: [..] Vector2;
    material_indices: [..] s32;
    bone_indices: [..] Vector4ui;
    bone_weights: [..] Vector4;
}

assign_geometry_copy :: (renderable: *Pbr_Directional_Shadow_Depth_Skeletal_Animation_Renderable, geometry: $T/interface Pbr_Directional_Shadow_Depth_Skeletal_Animation_Geometry) {
    array_copy(*renderable.indices, geometry.indices);
    array_copy(*renderable.positions, geometry.positions);
    array_copy(*renderable.normals, geometry.normals);
    array_copy(*renderable.tangents, geometry.tangents);
    array_copy(*renderable.uvs, geometry.uvs);
    array_copy(*renderable.material_indices, geometry.material_indices);
    array_copy(*renderable.bone_indices, geometry.bone_indices);
    array_copy(*renderable.bone_weights, geometry.bone_weights);
}

assign_geometry :: (renderable: *Pbr_Directional_Shadow_Depth_Skeletal_Animation_Renderable, geometry: $T/interface Pbr_Directional_Shadow_Depth_Skeletal_Animation_Geometry) {
    renderable.indices = geometry.indices;
    renderable.positions = geometry.positions;
    renderable.normals = geometry.normals;
    renderable.tangents = geometry.tangents;
    renderable.uvs = geometry.uvs;
    renderable.material_indices = geometry.material_indices;
    renderable.bone_indices = geometry.bone_indices;
    renderable.bone_weights = geometry.bone_weights;
}


deinit :: (renderable: *Pbr_Directional_Shadow_Depth_Skeletal_Animation_Renderable) {
    array_free(renderable.indices);
    array_free(renderable.positions);
    array_free(renderable.normals);
    array_free(renderable.tangents);
    array_free(renderable.uvs);
    array_free(renderable.material_indices);
    array_free(renderable.bone_indices);
    array_free(renderable.bone_weights);
}

/*

so deinit exists but also unbuffer object exists, the difference is that deinit takes in a renderable and frees its CPU-side arrays and resets its transform slot, whereas unbuffer_object only frees the GPU-side virtual allocation, leaving the CPU data intact for potential re-buffering later.

*/
deinit :: (renderable: *Pbr_Directional_Shadow_Depth_Skeletal_Animation_Renderable, renderer: *Pbr_Directional_Shadow_Depth_Skeletal_Animation_Renderer) {
    unbuffer_object(*renderer.psr, renderable.object_index);
    if free_index(*renderer.local_to_world_matrix_indices, renderable.local_to_world_index) set_cached_uniform(renderer.shader_program_gl_handle, *renderer.uniform_bindings.local_to_world_matrices[renderable.local_to_world_index], Matrix4_Identity);
    renderable.local_to_world_index = 0;
    renderable.object_index = 0;
    array_free(renderable.indices);
    array_free(renderable.positions);
    array_free(renderable.normals);
    array_free(renderable.tangents);
    array_free(renderable.uvs);
    array_free(renderable.material_indices);
    array_free(renderable.bone_indices);
    array_free(renderable.bone_weights);
}


buffer_object :: (
    using renderer : *Pbr_Directional_Shadow_Depth_Skeletal_Animation_Renderer,
    renderable : *$T/interface Pbr_Directional_Shadow_Depth_Skeletal_Animation_Renderable,
    budgeter: *GL_Budgeter = null,
) -> success: bool {


    object_index, local_to_world_index, success := buffer_object(renderer,
            renderable.indices,

            renderable.positions,
            renderable.normals,
            renderable.tangents,
            renderable.uvs,
            renderable.material_indices,
            renderable.bone_indices,
            renderable.bone_weights,
            budgeter
    );

    if success {
        renderable.object_index = object_index;
        renderable.local_to_world_index = local_to_world_index;

    };
    return success;
}


unbuffer_object :: (renderer: *Pbr_Directional_Shadow_Depth_Skeletal_Animation_Renderer, renderable: *Pbr_Directional_Shadow_Depth_Skeletal_Animation_Renderable) {
    unbuffer_object(*renderer.psr, renderable.object_index);
    if free_index(*renderer.local_to_world_matrix_indices, renderable.local_to_world_index) set_cached_uniform(renderer.shader_program_gl_handle, *renderer.uniform_bindings.local_to_world_matrices[renderable.local_to_world_index], Matrix4_Identity);
    renderable.local_to_world_index = 0;
    renderable.object_index = 0;
}


queue_render :: (using renderer: *Pbr_Directional_Shadow_Depth_Skeletal_Animation_Renderer, renderable: Pbr_Directional_Shadow_Depth_Skeletal_Animation_Renderable) {
    queue_render(*renderer.psr, renderable.object_index);
}

Pbr_Directional_Shadow_Depth_Skeletal_Animation_Vertex_Source :: #string END_Pbr_Directional_Shadow_Depth_Skeletal_Animation_Vertex_Source
#version 330 core
// Generated from Jai procedure skeletal_animation_shadow_depth_vertex_shader.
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
in vec3 normal;
in vec3 tangent;
in vec2 uv;
in int material_index;
in uint local_to_world_index;
in uvec4 bone_indices;
in vec4 bone_weights;
uniform mat4 local_to_world_matrices[1024];
uniform mat4 world_to_light_clip;
uniform mat4 bone_transforms[100];

vec4 jai_lit_material_bone_transform(mat4 table[100], int index, vec4 value) {
    return (table[index] * value);
}

vec4 jai_lit_material_skeletal_animation_contribution(mat4 table[100], uint index, float weight, vec4 value) {
    if (((index >= 100u) || (weight <= 0.0))) {
        return vec4(0.0);
    }
    return (jai_lit_material_bone_transform(table, int(index), value) * weight);
}

vec4 jai_lit_material_skeletal_animation(mat4 table[100], uvec4 indices, vec4 weights, vec4 value) {
    float total = 0.0;
    if (((indices.x < 100u) && (weights.x > 0.0))) {
        total += weights.x;
    }
    if (((indices.y < 100u) && (weights.y > 0.0))) {
        total += weights.y;
    }
    if (((indices.z < 100u) && (weights.z > 0.0))) {
        total += weights.z;
    }
    if (((indices.w < 100u) && (weights.w > 0.0))) {
        total += weights.w;
    }
    if ((total <= 0.0)) {
        return value;
    }
    return (((jai_lit_material_skeletal_animation_contribution(table, indices.x, weights.x, value) + jai_lit_material_skeletal_animation_contribution(table, indices.y, weights.y, value)) + jai_lit_material_skeletal_animation_contribution(table, indices.z, weights.z, value)) + jai_lit_material_skeletal_animation_contribution(table, indices.w, weights.w, value));
}

void main() {
    vec4 local = jai_lit_material_skeletal_animation(bone_transforms, bone_indices, bone_weights, vec4(position.x, position.y, position.z, 1.0));
    local.w = 1.0;
    vec4 world = (local_to_world_matrices[local_to_world_index] * local);
    gl_Position = (world_to_light_clip * world);
}

END_Pbr_Directional_Shadow_Depth_Skeletal_Animation_Vertex_Source

Pbr_Directional_Shadow_Depth_Skeletal_Animation_Fragment_Source :: #string END_Pbr_Directional_Shadow_Depth_Skeletal_Animation_Fragment_Source
#version 330 core
// Generated from Jai procedure shadow_depth_fragment_shader.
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
layout(location=0) out vec4 gpu_rendering_pipeline_stage_attachment_color;

void main() {
    gpu_rendering_pipeline_stage_attachment_color = vec4(0.0, 0.0, 0.0, 1.0);
}

END_Pbr_Directional_Shadow_Depth_Skeletal_Animation_Fragment_Source
