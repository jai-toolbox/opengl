// auto-generated renderer for shader: Blinn_Phong
// do not edit manually.

#scope_file
vertex_source :: #import "tbx/virtual_gpu_rendering/shaders/lit_material";
fragment_source :: #import "tbx/virtual_gpu_rendering/shaders/blinn_phong";
#scope_export
Blinn_Phong_original_vertex_shader :: vertex_source.lit_material_vertex_shader;
Blinn_Phong_original_fragment_shader :: fragment_source.blinn_phong_fragment_shader;

#scope_file
Uniform_Bindings :: struct {
    world_to_camera: Cached_Uniform(Matrix4);
    camera_to_clip: Cached_Uniform(Matrix4);
    packed_material_textures: struct {
        textures: Cached_Uniform(GL_Texture_Unit);
        bounding_boxes: Cached_Uniform(GL_Texture_Unit);
        materials: Cached_Uniform(GL_Texture_Unit);
    };
    camera_position: Cached_Uniform(Vector3);
    fallback_light_direction: Cached_Uniform(Vector3);
    ambient: Cached_Uniform(float32);
    specular_strength: Cached_Uniform(float32);
    lights: struct {
        directional_count: Cached_Uniform(s32);
        point_count: Cached_Uniform(s32);
        spot_count: Cached_Uniform(s32);
        directional: [4] struct {
            direction: Cached_Uniform(Vector3);
            color: Cached_Uniform(Vector3);
            intensity: Cached_Uniform(float32);
            enabled: Cached_Uniform(bool);
        };
        point: [16] struct {
            position: Cached_Uniform(Vector3);
            color: Cached_Uniform(Vector3);
            intensity: Cached_Uniform(float32);
            range: Cached_Uniform(float32);
            enabled: Cached_Uniform(bool);
        };
        spot: [16] struct {
            position: Cached_Uniform(Vector3);
            direction: Cached_Uniform(Vector3);
            color: Cached_Uniform(Vector3);
            intensity: Cached_Uniform(float32);
            range: Cached_Uniform(float32);
            inner_cos: Cached_Uniform(float32);
            outer_cos: Cached_Uniform(float32);
            enabled: Cached_Uniform(bool);
        };
    };
    local_to_world_matrices: [1024] Cached_Uniform(Matrix4);
}
#scope_export


Blinn_Phong_Renderer :: struct {
    using #as psr : Per_Shader_Renderer = .{max_num_elements_in_each_buffer = 100000};


    local_to_world_matrix_indices: Index_Pool(1024);

    local_to_world_index_buffer_gl_handle : GL_Buffer_Handle;


    filter_samplers: [1] GL_Sampler_Handle;
    uniform_bindings: Uniform_Bindings;

    positions_buffer_gl_handle: GL_Buffer_Handle;
    normals_buffer_gl_handle: GL_Buffer_Handle;
    tangents_buffer_gl_handle: GL_Buffer_Handle;
    uvs_buffer_gl_handle: GL_Buffer_Handle;
    material_indices_buffer_gl_handle: GL_Buffer_Handle;


}


init :: (using renderer : *Blinn_Phong_Renderer) -> bool {
    vertex_shader_source := Blinn_Phong_Vertex_Source;
    fragment_shader_source := Blinn_Phong_Fragment_Source;

    if !init(*renderer.psr, vertex_shader_source, fragment_shader_source, max_num_elements_in_each_buffer) return false;
    init_buffers_no_data(renderer);

    assert(init(*renderer.local_to_world_matrix_indices, reserved_count = 1));

    cache_uniform_bindings(renderer);
    for *matrix: renderer.uniform_bindings.local_to_world_matrices if !set_cached_uniform(renderer.shader_program_gl_handle, matrix, Matrix4_Identity) return false;

    return true;
}


deinit :: (using renderer : *Blinn_Phong_Renderer) {
    renderer.uniform_bindings=.{};
    gl_delete_samplers(renderer.filter_samplers);
    deinit(*local_to_world_matrix_indices);

    deinit(*psr);

    gl_delete_buffer(positions_buffer_gl_handle);
    gl_delete_buffer(normals_buffer_gl_handle);
    gl_delete_buffer(tangents_buffer_gl_handle);
    gl_delete_buffer(uvs_buffer_gl_handle);
    gl_delete_buffer(material_indices_buffer_gl_handle);
    gl_delete_buffer(local_to_world_index_buffer_gl_handle);
}

