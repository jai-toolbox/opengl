// auto-generated renderer for shader: Pbr_Directional_Shadows_Skeletal_Animation
// do not edit manually.

#scope_file
vertex_source :: #import "tbx/virtual_gpu_rendering/shaders/lit_material";
fragment_source :: #import "tbx/virtual_gpu_rendering/shaders/pbr_shadows";
#scope_export
Pbr_Directional_Shadows_Skeletal_Animation_original_vertex_shader :: vertex_source.skeletal_animation_lit_material_vertex_shader;
Pbr_Directional_Shadows_Skeletal_Animation_original_fragment_shader :: fragment_source.pbr_shadow_fragment_shader;

#scope_file
Uniform_Bindings :: struct {
    world_to_camera: Cached_Uniform(Matrix4);
    camera_to_clip: Cached_Uniform(Matrix4);
    bone_transforms: [100] Cached_Uniform(Matrix4);
    fragment_uniforms: struct {
        pbr: struct {
            resources: struct {
                textures: Cached_Uniform(GL_Texture_Unit);
                bounding_boxes: Cached_Uniform(GL_Texture_Unit);
                materials: Cached_Uniform(GL_Texture_Unit);
            };
            camera_position: Cached_Uniform(Vector3);
            ambient_strength: Cached_Uniform(float32);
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
        };
        world_to_light_clip: Cached_Uniform(Matrix4);
        shadow_map: Cached_Uniform(GL_Texture_Unit);
        shadow_enabled: Cached_Uniform(bool);
    };
    local_to_world_matrices: [1024] Cached_Uniform(Matrix4);
}
#scope_export


Pbr_Directional_Shadows_Skeletal_Animation_Renderer :: struct {
    using #as psr : Per_Shader_Renderer = .{max_num_elements_in_each_buffer = 100000};


    local_to_world_matrix_indices: Index_Pool(1024);

    local_to_world_index_buffer_gl_handle : GL_Buffer_Handle;


    filter_samplers: [2] GL_Sampler_Handle;
    uniform_bindings: Uniform_Bindings;

    positions_buffer_gl_handle: GL_Buffer_Handle;
    normals_buffer_gl_handle: GL_Buffer_Handle;
    tangents_buffer_gl_handle: GL_Buffer_Handle;
    uvs_buffer_gl_handle: GL_Buffer_Handle;
    material_indices_buffer_gl_handle: GL_Buffer_Handle;
    bone_indices_buffer_gl_handle: GL_Buffer_Handle;
    bone_weights_buffer_gl_handle: GL_Buffer_Handle;


}


init :: (using renderer : *Pbr_Directional_Shadows_Skeletal_Animation_Renderer) -> bool {
    vertex_shader_source := Pbr_Directional_Shadows_Skeletal_Animation_Vertex_Source;
    fragment_shader_source := Pbr_Directional_Shadows_Skeletal_Animation_Fragment_Source;

    if !init(*renderer.psr, vertex_shader_source, fragment_shader_source, max_num_elements_in_each_buffer) return false;
    init_buffers_no_data(renderer);

    assert(init(*renderer.local_to_world_matrix_indices, reserved_count = 1));

    cache_uniform_bindings(renderer);
    for *matrix: renderer.uniform_bindings.local_to_world_matrices if !set_cached_uniform(renderer.shader_program_gl_handle, matrix, Matrix4_Identity) return false;

    return true;
}