// Refresh destinations after linking; existing owned CPU values survive a rebind.
cache_uniform_bindings :: (using renderer:*Blinn_Phong_Renderer) {
    initialize_sampler_units:=uniform_bindings.packed_material_textures.textures.binding.reference.program==0;
    rebind_cached_uniform(*uniform_bindings.world_to_camera,shader_program_gl_handle,"world_to_camera");
    rebind_cached_uniform(*uniform_bindings.camera_to_clip,shader_program_gl_handle,"camera_to_clip");
    rebind_cached_uniform(*uniform_bindings.packed_material_textures.textures,shader_program_gl_handle,"packed_material_textures.textures");
    rebind_cached_uniform(*uniform_bindings.packed_material_textures.bounding_boxes,shader_program_gl_handle,"packed_material_textures.bounding_boxes");
    rebind_cached_uniform(*uniform_bindings.packed_material_textures.materials,shader_program_gl_handle,"packed_material_textures.materials");
    rebind_cached_uniform(*uniform_bindings.camera_position,shader_program_gl_handle,"camera_position");
    rebind_cached_uniform(*uniform_bindings.fallback_light_direction,shader_program_gl_handle,"fallback_light_direction");
    rebind_cached_uniform(*uniform_bindings.ambient,shader_program_gl_handle,"ambient");
    rebind_cached_uniform(*uniform_bindings.specular_strength,shader_program_gl_handle,"specular_strength");
    rebind_cached_uniform(*uniform_bindings.lights.directional_count,shader_program_gl_handle,"lights.directional_count");
    rebind_cached_uniform(*uniform_bindings.lights.point_count,shader_program_gl_handle,"lights.point_count");
    rebind_cached_uniform(*uniform_bindings.lights.spot_count,shader_program_gl_handle,"lights.spot_count");
    for i:0..4-1 {
        rebind_cached_uniform(*uniform_bindings.lights.directional[i].direction,shader_program_gl_handle,tprint("lights.directional[%].direction", i));
        rebind_cached_uniform(*uniform_bindings.lights.directional[i].color,shader_program_gl_handle,tprint("lights.directional[%].color", i));
        rebind_cached_uniform(*uniform_bindings.lights.directional[i].intensity,shader_program_gl_handle,tprint("lights.directional[%].intensity", i));
        rebind_cached_uniform(*uniform_bindings.lights.directional[i].enabled,shader_program_gl_handle,tprint("lights.directional[%].enabled", i));
    }
    for i:0..16-1 {
        rebind_cached_uniform(*uniform_bindings.lights.point[i].position,shader_program_gl_handle,tprint("lights.point[%].position", i));
        rebind_cached_uniform(*uniform_bindings.lights.point[i].color,shader_program_gl_handle,tprint("lights.point[%].color", i));
        rebind_cached_uniform(*uniform_bindings.lights.point[i].intensity,shader_program_gl_handle,tprint("lights.point[%].intensity", i));
        rebind_cached_uniform(*uniform_bindings.lights.point[i].range,shader_program_gl_handle,tprint("lights.point[%].range", i));
        rebind_cached_uniform(*uniform_bindings.lights.point[i].enabled,shader_program_gl_handle,tprint("lights.point[%].enabled", i));
    }
    for i:0..16-1 {
        rebind_cached_uniform(*uniform_bindings.lights.spot[i].position,shader_program_gl_handle,tprint("lights.spot[%].position", i));
        rebind_cached_uniform(*uniform_bindings.lights.spot[i].direction,shader_program_gl_handle,tprint("lights.spot[%].direction", i));
        rebind_cached_uniform(*uniform_bindings.lights.spot[i].color,shader_program_gl_handle,tprint("lights.spot[%].color", i));
        rebind_cached_uniform(*uniform_bindings.lights.spot[i].intensity,shader_program_gl_handle,tprint("lights.spot[%].intensity", i));
        rebind_cached_uniform(*uniform_bindings.lights.spot[i].range,shader_program_gl_handle,tprint("lights.spot[%].range", i));
        rebind_cached_uniform(*uniform_bindings.lights.spot[i].inner_cos,shader_program_gl_handle,tprint("lights.spot[%].inner_cos", i));
        rebind_cached_uniform(*uniform_bindings.lights.spot[i].outer_cos,shader_program_gl_handle,tprint("lights.spot[%].outer_cos", i));
        rebind_cached_uniform(*uniform_bindings.lights.spot[i].enabled,shader_program_gl_handle,tprint("lights.spot[%].enabled", i));
    }
    for i:0..1024-1 {
        rebind_cached_uniform_array_element(*uniform_bindings.local_to_world_matrices[i],shader_program_gl_handle,"local_to_world_matrices",cast(s32)i);
    }
    if initialize_sampler_units {
    next_unit:GL_Texture_Unit;
    if gl_uniform_binding_is_valid(renderer.uniform_bindings.packed_material_textures.textures.binding) { set_cached_uniform(shader_program_gl_handle,*renderer.uniform_bindings.packed_material_textures.textures,next_unit); next_unit += 1; }
    if gl_uniform_binding_is_valid(renderer.uniform_bindings.packed_material_textures.bounding_boxes.binding) { set_cached_uniform(shader_program_gl_handle,*renderer.uniform_bindings.packed_material_textures.bounding_boxes,next_unit); next_unit += 1; }
    if gl_uniform_binding_is_valid(renderer.uniform_bindings.packed_material_textures.materials.binding) { set_cached_uniform(shader_program_gl_handle,*renderer.uniform_bindings.packed_material_textures.materials,next_unit); next_unit += 1; }
    }
}