deinit :: (using renderer : *Pbr_Directional_Shadows_Skeletal_Animation_Renderer) {
    renderer.uniform_bindings=.{};
    gl_delete_samplers(renderer.filter_samplers);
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
cache_uniform_bindings :: (using renderer:*Pbr_Directional_Shadows_Skeletal_Animation_Renderer) {
    initialize_sampler_units:=uniform_bindings.fragment_uniforms.pbr.resources.textures.binding.reference.program==0;
    rebind_cached_uniform(*uniform_bindings.world_to_camera,shader_program_gl_handle,"world_to_camera");
    rebind_cached_uniform(*uniform_bindings.camera_to_clip,shader_program_gl_handle,"camera_to_clip");
    for i:0..100-1 {
        rebind_cached_uniform_array_element(*uniform_bindings.bone_transforms[i],shader_program_gl_handle,"bone_transforms",cast(s32)i);
    }
    rebind_cached_uniform(*uniform_bindings.fragment_uniforms.pbr.resources.textures,shader_program_gl_handle,"fragment_uniforms.pbr.resources.textures");
    rebind_cached_uniform(*uniform_bindings.fragment_uniforms.pbr.resources.bounding_boxes,shader_program_gl_handle,"fragment_uniforms.pbr.resources.bounding_boxes");
    rebind_cached_uniform(*uniform_bindings.fragment_uniforms.pbr.resources.materials,shader_program_gl_handle,"fragment_uniforms.pbr.resources.materials");
    rebind_cached_uniform(*uniform_bindings.fragment_uniforms.pbr.camera_position,shader_program_gl_handle,"fragment_uniforms.pbr.camera_position");
    rebind_cached_uniform(*uniform_bindings.fragment_uniforms.pbr.ambient_strength,shader_program_gl_handle,"fragment_uniforms.pbr.ambient_strength");
    rebind_cached_uniform(*uniform_bindings.fragment_uniforms.pbr.lights.directional_count,shader_program_gl_handle,"fragment_uniforms.pbr.lights.directional_count");
    rebind_cached_uniform(*uniform_bindings.fragment_uniforms.pbr.lights.point_count,shader_program_gl_handle,"fragment_uniforms.pbr.lights.point_count");
    rebind_cached_uniform(*uniform_bindings.fragment_uniforms.pbr.lights.spot_count,shader_program_gl_handle,"fragment_uniforms.pbr.lights.spot_count");
    for i:0..4-1 {
        rebind_cached_uniform(*uniform_bindings.fragment_uniforms.pbr.lights.directional[i].direction,shader_program_gl_handle,tprint("fragment_uniforms.pbr.lights.directional[%].direction", i));
        rebind_cached_uniform(*uniform_bindings.fragment_uniforms.pbr.lights.directional[i].color,shader_program_gl_handle,tprint("fragment_uniforms.pbr.lights.directional[%].color", i));
        rebind_cached_uniform(*uniform_bindings.fragment_uniforms.pbr.lights.directional[i].intensity,shader_program_gl_handle,tprint("fragment_uniforms.pbr.lights.directional[%].intensity", i));
        rebind_cached_uniform(*uniform_bindings.fragment_uniforms.pbr.lights.directional[i].enabled,shader_program_gl_handle,tprint("fragment_uniforms.pbr.lights.directional[%].enabled", i));
    }
    for i:0..16-1 {
        rebind_cached_uniform(*uniform_bindings.fragment_uniforms.pbr.lights.point[i].position,shader_program_gl_handle,tprint("fragment_uniforms.pbr.lights.point[%].position", i));
        rebind_cached_uniform(*uniform_bindings.fragment_uniforms.pbr.lights.point[i].color,shader_program_gl_handle,tprint("fragment_uniforms.pbr.lights.point[%].color", i));
        rebind_cached_uniform(*uniform_bindings.fragment_uniforms.pbr.lights.point[i].intensity,shader_program_gl_handle,tprint("fragment_uniforms.pbr.lights.point[%].intensity", i));
        rebind_cached_uniform(*uniform_bindings.fragment_uniforms.pbr.lights.point[i].range,shader_program_gl_handle,tprint("fragment_uniforms.pbr.lights.point[%].range", i));
        rebind_cached_uniform(*uniform_bindings.fragment_uniforms.pbr.lights.point[i].enabled,shader_program_gl_handle,tprint("fragment_uniforms.pbr.lights.point[%].enabled", i));
    }
    for i:0..16-1 {
        rebind_cached_uniform(*uniform_bindings.fragment_uniforms.pbr.lights.spot[i].position,shader_program_gl_handle,tprint("fragment_uniforms.pbr.lights.spot[%].position", i));
        rebind_cached_uniform(*uniform_bindings.fragment_uniforms.pbr.lights.spot[i].direction,shader_program_gl_handle,tprint("fragment_uniforms.pbr.lights.spot[%].direction", i));
        rebind_cached_uniform(*uniform_bindings.fragment_uniforms.pbr.lights.spot[i].color,shader_program_gl_handle,tprint("fragment_uniforms.pbr.lights.spot[%].color", i));
        rebind_cached_uniform(*uniform_bindings.fragment_uniforms.pbr.lights.spot[i].intensity,shader_program_gl_handle,tprint("fragment_uniforms.pbr.lights.spot[%].intensity", i));
        rebind_cached_uniform(*uniform_bindings.fragment_uniforms.pbr.lights.spot[i].range,shader_program_gl_handle,tprint("fragment_uniforms.pbr.lights.spot[%].range", i));
        rebind_cached_uniform(*uniform_bindings.fragment_uniforms.pbr.lights.spot[i].inner_cos,shader_program_gl_handle,tprint("fragment_uniforms.pbr.lights.spot[%].inner_cos", i));
        rebind_cached_uniform(*uniform_bindings.fragment_uniforms.pbr.lights.spot[i].outer_cos,shader_program_gl_handle,tprint("fragment_uniforms.pbr.lights.spot[%].outer_cos", i));
        rebind_cached_uniform(*uniform_bindings.fragment_uniforms.pbr.lights.spot[i].enabled,shader_program_gl_handle,tprint("fragment_uniforms.pbr.lights.spot[%].enabled", i));
    }
    rebind_cached_uniform(*uniform_bindings.fragment_uniforms.world_to_light_clip,shader_program_gl_handle,"fragment_uniforms.world_to_light_clip");
    rebind_cached_uniform(*uniform_bindings.fragment_uniforms.shadow_map,shader_program_gl_handle,"fragment_uniforms.shadow_map");
    rebind_cached_uniform(*uniform_bindings.fragment_uniforms.shadow_enabled,shader_program_gl_handle,"fragment_uniforms.shadow_enabled");
    for i:0..1024-1 {
        rebind_cached_uniform_array_element(*uniform_bindings.local_to_world_matrices[i],shader_program_gl_handle,"local_to_world_matrices",cast(s32)i);
    }
    if initialize_sampler_units {
    next_unit:GL_Texture_Unit;
    if gl_uniform_binding_is_valid(renderer.uniform_bindings.fragment_uniforms.pbr.resources.textures.binding) { set_cached_uniform(shader_program_gl_handle,*renderer.uniform_bindings.fragment_uniforms.pbr.resources.textures,next_unit); next_unit += 1; }
    if gl_uniform_binding_is_valid(renderer.uniform_bindings.fragment_uniforms.pbr.resources.bounding_boxes.binding) { set_cached_uniform(shader_program_gl_handle,*renderer.uniform_bindings.fragment_uniforms.pbr.resources.bounding_boxes,next_unit); next_unit += 1; }
    if gl_uniform_binding_is_valid(renderer.uniform_bindings.fragment_uniforms.pbr.resources.materials.binding) { set_cached_uniform(shader_program_gl_handle,*renderer.uniform_bindings.fragment_uniforms.pbr.resources.materials,next_unit); next_unit += 1; }
    if gl_uniform_binding_is_valid(renderer.uniform_bindings.fragment_uniforms.shadow_map.binding) { set_cached_uniform(shader_program_gl_handle,*renderer.uniform_bindings.fragment_uniforms.shadow_map,next_unit); next_unit += 1; }
    }
}

// Draws flush automatically. Call explicitly before a manual draw or native readback.
// A borrowed matrix view uploads values without copying ownership.
flush_uniforms :: (renderer:*Pbr_Directional_Shadows_Skeletal_Animation_Renderer, borrowed_local_to_world_matrices: []Cached_Uniform(Matrix4) = .[])->bool {
    if !set_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.local_to_world_matrices[0],Matrix4_Identity) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.world_to_camera) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.camera_to_clip) return false;
    for *cached_element_0: renderer.uniform_bindings.bone_transforms {
        if !flush_cached_uniform(renderer.shader_program_gl_handle,cached_element_0) return false;
    }
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.fragment_uniforms.pbr.resources.textures) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.fragment_uniforms.pbr.resources.bounding_boxes) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.fragment_uniforms.pbr.resources.materials) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.fragment_uniforms.pbr.camera_position) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.fragment_uniforms.pbr.ambient_strength) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.fragment_uniforms.pbr.lights.directional_count) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.fragment_uniforms.pbr.lights.point_count) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.fragment_uniforms.pbr.lights.spot_count) return false;
    for *cached_element_0: renderer.uniform_bindings.fragment_uniforms.pbr.lights.directional {
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.direction) return false;
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.color) return false;
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.intensity) return false;
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.enabled) return false;
    }
    for *cached_element_0: renderer.uniform_bindings.fragment_uniforms.pbr.lights.point {
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.position) return false;
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.color) return false;
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.intensity) return false;
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.range) return false;
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.enabled) return false;
    }
    for *cached_element_0: renderer.uniform_bindings.fragment_uniforms.pbr.lights.spot {
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.position) return false;
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.direction) return false;
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.color) return false;
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.intensity) return false;
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.range) return false;
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.inner_cos) return false;
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.outer_cos) return false;
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.enabled) return false;
    }
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.fragment_uniforms.world_to_light_clip) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.fragment_uniforms.shadow_map) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.fragment_uniforms.shadow_enabled) return false;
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
set_uniform :: (renderer:*Pbr_Directional_Shadows_Skeletal_Animation_Renderer, uniform:*Cached_Uniform($T), value:T)->bool {
    return set_cached_uniform(renderer.shader_program_gl_handle,uniform,value);
}

bind_texture_to_unit_selected_by_sampler_uniform :: (renderer:*Pbr_Directional_Shadows_Skeletal_Animation_Renderer, sampler_uniform:*Cached_Uniform(GL_Texture_Unit), texture_handle:GL_Texture_Handle($Kind)) {
    // Binding a texture needs the current sampler unit before the draw flush.
    if !flush_cached_uniform(renderer.shader_program_gl_handle,sampler_uniform) return;
    if !gl_uniform_binding_is_valid(sampler_uniform.binding) return;
    gl_bind_texture_to_unit_selected_by_sampler_uniform(renderer.shader_program_gl_handle,gl_native_uniform_location(sampler_uniform.binding),texture_handle);
}



init_buffers_no_data :: (using apcr : *Pbr_Directional_Shadows_Skeletal_Animation_Renderer) { // todo change renderer name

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
        using renderer: *Pbr_Directional_Shadows_Skeletal_Animation_Renderer,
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
rebuffer_object :: (using renderer : *Pbr_Directional_Shadows_Skeletal_Animation_Renderer, renderable : $T/interface Pbr_Directional_Shadows_Skeletal_Animation_Renderable) {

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
update_object_indices :: (renderer : *Pbr_Directional_Shadows_Skeletal_Animation_Renderer, object_index : u32, indices : [] u32) -> bool {
    return update_object_indices(*renderer.psr, object_index, indices);
}

update_object_indices :: (renderer : *Pbr_Directional_Shadows_Skeletal_Animation_Renderer, renderable : $T/interface Pbr_Directional_Shadows_Skeletal_Animation_Renderable, indices : [] u32) -> bool {
    return update_object_indices(renderer, renderable.object_index, indices);
}

queue_render :: (renderer : *Pbr_Directional_Shadows_Skeletal_Animation_Renderer, object_index : u32) {
    queue_render(*renderer.psr, object_index);
}


// Release the geometry and matrix slot returned by buffer_object(vertices, indices).
unbuffer_object :: (renderer: *Pbr_Directional_Shadows_Skeletal_Animation_Renderer, object_index: u32, local_to_world_index: u32) {
    unbuffer_object(*renderer.psr, object_index);
    if free_index(*renderer.local_to_world_matrix_indices, local_to_world_index) set_cached_uniform(renderer.shader_program_gl_handle, *renderer.uniform_bindings.local_to_world_matrices[local_to_world_index], Matrix4_Identity);
}

buffer_object :: (renderer : *Pbr_Directional_Shadows_Skeletal_Animation_Renderer, vertices : [] Skeletal_Animation_Lit_Material_Vertex, indices : [] u32) -> (object_index: u32, local_to_world_index: u32, success: bool) {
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
upload_local_to_world_matrices_to_bound_shader_program :: (renderer: *Pbr_Directional_Shadows_Skeletal_Animation_Renderer) -> bool {
    if gl_state.bound_shader_program == renderer.shader_program_gl_handle return flush_uniforms(renderer);
    if !set_cached_uniform(renderer.shader_program_gl_handle, *renderer.uniform_bindings.local_to_world_matrices[0], Matrix4_Identity) return false;
    count := renderer.local_to_world_matrix_indices.current_index;
    matrices := NewArray(count, Matrix4,, allocator = temp);
    for i: 0..count-1 matrices[i] = renderer.uniform_bindings.local_to_world_matrices[i].value;
    return gl_upload_matrix_array_to_bound_shader_program("local_to_world_matrices", matrices);
}

set_local_to_world_matrix :: (renderer: *Pbr_Directional_Shadows_Skeletal_Animation_Renderer, renderable: Pbr_Directional_Shadows_Skeletal_Animation_Renderable, matrix: Matrix4) {
    index := renderable.local_to_world_index;
    if index == 0 {
        set_cached_uniform(renderer.shader_program_gl_handle, *renderer.uniform_bindings.local_to_world_matrices[0], Matrix4_Identity);
        return;
    }
    if index_is_allocated(*renderer.local_to_world_matrix_indices, index)
        set_cached_uniform(renderer.shader_program_gl_handle, *renderer.uniform_bindings.local_to_world_matrices[index], matrix);
}

render :: (using renderer : *Pbr_Directional_Shadows_Skeletal_Animation_Renderer, primitive_mode: GL_Primitive_Topology = .TRIANGLES) {

    // todo think about if we should be using temporary storage.

    gl_bind_shader_program(shader_program_gl_handle);



    gl_bind_vertex_array(vertex_attribute_array_gl_handle);
    index_count := prepare_index_buffer_for_queued_objects(*renderer.psr);
    if !flush_uniforms(renderer) {gl_unbind_vertex_array();gl_unbind_shader_program();return;}
    filter_changes:=gl_start_state_recording();
    defer if filter_changes.active gl_restore_state_changes(filter_changes);
    gl_bind_texture_filter_for_draw(renderer.shader_program_gl_handle, gl_native_uniform_location(renderer.uniform_bindings.fragment_uniforms.pbr.resources.textures.binding), .TEXTURE_2D_ARRAY, .LINEAR, *renderer.filter_samplers[0]);
    gl_bind_texture_filter_for_draw(renderer.shader_program_gl_handle, gl_native_uniform_location(renderer.uniform_bindings.fragment_uniforms.shadow_map.binding), .TEXTURE_2D, .NEAREST, *renderer.filter_samplers[1]);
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


Pbr_Directional_Shadows_Skeletal_Animation_Renderable :: struct {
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


Pbr_Directional_Shadows_Skeletal_Animation_Geometry :: struct {
    indices : [..] u32;
    positions: [..] Vector3;
    normals: [..] Vector3;
    tangents: [..] Vector3;
    uvs: [..] Vector2;
    material_indices: [..] s32;
    bone_indices: [..] Vector4ui;
    bone_weights: [..] Vector4;
}

assign_geometry_copy :: (renderable: *Pbr_Directional_Shadows_Skeletal_Animation_Renderable, geometry: $T/interface Pbr_Directional_Shadows_Skeletal_Animation_Geometry) {
    array_copy(*renderable.indices, geometry.indices);
    array_copy(*renderable.positions, geometry.positions);
    array_copy(*renderable.normals, geometry.normals);
    array_copy(*renderable.tangents, geometry.tangents);
    array_copy(*renderable.uvs, geometry.uvs);
    array_copy(*renderable.material_indices, geometry.material_indices);
    array_copy(*renderable.bone_indices, geometry.bone_indices);
    array_copy(*renderable.bone_weights, geometry.bone_weights);
}

assign_geometry :: (renderable: *Pbr_Directional_Shadows_Skeletal_Animation_Renderable, geometry: $T/interface Pbr_Directional_Shadows_Skeletal_Animation_Geometry) {
    renderable.indices = geometry.indices;
    renderable.positions = geometry.positions;
    renderable.normals = geometry.normals;
    renderable.tangents = geometry.tangents;
    renderable.uvs = geometry.uvs;
    renderable.material_indices = geometry.material_indices;
    renderable.bone_indices = geometry.bone_indices;
    renderable.bone_weights = geometry.bone_weights;
}


deinit :: (renderable: *Pbr_Directional_Shadows_Skeletal_Animation_Renderable) {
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
deinit :: (renderable: *Pbr_Directional_Shadows_Skeletal_Animation_Renderable, renderer: *Pbr_Directional_Shadows_Skeletal_Animation_Renderer) {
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
    using renderer : *Pbr_Directional_Shadows_Skeletal_Animation_Renderer,
    renderable : *$T/interface Pbr_Directional_Shadows_Skeletal_Animation_Renderable,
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


unbuffer_object :: (renderer: *Pbr_Directional_Shadows_Skeletal_Animation_Renderer, renderable: *Pbr_Directional_Shadows_Skeletal_Animation_Renderable) {
    unbuffer_object(*renderer.psr, renderable.object_index);
    if free_index(*renderer.local_to_world_matrix_indices, renderable.local_to_world_index) set_cached_uniform(renderer.shader_program_gl_handle, *renderer.uniform_bindings.local_to_world_matrices[renderable.local_to_world_index], Matrix4_Identity);
    renderable.local_to_world_index = 0;
    renderable.object_index = 0;
}


queue_render :: (using renderer: *Pbr_Directional_Shadows_Skeletal_Animation_Renderer, renderable: Pbr_Directional_Shadows_Skeletal_Animation_Renderable) {
    queue_render(*renderer.psr, renderable.object_index);
}

Pbr_Directional_Shadows_Skeletal_Animation_Vertex_Source :: #string END_Pbr_Directional_Shadows_Skeletal_Animation_Vertex_Source
#version 330 core
// Generated from Jai procedure skeletal_animation_lit_material_vertex_shader.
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
struct Skeletal_Animation_Lit_Material_Vertex {
    Lit_Material_Vertex lit_material;
    uvec4 bone_indices;
    vec4 bone_weights;
};
in vec3 position;
in vec3 normal;
in vec3 tangent;
in vec2 uv;
in int material_index;
in uint local_to_world_index;
in uvec4 bone_indices;
in vec4 bone_weights;
out vec3 passthrough_world_position;
out vec3 passthrough_normal;
out vec3 passthrough_tangent;
out vec2 passthrough_uv;
flat out int passthrough_material_index;
uniform mat4 local_to_world_matrices[1024];
uniform mat4 world_to_camera;
uniform mat4 camera_to_clip;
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

Lit_Material_Transform_Result jai_skeletal_animation_lit_material_world_geometry(mat4 local_to_world, mat4 bone_transforms[100], Skeletal_Animation_Lit_Material_Vertex jai_var_input) {
    vec4 p = jai_lit_material_skeletal_animation(bone_transforms, jai_var_input.bone_indices, jai_var_input.bone_weights, vec4(jai_var_input.lit_material.position.x, jai_var_input.lit_material.position.y, jai_var_input.lit_material.position.z, 1.0));
    vec4 n = jai_lit_material_skeletal_animation(bone_transforms, jai_var_input.bone_indices, jai_var_input.bone_weights, vec4(jai_var_input.lit_material.normal.x, jai_var_input.lit_material.normal.y, jai_var_input.lit_material.normal.z, 0.0));
    vec4 t = jai_lit_material_skeletal_animation(bone_transforms, jai_var_input.bone_indices, jai_var_input.bone_weights, vec4(jai_var_input.lit_material.tangent.x, jai_var_input.lit_material.tangent.y, jai_var_input.lit_material.tangent.z, 0.0));
    p.w = 1.0;
    p = (local_to_world * p);
    n = (local_to_world * n);
    t = (local_to_world * t);
    return Lit_Material_Transform_Result(p, normalize(vec3(n.x, n.y, n.z)), normalize(vec3(t.x, t.y, t.z)));
}

void main() {
    Skeletal_Animation_Lit_Material_Vertex jai_var_input;
    jai_var_input.lit_material.position = position;
    jai_var_input.lit_material.normal = normal;
    jai_var_input.lit_material.tangent = tangent;
    jai_var_input.lit_material.uv = uv;
    jai_var_input.lit_material.material_index = material_index;
    jai_var_input.lit_material.local_to_world_index = local_to_world_index;
    jai_var_input.lit_material.gpu.vertex_index = gl_VertexID;
    jai_var_input.lit_material.gpu.instance_index = gl_InstanceID;
    jai_var_input.bone_indices = bone_indices;
    jai_var_input.bone_weights = bone_weights;
    Lit_Material_Transform_Result world = jai_skeletal_animation_lit_material_world_geometry(local_to_world_matrices[jai_var_input.lit_material.local_to_world_index], bone_transforms, jai_var_input);
    gl_Position = ((camera_to_clip * world_to_camera) * world.position);
    passthrough_world_position = vec3(world.position.x, world.position.y, world.position.z);
    passthrough_normal = world.normal;
    passthrough_tangent = world.tangent;
    passthrough_uv = jai_var_input.lit_material.uv;
    passthrough_material_index = jai_var_input.lit_material.material_index;
}

END_Pbr_Directional_Shadows_Skeletal_Animation_Vertex_Source

Pbr_Directional_Shadows_Skeletal_Animation_Fragment_Source :: #string END_Pbr_Directional_Shadows_Skeletal_Animation_Fragment_Source
#version 330 core
// Generated from Jai procedure pbr_shadow_fragment_shader.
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
struct PBR_Surface {
    vec3 base_color;
    float alpha;
    float metallic;
    float roughness;
    vec3 normal;
};
struct Packed_Material_Textures {
    TextureUnitSampler2DArray textures;
    TextureUnitSampler1D bounding_boxes;
    TextureUnitSampler1D materials;
};
struct GLSL_Fragment_Shader_Input_Built_In_Variables {
    vec4 fragment_coord;
    bool front_facing;
    vec2 point_coord;
};
struct Lit_Material_Fragment_Input {
    GLSL_Fragment_Shader_Input_Built_In_Variables gpu;
    vec3 world_position;
    vec3 normal;
    vec3 tangent;
    vec2 uv;
    int material_index;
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
struct PBR_Fragment_Uniforms {
    Packed_Material_Textures resources;
    vec3 camera_position;
    float ambient_strength;
    Lit_Material_Lights lights;
};
struct PBR_Shadow_Fragment_Uniforms {
    PBR_Fragment_Uniforms pbr;
    mat4 world_to_light_clip;
    TextureUnitSampler2D shadow_map;
    bool shadow_enabled;
};
in vec3 passthrough_world_position;
in vec3 passthrough_normal;
in vec3 passthrough_tangent;
in vec2 passthrough_uv;
flat in int passthrough_material_index;
layout(location=0) out vec4 gpu_rendering_pipeline_stage_attachment_color;
uniform PBR_Shadow_Fragment_Uniforms fragment_uniforms;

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

PBR_Surface jai_pbr_surface(Packed_Material_Textures resources, Lit_Material_Fragment_Input jai_var_input) {
    int index = (jai_var_input.material_index * 4);
    vec4 base_slot = texelFetch(resources.materials, index, 0);
    vec4 factor = texelFetch(resources.materials, (index + 1), 0);
    vec4 normal_slot = texelFetch(resources.materials, (index + 2), 0);
    vec4 mr_slot = texelFetch(resources.materials, (index + 3), 0);
    vec4 base = jai_packed_material_sample(resources, jai_var_input.uv, base_slot.x, base_slot.y, vec4(1.0, 1.0, 1.0, 1.0));
    vec4 mr = jai_packed_material_sample(resources, jai_var_input.uv, mr_slot.x, mr_slot.y, vec4(1.0, 1.0, 1.0, 1.0));
    vec3 n = normalize(jai_var_input.normal);
    if (((normal_slot.x >= 0.0) && (normal_slot.y >= 0.0))) {
        vec4 sample = jai_packed_material_sample(resources, jai_var_input.uv, normal_slot.x, normal_slot.y, vec4(0.5, 0.5, 1.0, 1.0));
        n = jai_lit_material_normal_map(n, jai_var_input.tangent, sample, 1.0);
    }
    return PBR_Surface(vec3((base.x * factor.x), (base.y * factor.y), (base.z * factor.z)), (base.w * factor.w), clamp((mr.z * mr_slot.z), 0.0, 1.0), clamp((mr.y * mr_slot.w), 0.04, 1.0), n);
}

float jai_pbr_shadow_visibility(PBR_Shadow_Fragment_Uniforms uniforms, Lit_Material_Fragment_Input jai_var_input, vec3 normal) {
    if (!(uniforms.shadow_enabled)) {
        return 1.0;
    }
    vec4 clip = (uniforms.world_to_light_clip * vec4(jai_var_input.world_position.x, jai_var_input.world_position.y, jai_var_input.world_position.z, 1.0));
    if ((clip.w <= 0.0)) {
        return 1.0;
    }
    vec3 p = vec3((((clip.x / clip.w) * 0.5) + 0.5), (((clip.y / clip.w) * 0.5) + 0.5), (((clip.z / clip.w) * 0.5) + 0.5));
    if (((((((p.x < 0.0) || (p.x > 1.0)) || (p.y < 0.0)) || (p.y > 1.0)) || (p.z < 0.0)) || (p.z > 1.0))) {
        return 1.0;
    }
    vec3 direction = normalize(vec3(0.35, 0.8, 0.45));
    if ((uniforms.pbr.lights.directional_count > 0)) {
        direction = normalize(-(uniforms.pbr.lights.directional[0].direction));
    }
    float bias = max((0.003 * (1.0 - dot(normal, direction))), 0.001);
    ivec2 size = textureSize(uniforms.shadow_map, 0);
    float visible = 0.0;
    for (int y = -(1), jai_glsl_range_end_0 = 1; y <= jai_glsl_range_end_0; ++y) {
        for (int x = -(1), jai_glsl_range_end_1 = 1; x <= jai_glsl_range_end_1; ++x) {
            vec4 sampled_depth = texture(uniforms.shadow_map, vec2((p.x + (float(x) / float(size.x))), (p.y + (float(y) / float(size.y)))));
            if (((p.z - bias) <= sampled_depth.x)) {
                visible += 1.0;
            }
        }
    }
    return (visible / 9.0);
}

vec3 jai_pbr_fresnel(float cosine, vec3 f0) {
    return (f0 + ((vec3(1.0, 1.0, 1.0) - f0) * pow(clamp((1.0 - cosine), 0.0, 1.0), 5.0)));
}

vec3 jai_lit_material_multiply(vec3 a, vec3 b) {
    return vec3((a.x * b.x), (a.y * b.y), (a.z * b.z));
}

vec3 jai_pbr_light(PBR_Surface surface, vec3 view, vec3 light, vec3 radiance, bool specular_only) {
    vec3 n = surface.normal;
    float nl = max(dot(n, light), 0.0);
    float nv = max(dot(n, view), 0.0);
    if (((nl <= 0.0) || (nv <= 0.0))) {
        return vec3(0.0);
    }
    vec3 h = normalize((view + light));
    float a = (surface.roughness * surface.roughness);
    float a2 = (a * a);
    float nh = max(dot(n, h), 0.0);
    float denominator = (((nh * nh) * (a2 - 1.0)) + 1.0);
    float distribution = (a2 / max(((float(3.14159265359) * denominator) * denominator), 0.0000001));
    float k = (((surface.roughness + 1.0) * (surface.roughness + 1.0)) / 8.0);
    float geometry = ((nl / ((nl * (1.0 - k)) + k)) * (nv / ((nv * (1.0 - k)) + k)));
    vec3 f0 = ((vec3(0.04, 0.04, 0.04) * (1.0 - surface.metallic)) + (surface.base_color * surface.metallic));
    vec3 fresnel = jai_pbr_fresnel(max(dot(h, view), 0.0), f0);
    vec3 specular = (fresnel * ((distribution * geometry) / (((4.0 * nv) * nl) + 0.0001)));
    vec3 diffuse = (jai_lit_material_multiply((vec3(1.0, 1.0, 1.0) - fresnel), surface.base_color) * ((1.0 - surface.metallic) / float(3.14159265359)));
    if (specular_only) {
        diffuse = vec3(0.0);
    }
    return (jai_lit_material_multiply((diffuse + specular), radiance) * nl);
}

float jai_lit_material_range_fade(float distance, float range) {
    if ((range <= 0.0)) {
        return 1.0;
    }
    return clamp((1.0 - pow((distance / range), 4.0)), 0.0, 1.0);
}

vec3 jai_pbr_lighting(PBR_Fragment_Uniforms uniforms, Lit_Material_Fragment_Input jai_var_input, PBR_Surface surface, float visibility, bool specular_only) {
    vec3 view = normalize((uniforms.camera_position - jai_var_input.world_position));
    vec3 color = vec3(0.0);
    for (int i = 0, jai_glsl_range_end_2 = (clamp(uniforms.lights.directional_count, 0, 4) - 1); i <= jai_glsl_range_end_2; ++i) {
        Lit_Material_Directional_Light light = uniforms.lights.directional[i];
        if (!(light.enabled)) {
            continue;
        }
        float shadow = 1.0;
        if ((i == 0)) {
            shadow = visibility;
        }
        color += jai_pbr_light(surface, view, normalize(-(light.direction)), (light.color * (light.intensity * shadow)), specular_only);
    }
    for (int i = 0, jai_glsl_range_end_3 = (clamp(uniforms.lights.point_count, 0, 16) - 1); i <= jai_glsl_range_end_3; ++i) {
        Lit_Material_Point_Light light = uniforms.lights.point[i];
        if (!(light.enabled)) {
            continue;
        }
        vec3 delta = (light.position - jai_var_input.world_position);
        float distance = sqrt(max(dot(delta, delta), 0.0001));
        vec3 radiance = (light.color * ((light.intensity * jai_lit_material_range_fade(distance, light.range)) / max((distance * distance), 0.01)));
        color += jai_pbr_light(surface, view, (delta / distance), radiance, specular_only);
    }
    for (int i = 0, jai_glsl_range_end_4 = (clamp(uniforms.lights.spot_count, 0, 16) - 1); i <= jai_glsl_range_end_4; ++i) {
        Lit_Material_Spot_Light light = uniforms.lights.spot[i];
        if (!(light.enabled)) {
            continue;
        }
        vec3 delta = (light.position - jai_var_input.world_position);
        float distance = sqrt(max(dot(delta, delta), 0.0001));
        vec3 direction = (delta / distance);
        float cone = clamp(((dot(normalize(light.direction), -(direction)) - light.outer_cos) / max((light.inner_cos - light.outer_cos), 0.0001)), 0.0, 1.0);
        vec3 radiance = (light.color * (((light.intensity * cone) * jai_lit_material_range_fade(distance, light.range)) / max((distance * distance), 0.01)));
        color += jai_pbr_light(surface, view, direction, radiance, specular_only);
    }
    if (((uniforms.lights.directional_count == 0) && !(specular_only))) {
        color += (surface.base_color * (max(dot(surface.normal, normalize(vec3(0.35, 0.8, 0.45))), 0.0) * visibility));
    }
    return color;
}

vec4 jai_pbr_display_color(vec3 color, float alpha) {
    vec3 mapped = vec3((color.x / (color.x + 1.0)), (color.y / (color.y + 1.0)), (color.z / (color.z + 1.0)));
    return vec4(pow(max(mapped.x, 0.0), (1.0 / 2.2)), pow(max(mapped.y, 0.0), (1.0 / 2.2)), pow(max(mapped.z, 0.0), (1.0 / 2.2)), alpha);
}

void main() {
    Lit_Material_Fragment_Input jai_var_input;
    jai_var_input.gpu.fragment_coord = gl_FragCoord;
    jai_var_input.gpu.front_facing = gl_FrontFacing;
    jai_var_input.gpu.point_coord = gl_PointCoord;
    jai_var_input.world_position = passthrough_world_position;
    jai_var_input.normal = passthrough_normal;
    jai_var_input.tangent = passthrough_tangent;
    jai_var_input.uv = passthrough_uv;
    jai_var_input.material_index = passthrough_material_index;
    PBR_Surface surface = jai_pbr_surface(fragment_uniforms.pbr.resources, jai_var_input);
    float visibility = jai_pbr_shadow_visibility(fragment_uniforms, jai_var_input, surface.normal);
    vec3 color = ((surface.base_color * fragment_uniforms.pbr.ambient_strength) + jai_pbr_lighting(fragment_uniforms.pbr, jai_var_input, surface, visibility, false));
    gpu_rendering_pipeline_stage_attachment_color = jai_pbr_display_color(color, surface.alpha);
}

END_Pbr_Directional_Shadows_Skeletal_Animation_Fragment_Source