// Draws flush automatically. Call explicitly before a manual draw or native readback.
// A borrowed matrix view uploads values without copying ownership.
flush_uniforms :: (renderer:*Blinn_Phong_Renderer, borrowed_local_to_world_matrices: []Cached_Uniform(Matrix4) = .[])->bool {
    if !set_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.local_to_world_matrices[0],Matrix4_Identity) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.world_to_camera) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.camera_to_clip) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.packed_material_textures.textures) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.packed_material_textures.bounding_boxes) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.packed_material_textures.materials) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.camera_position) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.fallback_light_direction) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.ambient) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.specular_strength) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.lights.directional_count) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.lights.point_count) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.lights.spot_count) return false;
    for *cached_element_0: renderer.uniform_bindings.lights.directional {
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.direction) return false;
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.color) return false;
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.intensity) return false;
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.enabled) return false;
    }
    for *cached_element_0: renderer.uniform_bindings.lights.point {
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.position) return false;
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.color) return false;
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.intensity) return false;
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.range) return false;
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.enabled) return false;
    }
    for *cached_element_0: renderer.uniform_bindings.lights.spot {
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.position) return false;
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.direction) return false;
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.color) return false;
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.intensity) return false;
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.range) return false;
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.inner_cos) return false;
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.outer_cos) return false;
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.enabled) return false;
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
set_uniform :: (renderer:*Blinn_Phong_Renderer, uniform:*Cached_Uniform($T), value:T)->bool {
    return set_cached_uniform(renderer.shader_program_gl_handle,uniform,value);
}

bind_texture_to_unit_selected_by_sampler_uniform :: (renderer:*Blinn_Phong_Renderer, sampler_uniform:*Cached_Uniform(GL_Texture_Unit), texture_handle:GL_Texture_Handle($Kind)) {
    // Binding a texture needs the current sampler unit before the draw flush.
    if !flush_cached_uniform(renderer.shader_program_gl_handle,sampler_uniform) return;
    if !gl_uniform_binding_is_valid(sampler_uniform.binding) return;
    gl_bind_texture_to_unit_selected_by_sampler_uniform(renderer.shader_program_gl_handle,gl_native_uniform_location(sampler_uniform.binding),texture_handle);
}



init_buffers_no_data :: (using apcr : *Blinn_Phong_Renderer) { // todo change renderer name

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



	gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, 0);
}

// todo ability to specify the transform matrix upon buffering?
buffer_object :: (
        using renderer: *Blinn_Phong_Renderer,
        indices : [] u32,
        positions : [] Vector3,
        normals : [] Vector3,
        tangents : [] Vector3,
        uvs : [] Vector2,
        material_indices : [] s32,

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
rebuffer_object :: (using renderer : *Blinn_Phong_Renderer, renderable : $T/interface Blinn_Phong_Renderable) {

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


    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, 0);
    gl_unbind_vertex_array();
}

// Indices are relative to this buffered object's first vertex.
update_object_indices :: (renderer : *Blinn_Phong_Renderer, object_index : u32, indices : [] u32) -> bool {
    return update_object_indices(*renderer.psr, object_index, indices);
}

update_object_indices :: (renderer : *Blinn_Phong_Renderer, renderable : $T/interface Blinn_Phong_Renderable, indices : [] u32) -> bool {
    return update_object_indices(renderer, renderable.object_index, indices);
}

queue_render :: (renderer : *Blinn_Phong_Renderer, object_index : u32) {
    queue_render(*renderer.psr, object_index);
}


// Release the geometry and matrix slot returned by buffer_object(vertices, indices).
unbuffer_object :: (renderer: *Blinn_Phong_Renderer, object_index: u32, local_to_world_index: u32) {
    unbuffer_object(*renderer.psr, object_index);
    if free_index(*renderer.local_to_world_matrix_indices, local_to_world_index) set_cached_uniform(renderer.shader_program_gl_handle, *renderer.uniform_bindings.local_to_world_matrices[local_to_world_index], Matrix4_Identity);
}

buffer_object :: (renderer : *Blinn_Phong_Renderer, vertices : [] Lit_Material_Vertex, indices : [] u32) -> (object_index: u32, local_to_world_index: u32, success: bool) {
    positions := NewArray(vertices.count, Vector3, initialized = false,, allocator = temp);
    normals := NewArray(vertices.count, Vector3, initialized = false,, allocator = temp);
    tangents := NewArray(vertices.count, Vector3, initialized = false,, allocator = temp);
    uvs := NewArray(vertices.count, Vector2, initialized = false,, allocator = temp);
    material_indices := NewArray(vertices.count, s32, initialized = false,, allocator = temp);
    for vertex, i: vertices {
        positions[i] = vertex.position;
        normals[i] = vertex.normal;
        tangents[i] = vertex.tangent;
        uvs[i] = vertex.uv;
        material_indices[i] = vertex.material_index;
    }
    index, matrix_slot, buffered := buffer_object(renderer, indices, positions, normals, tangents, uvs, material_indices, budgeter = null);
    return index, matrix_slot, buffered;
}


// Custom passes borrow this owner's authoritative cached values. Native upload
// needs contiguous matrices; stage only this temporary upload, never a second store.
upload_local_to_world_matrices_to_bound_shader_program :: (renderer: *Blinn_Phong_Renderer) -> bool {
    if gl_state.bound_shader_program == renderer.shader_program_gl_handle return flush_uniforms(renderer);
    if !set_cached_uniform(renderer.shader_program_gl_handle, *renderer.uniform_bindings.local_to_world_matrices[0], Matrix4_Identity) return false;
    count := renderer.local_to_world_matrix_indices.current_index;
    matrices := NewArray(count, Matrix4,, allocator = temp);
    for i: 0..count-1 matrices[i] = renderer.uniform_bindings.local_to_world_matrices[i].value;
    return gl_upload_matrix_array_to_bound_shader_program("local_to_world_matrices", matrices);
}

set_local_to_world_matrix :: (renderer: *Blinn_Phong_Renderer, renderable: Blinn_Phong_Renderable, matrix: Matrix4) {
    index := renderable.local_to_world_index;
    if index == 0 {
        set_cached_uniform(renderer.shader_program_gl_handle, *renderer.uniform_bindings.local_to_world_matrices[0], Matrix4_Identity);
        return;
    }
    if index_is_allocated(*renderer.local_to_world_matrix_indices, index)
        set_cached_uniform(renderer.shader_program_gl_handle, *renderer.uniform_bindings.local_to_world_matrices[index], matrix);
}

render :: (using renderer : *Blinn_Phong_Renderer, primitive_mode: GL_Primitive_Topology = .TRIANGLES) {

    // todo think about if we should be using temporary storage.

    gl_bind_shader_program(shader_program_gl_handle);



    gl_bind_vertex_array(vertex_attribute_array_gl_handle);
    index_count := prepare_index_buffer_for_queued_objects(*renderer.psr);
    if !flush_uniforms(renderer) {gl_unbind_vertex_array();gl_unbind_shader_program();return;}
    filter_changes:=gl_start_state_recording();
    defer if filter_changes.active gl_restore_state_changes(filter_changes);
    gl_bind_texture_filter_for_draw(renderer.shader_program_gl_handle, gl_native_uniform_location(renderer.uniform_bindings.packed_material_textures.textures.binding), .TEXTURE_2D_ARRAY, .LINEAR, *renderer.filter_samplers[0]);
    gl_draw_indexed_vertices_from_bound_vertex_array(
        primitive_mode,
        index_count,
        GL_UNSIGNED_INT,
        cast(*void) 0);
    gl_restore_state_changes(filter_changes);
    array_reset(*object_indices_to_render_this_frame);

    gl_unbind_vertex_array();
    gl_unbind_shader_program();
}


Blinn_Phong_Renderable :: struct {
    indices : [..] u32;
    object_index : u32;

    local_to_world_index : u32;

    positions: [..] Vector3;
    normals: [..] Vector3;
    tangents: [..] Vector3;
    uvs: [..] Vector2;
    material_indices: [..] s32;

}


Blinn_Phong_Geometry :: struct {
    indices : [..] u32;
    positions: [..] Vector3;
    normals: [..] Vector3;
    tangents: [..] Vector3;
    uvs: [..] Vector2;
    material_indices: [..] s32;
}

assign_geometry_copy :: (renderable: *Blinn_Phong_Renderable, geometry: $T/interface Blinn_Phong_Geometry) {
    array_copy(*renderable.indices, geometry.indices);
    array_copy(*renderable.positions, geometry.positions);
    array_copy(*renderable.normals, geometry.normals);
    array_copy(*renderable.tangents, geometry.tangents);
    array_copy(*renderable.uvs, geometry.uvs);
    array_copy(*renderable.material_indices, geometry.material_indices);
}

assign_geometry :: (renderable: *Blinn_Phong_Renderable, geometry: $T/interface Blinn_Phong_Geometry) {
    renderable.indices = geometry.indices;
    renderable.positions = geometry.positions;
    renderable.normals = geometry.normals;
    renderable.tangents = geometry.tangents;
    renderable.uvs = geometry.uvs;
    renderable.material_indices = geometry.material_indices;
}


deinit :: (renderable: *Blinn_Phong_Renderable) {
    array_free(renderable.indices);
    array_free(renderable.positions);
    array_free(renderable.normals);
    array_free(renderable.tangents);
    array_free(renderable.uvs);
    array_free(renderable.material_indices);
}

/*

so deinit exists but also unbuffer object exists, the difference is that deinit takes in a renderable and frees its CPU-side arrays and resets its transform slot, whereas unbuffer_object only frees the GPU-side virtual allocation, leaving the CPU data intact for potential re-buffering later.

*/
deinit :: (renderable: *Blinn_Phong_Renderable, renderer: *Blinn_Phong_Renderer) {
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
}


buffer_object :: (
    using renderer : *Blinn_Phong_Renderer,
    renderable : *$T/interface Blinn_Phong_Renderable,
    budgeter: *GL_Budgeter = null,
) -> success: bool {


    object_index, local_to_world_index, success := buffer_object(renderer,
            renderable.indices,

            renderable.positions,
            renderable.normals,
            renderable.tangents,
            renderable.uvs,
            renderable.material_indices,
            budgeter
    );

    if success {
        renderable.object_index = object_index;
        renderable.local_to_world_index = local_to_world_index;

    };
    return success;
}


unbuffer_object :: (renderer: *Blinn_Phong_Renderer, renderable: *Blinn_Phong_Renderable) {
    unbuffer_object(*renderer.psr, renderable.object_index);
    if free_index(*renderer.local_to_world_matrix_indices, renderable.local_to_world_index) set_cached_uniform(renderer.shader_program_gl_handle, *renderer.uniform_bindings.local_to_world_matrices[renderable.local_to_world_index], Matrix4_Identity);
    renderable.local_to_world_index = 0;
    renderable.object_index = 0;
}


queue_render :: (using renderer: *Blinn_Phong_Renderer, renderable: Blinn_Phong_Renderable) {
    queue_render(*renderer.psr, renderable.object_index);
}

Blinn_Phong_Vertex_Source :: #string END_Blinn_Phong_Vertex_Source
#version 330 core
// Generated from Jai procedure lit_material_vertex_shader.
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
struct Lit_Material_Transform_Result {
    vec4 position;
    vec3 normal;
    vec3 tangent;
};
struct GLSL_Vertex_Shader_Input_Built_In_Variables {
    int vertex_index;
    int instance_index;
};
struct Lit_Material_Vertex {
    vec3 position;
    vec3 normal;
    vec3 tangent;
    vec2 uv;
    int material_index;
    uint local_to_world_index;
    GLSL_Vertex_Shader_Input_Built_In_Variables gpu;
};
in vec3 position;
in vec3 normal;
in vec3 tangent;
in vec2 uv;
in int material_index;
in uint local_to_world_index;
out vec3 passthrough_world_position;
out vec3 passthrough_normal;
out vec3 passthrough_tangent;
out vec2 passthrough_uv;
flat out int passthrough_material_index;
uniform mat4 local_to_world_matrices[1024];
uniform mat4 world_to_camera;
uniform mat4 camera_to_clip;

Lit_Material_Transform_Result jai_lit_material_world_geometry(mat4 local_to_world, Lit_Material_Vertex jai_var_input) {
    vec4 p = (local_to_world * vec4(jai_var_input.position.x, jai_var_input.position.y, jai_var_input.position.z, 1.0));
    vec4 n = (local_to_world * vec4(jai_var_input.normal.x, jai_var_input.normal.y, jai_var_input.normal.z, 0.0));
    vec4 t = (local_to_world * vec4(jai_var_input.tangent.x, jai_var_input.tangent.y, jai_var_input.tangent.z, 0.0));
    return Lit_Material_Transform_Result(p, normalize(vec3(n.x, n.y, n.z)), normalize(vec3(t.x, t.y, t.z)));
}

void main() {
    Lit_Material_Vertex jai_var_input;
    jai_var_input.position = position;
    jai_var_input.normal = normal;
    jai_var_input.tangent = tangent;
    jai_var_input.uv = uv;
    jai_var_input.material_index = material_index;
    jai_var_input.local_to_world_index = local_to_world_index;
    jai_var_input.gpu.vertex_index = gl_VertexID;
    jai_var_input.gpu.instance_index = gl_InstanceID;
    Lit_Material_Transform_Result world = jai_lit_material_world_geometry(local_to_world_matrices[jai_var_input.local_to_world_index], jai_var_input);
    gl_Position = ((camera_to_clip * world_to_camera) * world.position);
    passthrough_world_position = vec3(world.position.x, world.position.y, world.position.z);
    passthrough_normal = world.normal;
    passthrough_tangent = world.tangent;
    passthrough_uv = jai_var_input.uv;
    passthrough_material_index = jai_var_input.material_index;
}

END_Blinn_Phong_Vertex_Source

Blinn_Phong_Fragment_Source :: #string END_Blinn_Phong_Fragment_Source
#version 330 core
// Generated from Jai procedure blinn_phong_fragment_shader.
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
struct Packed_Material_Textures {
    TextureUnitSampler2DArray textures;
    TextureUnitSampler1D bounding_boxes;
    TextureUnitSampler1D materials;
};
struct Blinn_Phong_Surface {
    vec3 diffuse;
    vec3 specular;
    vec3 normal;
    float alpha;
    float shininess;
};
struct Lit_Material_Directional_Light {
    vec3 direction;
    vec3 color;
    float intensity;
    bool enabled;
};
struct Lit_Material_Point_Light {
    vec3 position;
    vec3 color;
    float intensity;
    float range;
    bool enabled;
};
struct Lit_Material_Spot_Light {
    vec3 position;
    vec3 direction;
    vec3 color;
    float intensity;
    float range;
    float inner_cos;
    float outer_cos;
    bool enabled;
};
struct Lit_Material_Lights {
    int directional_count;
    int point_count;
    int spot_count;
    Lit_Material_Directional_Light directional[4];
    Lit_Material_Point_Light point[16];
    Lit_Material_Spot_Light spot[16];
};
in vec3 passthrough_world_position;
in vec3 passthrough_normal;
in vec3 passthrough_tangent;
in vec2 passthrough_uv;
flat in int passthrough_material_index;
layout(location=0) out vec4 gpu_rendering_pipeline_stage_attachment_color;
uniform Packed_Material_Textures packed_material_textures;
uniform vec3 camera_position;
uniform vec3 fallback_light_direction;
uniform float ambient;
uniform float specular_strength;
uniform Lit_Material_Lights lights;

vec4 jai_packed_material_sample(Packed_Material_Textures resources, vec2 uv, float layer, float box_index, vec4 fallback) {
    if (((layer < 0.0) || (box_index < 0.0))) {
        return fallback;
    }
    vec4 box = texelFetch(resources.bounding_boxes, int(box_index), 0);
    return texture(resources.textures, vec3((box.x + (fract(uv.x) * box.z)), (box.y + (fract(uv.y) * box.w)), layer));
}

vec3 jai_lit_material_normal_map(vec3 normal, vec3 tangent, vec4 sample, float scale) {
    vec3 n = normalize(normal);
    vec3 t = normalize((tangent - (n * dot(n, tangent))));
    vec3 b = normalize(cross(n, t));
    return normalize((((t * (((sample.x * 2.0) - 1.0) * scale)) + (b * (((sample.y * 2.0) - 1.0) * scale))) + (n * ((sample.z * 2.0) - 1.0))));
}

vec3 jai_lit_material_multiply(vec3 a, vec3 b) {
    return vec3((a.x * b.x), (a.y * b.y), (a.z * b.z));
}

vec3 jai_blinn_phong_light(Blinn_Phong_Surface surface, vec3 direction_to_camera, vec3 direction_to_light, vec3 light_radiance, float specular_strength) {
    float diffuse_weight = max(dot(surface.normal, direction_to_light), 0.0);
    vec3 halfway_direction = normalize((direction_to_light + direction_to_camera));
    float specular_weight = (pow(max(dot(surface.normal, halfway_direction), 0.0), surface.shininess) * specular_strength);
    return jai_lit_material_multiply(((surface.diffuse * diffuse_weight) + (surface.specular * specular_weight)), light_radiance);
}

void main() {
    int first_material_texel = (passthrough_material_index * 5);
    vec4 diffuse_texture_reference = texelFetch(packed_material_textures.materials, first_material_texel, 0);
    vec4 diffuse_color_factor = texelFetch(packed_material_textures.materials, (first_material_texel + 1), 0);
    vec4 normal_texture_reference = texelFetch(packed_material_textures.materials, (first_material_texel + 2), 0);
    vec4 specular_glossiness_texture_reference = texelFetch(packed_material_textures.materials, (first_material_texel + 3), 0);
    vec4 specular_color_factor = texelFetch(packed_material_textures.materials, (first_material_texel + 4), 0);
    vec4 sampled_diffuse_color = jai_packed_material_sample(packed_material_textures, passthrough_uv, diffuse_texture_reference.x, diffuse_texture_reference.y, vec4(1.0, 1.0, 1.0, 1.0));
    vec4 sampled_specular_glossiness = jai_packed_material_sample(packed_material_textures, passthrough_uv, specular_glossiness_texture_reference.x, specular_glossiness_texture_reference.y, vec4(1.0, 1.0, 1.0, 1.0));
    vec3 surface_normal = normalize(passthrough_normal);
    if (((normal_texture_reference.x >= 0.0) && (normal_texture_reference.y >= 0.0))) {
        vec4 sampled_normal_map = jai_packed_material_sample(packed_material_textures, passthrough_uv, normal_texture_reference.x, normal_texture_reference.y, vec4(0.5, 0.5, 1.0, 1.0));
        surface_normal = jai_lit_material_normal_map(surface_normal, passthrough_tangent, sampled_normal_map, normal_texture_reference.z);
    }
    float sampled_glossiness = sampled_specular_glossiness.w;
    float glossiness_factor = specular_glossiness_texture_reference.z;
    float glossiness = clamp((sampled_glossiness * glossiness_factor), 0.0, 1.0);
    vec3 diffuse_color = vec3((sampled_diffuse_color.x * diffuse_color_factor.x), (sampled_diffuse_color.y * diffuse_color_factor.y), (sampled_diffuse_color.z * diffuse_color_factor.z));
    vec3 specular_color = vec3((sampled_specular_glossiness.x * specular_color_factor.x), (sampled_specular_glossiness.y * specular_color_factor.y), (sampled_specular_glossiness.z * specular_color_factor.z));
    float opacity = (sampled_diffuse_color.w * diffuse_color_factor.w);
    float shininess = (2.0 + ((glossiness * glossiness) * 254.0));
    Blinn_Phong_Surface surface = Blinn_Phong_Surface(diffuse_color, specular_color, surface_normal, opacity, shininess);
    vec3 direction_to_camera = normalize((camera_position - passthrough_world_position));
    vec3 lit_color = (surface.diffuse * ambient);
    for (int light_index = 0, jai_glsl_range_end_0 = (clamp(lights.directional_count, 0, 4) - 1); light_index <= jai_glsl_range_end_0; ++light_index) {
        Lit_Material_Directional_Light directional_light = lights.directional[light_index];
        if (!(directional_light.enabled)) {
            continue;
        }
        lit_color += jai_blinn_phong_light(surface, direction_to_camera, normalize(directional_light.direction), (directional_light.color * directional_light.intensity), specular_strength);
    }
    for (int light_index = 0, jai_glsl_range_end_1 = (clamp(lights.point_count, 0, 16) - 1); light_index <= jai_glsl_range_end_1; ++light_index) {
        Lit_Material_Point_Light point_light = lights.point[light_index];
        if (!(point_light.enabled)) {
            continue;
        }
        vec3 offset_to_light = (point_light.position - passthrough_world_position);
        float distance_to_light = sqrt(max(dot(offset_to_light, offset_to_light), 0.0001));
        float range_fade = 1.0;
        if ((point_light.range > 0.0)) {
            range_fade = clamp((1.0 - (distance_to_light / point_light.range)), 0.0, 1.0);
        }
        lit_color += jai_blinn_phong_light(surface, direction_to_camera, (offset_to_light / distance_to_light), (point_light.color * ((point_light.intensity * range_fade) * range_fade)), specular_strength);
    }
    for (int light_index = 0, jai_glsl_range_end_2 = (clamp(lights.spot_count, 0, 16) - 1); light_index <= jai_glsl_range_end_2; ++light_index) {
        Lit_Material_Spot_Light spot_light = lights.spot[light_index];
        if (!(spot_light.enabled)) {
            continue;
        }
        vec3 offset_to_light = (spot_light.position - passthrough_world_position);
        float distance_to_light = sqrt(max(dot(offset_to_light, offset_to_light), 0.0001));
        vec3 direction_to_light = (offset_to_light / distance_to_light);
        float spot_angle_cosine = dot(normalize(spot_light.direction), -(direction_to_light));
        float cone_fade = clamp(((spot_angle_cosine - spot_light.outer_cos) / max((spot_light.inner_cos - spot_light.outer_cos), 0.0001)), 0.0, 1.0);
        float range_fade = 1.0;
        if ((spot_light.range > 0.0)) {
            range_fade = clamp((1.0 - (distance_to_light / spot_light.range)), 0.0, 1.0);
        }
        lit_color += jai_blinn_phong_light(surface, direction_to_camera, direction_to_light, (spot_light.color * (((spot_light.intensity * cone_fade) * range_fade) * range_fade)), specular_strength);
    }
    if ((((lights.directional_count == 0) && (lights.point_count == 0)) && (lights.spot_count == 0))) {
        lit_color += jai_blinn_phong_light(surface, direction_to_camera, normalize(fallback_light_direction), vec3(1.0, 1.0, 1.0), specular_strength);
    }
    gpu_rendering_pipeline_stage_attachment_color = vec4(clamp(lit_color.x, 0.0, 1.0), clamp(lit_color.y, 0.0, 1.0), clamp(lit_color.z, 0.0, 1.0), surface.alpha);
}

END_Blinn_Phong_Fragment_Source
