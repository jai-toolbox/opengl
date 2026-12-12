// auto-generated renderer for shader: Camera_Per_Object_Transform_Pbr_Packed_Texture_Skeletal_Animation
// do not edit manually.

#scope_file
vertex_source :: #import "tbx/virtual_gpu_rendering/shaders/pbr_packed_vertex";
fragment_source :: #import "tbx/virtual_gpu_rendering/shaders/pbr_packed";
#scope_export
Camera_Per_Object_Transform_Pbr_Packed_Texture_Skeletal_Animation_original_vertex_shader :: vertex_source.skeletal_pbr_packed_vertex_shader;
Camera_Per_Object_Transform_Pbr_Packed_Texture_Skeletal_Animation_original_fragment_shader :: fragment_source.packed_pbr_fragment_shader;

#scope_file
Uniform_Bindings :: struct {
    camera_to_clip: Cached_Uniform(Matrix4);
    world_to_camera: Cached_Uniform(Matrix4);
    camera_position: Cached_Uniform(Vector3);
    packed_textures: Cached_Uniform(GL_Texture_Unit);
    packed_texture_bounding_boxes: Cached_Uniform(GL_Texture_Unit);
    num_active_lights: Cached_Uniform(s32);
    default_ambient_occlusion: Cached_Uniform(float32);
    reflection_cubemap: Cached_Uniform(GL_Texture_Unit);
    use_reflection_cubemap: Cached_Uniform(bool);
    reflection_strength: Cached_Uniform(float32);
    world_to_light_clip: Cached_Uniform(Matrix4);
    local_to_world_matrices: [1024] Cached_Uniform(Matrix4);
    bone_animation_transforms: [100] Cached_Uniform(Matrix4);
    packed_texture_max_mip_level: Cached_Uniform(float32);
    surface_materials: Cached_Uniform(GL_Texture_Unit);
    lights: [16] struct {
        position: Cached_Uniform(Vector3);
        color: Cached_Uniform(Vector3);
        intensity: Cached_Uniform(float32);
        range: Cached_Uniform(float32);
        enabled: Cached_Uniform(bool);
    };
    spot_lights: [16] struct {
        position: Cached_Uniform(Vector3);
        direction: Cached_Uniform(Vector3);
        color: Cached_Uniform(Vector3);
        intensity: Cached_Uniform(float32);
        inner_cos: Cached_Uniform(float32);
        outer_cos: Cached_Uniform(float32);
        range: Cached_Uniform(float32);
        enabled: Cached_Uniform(bool);
    };
    num_active_spot_lights: Cached_Uniform(s32);
    reflection_max_mip_level: Cached_Uniform(float32);
    environment_brdf: Cached_Uniform(GL_Texture_Unit);
    use_environment_brdf: Cached_Uniform(bool);
    diffuse_irradiance_cubemap: Cached_Uniform(GL_Texture_Unit);
    use_diffuse_irradiance_cubemap: Cached_Uniform(bool);
    skylight_enabled: Cached_Uniform(bool);
    skylight_color: Cached_Uniform(Vector3);
    skylight_intensity: Cached_Uniform(float32);
    skylight_fallback_radiance: Cached_Uniform(Vector3);
    ambient_strength: Cached_Uniform(float32);
    directional_shadow_map: Cached_Uniform(GL_Texture_Unit);
    use_directional_shadow_map: Cached_Uniform(bool);
    debug_render_normals: Cached_Uniform(bool);
    pbr_transparency_pass: Cached_Uniform(s32);
    directional_light: struct {
        direction: Cached_Uniform(Vector3);
        color: Cached_Uniform(Vector3);
        intensity: Cached_Uniform(float32);
        enabled: Cached_Uniform(bool);
    };
}
#scope_export


Camera_Per_Object_Transform_Pbr_Packed_Texture_Skeletal_Animation_Renderer :: struct {
    using #as psr : Per_Shader_Renderer = .{max_num_elements_in_each_buffer = 100000};


    local_to_world_matrix_indices: Index_Pool(1024);

    local_to_world_index_buffer_gl_handle : GL_Buffer_Handle;


    uniform_bindings: Uniform_Bindings;

    positions_buffer_gl_handle: GL_Buffer_Handle;
    bone_transform_indices_buffer_gl_handle: GL_Buffer_Handle;
    bone_weights_buffer_gl_handle: GL_Buffer_Handle;
    passthrough_normals_buffer_gl_handle: GL_Buffer_Handle;
    passthrough_tangents_buffer_gl_handle: GL_Buffer_Handle;
    passthrough_texture_coordinates_0_buffer_gl_handle: GL_Buffer_Handle;
    passthrough_texture_coordinates_1_buffer_gl_handle: GL_Buffer_Handle;
    passthrough_base_color_factors_buffer_gl_handle: GL_Buffer_Handle;
    passthrough_material_parameters_buffer_gl_handle: GL_Buffer_Handle;
    passthrough_glass_parameters_buffer_gl_handle: GL_Buffer_Handle;
    passthrough_volume_parameters_buffer_gl_handle: GL_Buffer_Handle;
    passthrough_alpha_parameters_buffer_gl_handle: GL_Buffer_Handle;
    passthrough_specular_parameters_buffer_gl_handle: GL_Buffer_Handle;
    passthrough_base_color_texture_bindings_buffer_gl_handle: GL_Buffer_Handle;
    passthrough_normal_texture_bindings_buffer_gl_handle: GL_Buffer_Handle;
    passthrough_metallic_roughness_texture_bindings_buffer_gl_handle: GL_Buffer_Handle;
    passthrough_ambient_occlusion_texture_bindings_buffer_gl_handle: GL_Buffer_Handle;


}


init :: (using renderer : *Camera_Per_Object_Transform_Pbr_Packed_Texture_Skeletal_Animation_Renderer) -> bool {
    vertex_shader_source := Camera_Per_Object_Transform_Pbr_Packed_Texture_Skeletal_Animation_Vertex_Source;
    fragment_shader_source := Camera_Per_Object_Transform_Pbr_Packed_Texture_Skeletal_Animation_Fragment_Source;

    if !init(*renderer.psr, vertex_shader_source, fragment_shader_source, max_num_elements_in_each_buffer) return false;
    init_buffers_no_data(renderer);

    assert(init(*renderer.local_to_world_matrix_indices, reserved_count = 1));

    cache_uniform_bindings(renderer);
    for *matrix: renderer.uniform_bindings.local_to_world_matrices if !set_cached_uniform(renderer.shader_program_gl_handle, matrix, Matrix4_Identity) return false;

    return true;
}


deinit :: (using renderer : *Camera_Per_Object_Transform_Pbr_Packed_Texture_Skeletal_Animation_Renderer) {
    renderer.uniform_bindings=.{};
    deinit(*local_to_world_matrix_indices);

    deinit(*psr);

    gl_delete_buffer(positions_buffer_gl_handle);
    gl_delete_buffer(bone_transform_indices_buffer_gl_handle);
    gl_delete_buffer(bone_weights_buffer_gl_handle);
    gl_delete_buffer(passthrough_normals_buffer_gl_handle);
    gl_delete_buffer(passthrough_tangents_buffer_gl_handle);
    gl_delete_buffer(passthrough_texture_coordinates_0_buffer_gl_handle);
    gl_delete_buffer(passthrough_texture_coordinates_1_buffer_gl_handle);
    gl_delete_buffer(passthrough_base_color_factors_buffer_gl_handle);
    gl_delete_buffer(passthrough_material_parameters_buffer_gl_handle);
    gl_delete_buffer(passthrough_glass_parameters_buffer_gl_handle);
    gl_delete_buffer(passthrough_volume_parameters_buffer_gl_handle);
    gl_delete_buffer(passthrough_alpha_parameters_buffer_gl_handle);
    gl_delete_buffer(passthrough_specular_parameters_buffer_gl_handle);
    gl_delete_buffer(passthrough_base_color_texture_bindings_buffer_gl_handle);
    gl_delete_buffer(passthrough_normal_texture_bindings_buffer_gl_handle);
    gl_delete_buffer(passthrough_metallic_roughness_texture_bindings_buffer_gl_handle);
    gl_delete_buffer(passthrough_ambient_occlusion_texture_bindings_buffer_gl_handle);
    gl_delete_buffer(local_to_world_index_buffer_gl_handle);
}

// Refresh destinations after linking; existing owned CPU values survive a rebind.
cache_uniform_bindings :: (using renderer:*Camera_Per_Object_Transform_Pbr_Packed_Texture_Skeletal_Animation_Renderer) {
    initialize_sampler_units:=uniform_bindings.packed_textures.binding.reference.program==0;
    rebind_cached_uniform(*uniform_bindings.camera_to_clip,shader_program_gl_handle,"camera_to_clip");
    rebind_cached_uniform(*uniform_bindings.world_to_camera,shader_program_gl_handle,"world_to_camera");
    rebind_cached_uniform(*uniform_bindings.camera_position,shader_program_gl_handle,"camera_position");
    rebind_cached_uniform(*uniform_bindings.packed_textures,shader_program_gl_handle,"packed_textures");
    rebind_cached_uniform(*uniform_bindings.packed_texture_bounding_boxes,shader_program_gl_handle,"packed_texture_bounding_boxes");
    rebind_cached_uniform(*uniform_bindings.num_active_lights,shader_program_gl_handle,"num_active_lights");
    rebind_cached_uniform(*uniform_bindings.default_ambient_occlusion,shader_program_gl_handle,"default_ambient_occlusion");
    rebind_cached_uniform(*uniform_bindings.reflection_cubemap,shader_program_gl_handle,"reflection_cubemap");
    rebind_cached_uniform(*uniform_bindings.use_reflection_cubemap,shader_program_gl_handle,"use_reflection_cubemap");
    rebind_cached_uniform(*uniform_bindings.reflection_strength,shader_program_gl_handle,"reflection_strength");
    rebind_cached_uniform(*uniform_bindings.world_to_light_clip,shader_program_gl_handle,"world_to_light_clip");
    for i:0..1024-1 {
        rebind_cached_uniform_array_element(*uniform_bindings.local_to_world_matrices[i],shader_program_gl_handle,"local_to_world_matrices",cast(s32)i);
    }
    for i:0..100-1 {
        rebind_cached_uniform_array_element(*uniform_bindings.bone_animation_transforms[i],shader_program_gl_handle,"bone_animation_transforms",cast(s32)i);
    }
    rebind_cached_uniform(*uniform_bindings.packed_texture_max_mip_level,shader_program_gl_handle,"packed_texture_max_mip_level");
    rebind_cached_uniform(*uniform_bindings.surface_materials,shader_program_gl_handle,"surface_materials");
    for i:0..16-1 {
        rebind_cached_uniform(*uniform_bindings.lights[i].position,shader_program_gl_handle,tprint("lights[%].position", i));
        rebind_cached_uniform(*uniform_bindings.lights[i].color,shader_program_gl_handle,tprint("lights[%].color", i));
        rebind_cached_uniform(*uniform_bindings.lights[i].intensity,shader_program_gl_handle,tprint("lights[%].intensity", i));
        rebind_cached_uniform(*uniform_bindings.lights[i].range,shader_program_gl_handle,tprint("lights[%].range", i));
        rebind_cached_uniform(*uniform_bindings.lights[i].enabled,shader_program_gl_handle,tprint("lights[%].enabled", i));
    }
    for i:0..16-1 {
        rebind_cached_uniform(*uniform_bindings.spot_lights[i].position,shader_program_gl_handle,tprint("spot_lights[%].position", i));
        rebind_cached_uniform(*uniform_bindings.spot_lights[i].direction,shader_program_gl_handle,tprint("spot_lights[%].direction", i));
        rebind_cached_uniform(*uniform_bindings.spot_lights[i].color,shader_program_gl_handle,tprint("spot_lights[%].color", i));
        rebind_cached_uniform(*uniform_bindings.spot_lights[i].intensity,shader_program_gl_handle,tprint("spot_lights[%].intensity", i));
        rebind_cached_uniform(*uniform_bindings.spot_lights[i].inner_cos,shader_program_gl_handle,tprint("spot_lights[%].inner_cos", i));
        rebind_cached_uniform(*uniform_bindings.spot_lights[i].outer_cos,shader_program_gl_handle,tprint("spot_lights[%].outer_cos", i));
        rebind_cached_uniform(*uniform_bindings.spot_lights[i].range,shader_program_gl_handle,tprint("spot_lights[%].range", i));
        rebind_cached_uniform(*uniform_bindings.spot_lights[i].enabled,shader_program_gl_handle,tprint("spot_lights[%].enabled", i));
    }
    rebind_cached_uniform(*uniform_bindings.num_active_spot_lights,shader_program_gl_handle,"num_active_spot_lights");
    rebind_cached_uniform(*uniform_bindings.reflection_max_mip_level,shader_program_gl_handle,"reflection_max_mip_level");
    rebind_cached_uniform(*uniform_bindings.environment_brdf,shader_program_gl_handle,"environment_brdf");
    rebind_cached_uniform(*uniform_bindings.use_environment_brdf,shader_program_gl_handle,"use_environment_brdf");
    rebind_cached_uniform(*uniform_bindings.diffuse_irradiance_cubemap,shader_program_gl_handle,"diffuse_irradiance_cubemap");
    rebind_cached_uniform(*uniform_bindings.use_diffuse_irradiance_cubemap,shader_program_gl_handle,"use_diffuse_irradiance_cubemap");
    rebind_cached_uniform(*uniform_bindings.skylight_enabled,shader_program_gl_handle,"skylight_enabled");
    rebind_cached_uniform(*uniform_bindings.skylight_color,shader_program_gl_handle,"skylight_color");
    rebind_cached_uniform(*uniform_bindings.skylight_intensity,shader_program_gl_handle,"skylight_intensity");
    rebind_cached_uniform(*uniform_bindings.skylight_fallback_radiance,shader_program_gl_handle,"skylight_fallback_radiance");
    rebind_cached_uniform(*uniform_bindings.ambient_strength,shader_program_gl_handle,"ambient_strength");
    rebind_cached_uniform(*uniform_bindings.directional_shadow_map,shader_program_gl_handle,"directional_shadow_map");
    rebind_cached_uniform(*uniform_bindings.use_directional_shadow_map,shader_program_gl_handle,"use_directional_shadow_map");
    rebind_cached_uniform(*uniform_bindings.debug_render_normals,shader_program_gl_handle,"debug_render_normals");
    rebind_cached_uniform(*uniform_bindings.pbr_transparency_pass,shader_program_gl_handle,"pbr_transparency_pass");
    rebind_cached_uniform(*uniform_bindings.directional_light.direction,shader_program_gl_handle,"directional_light.direction");
    rebind_cached_uniform(*uniform_bindings.directional_light.color,shader_program_gl_handle,"directional_light.color");
    rebind_cached_uniform(*uniform_bindings.directional_light.intensity,shader_program_gl_handle,"directional_light.intensity");
    rebind_cached_uniform(*uniform_bindings.directional_light.enabled,shader_program_gl_handle,"directional_light.enabled");
    if initialize_sampler_units {
    next_unit:GL_Texture_Unit;
    if gl_uniform_binding_is_valid(renderer.uniform_bindings.packed_textures.binding) { set_cached_uniform(shader_program_gl_handle,*renderer.uniform_bindings.packed_textures,next_unit); next_unit += 1; }
    if gl_uniform_binding_is_valid(renderer.uniform_bindings.packed_texture_bounding_boxes.binding) { set_cached_uniform(shader_program_gl_handle,*renderer.uniform_bindings.packed_texture_bounding_boxes,next_unit); next_unit += 1; }
    if gl_uniform_binding_is_valid(renderer.uniform_bindings.reflection_cubemap.binding) { set_cached_uniform(shader_program_gl_handle,*renderer.uniform_bindings.reflection_cubemap,next_unit); next_unit += 1; }
    if gl_uniform_binding_is_valid(renderer.uniform_bindings.surface_materials.binding) { set_cached_uniform(shader_program_gl_handle,*renderer.uniform_bindings.surface_materials,next_unit); next_unit += 1; }
    if gl_uniform_binding_is_valid(renderer.uniform_bindings.environment_brdf.binding) { set_cached_uniform(shader_program_gl_handle,*renderer.uniform_bindings.environment_brdf,next_unit); next_unit += 1; }
    if gl_uniform_binding_is_valid(renderer.uniform_bindings.diffuse_irradiance_cubemap.binding) { set_cached_uniform(shader_program_gl_handle,*renderer.uniform_bindings.diffuse_irradiance_cubemap,next_unit); next_unit += 1; }
    if gl_uniform_binding_is_valid(renderer.uniform_bindings.directional_shadow_map.binding) { set_cached_uniform(shader_program_gl_handle,*renderer.uniform_bindings.directional_shadow_map,next_unit); next_unit += 1; }
    }
}

// Draws flush automatically. Call explicitly before a manual draw or native readback.
// A borrowed matrix view uploads values without copying ownership.
flush_uniforms :: (renderer:*Camera_Per_Object_Transform_Pbr_Packed_Texture_Skeletal_Animation_Renderer, borrowed_local_to_world_matrices: []Cached_Uniform(Matrix4) = .[])->bool {
    if !set_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.local_to_world_matrices[0],Matrix4_Identity) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.camera_to_clip) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.world_to_camera) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.camera_position) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.packed_textures) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.packed_texture_bounding_boxes) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.num_active_lights) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.default_ambient_occlusion) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.reflection_cubemap) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.use_reflection_cubemap) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.reflection_strength) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.world_to_light_clip) return false;
    if borrowed_local_to_world_matrices.count {
        if !flush_borrowed_local_to_world_matrices(renderer.shader_program_gl_handle,*renderer.uniform_bindings.local_to_world_matrices,borrowed_local_to_world_matrices) return false;
    } else {
        for *cached_element_1: renderer.uniform_bindings.local_to_world_matrices {
            if !flush_cached_uniform(renderer.shader_program_gl_handle,cached_element_1) return false;
        }
    }
    for *cached_element_0: renderer.uniform_bindings.bone_animation_transforms {
        if !flush_cached_uniform(renderer.shader_program_gl_handle,cached_element_0) return false;
    }
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.packed_texture_max_mip_level) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.surface_materials) return false;
    for *cached_element_0: renderer.uniform_bindings.lights {
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.position) return false;
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.color) return false;
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.intensity) return false;
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.range) return false;
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.enabled) return false;
    }
    for *cached_element_0: renderer.uniform_bindings.spot_lights {
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.position) return false;
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.direction) return false;
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.color) return false;
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.intensity) return false;
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.inner_cos) return false;
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.outer_cos) return false;
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.range) return false;
        if !flush_cached_uniform(renderer.shader_program_gl_handle,*cached_element_0.enabled) return false;
    }
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.num_active_spot_lights) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.reflection_max_mip_level) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.environment_brdf) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.use_environment_brdf) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.diffuse_irradiance_cubemap) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.use_diffuse_irradiance_cubemap) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.skylight_enabled) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.skylight_color) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.skylight_intensity) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.skylight_fallback_radiance) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.ambient_strength) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.directional_shadow_map) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.use_directional_shadow_map) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.debug_render_normals) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.pbr_transparency_pass) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.directional_light.direction) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.directional_light.color) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.directional_light.intensity) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.directional_light.enabled) return false;
    return true;
}

// Stage one owned value. Draws or flush_uniforms upload pending values.
set_uniform :: (renderer:*Camera_Per_Object_Transform_Pbr_Packed_Texture_Skeletal_Animation_Renderer, uniform:*Cached_Uniform($T), value:T)->bool {
    return set_cached_uniform(renderer.shader_program_gl_handle,uniform,value);
}

bind_texture_to_unit_selected_by_sampler_uniform :: (renderer:*Camera_Per_Object_Transform_Pbr_Packed_Texture_Skeletal_Animation_Renderer, sampler_uniform:*Cached_Uniform(GL_Texture_Unit), texture_handle:GL_Texture_Handle($Kind)) {
    // Binding a texture needs the current sampler unit before the draw flush.
    if !flush_cached_uniform(renderer.shader_program_gl_handle,sampler_uniform) return;
    if !gl_uniform_binding_is_valid(sampler_uniform.binding) return;
    gl_bind_texture_to_unit_selected_by_sampler_uniform(renderer.shader_program_gl_handle,gl_native_uniform_location(sampler_uniform.binding),texture_handle);
}



init_buffers_no_data :: (using apcr : *Camera_Per_Object_Transform_Pbr_Packed_Texture_Skeletal_Animation_Renderer) { // todo change renderer name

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

    generate_buffer_for_vertex_attribute(*bone_transform_indices_buffer_gl_handle, [4] u32, max_num_elements_in_each_buffer);
    init_vertex_attribute(shader_program_gl_handle, vertex_attribute_array_gl_handle, bone_transform_indices_buffer_gl_handle, "bone_transform_indices", 4, GL_INT, GL_FALSE, 0, null);

    generate_buffer_for_vertex_attribute(*bone_weights_buffer_gl_handle, [4] float32, max_num_elements_in_each_buffer);
    init_vertex_attribute(shader_program_gl_handle, vertex_attribute_array_gl_handle, bone_weights_buffer_gl_handle, "bone_weights", 4, GL_FLOAT, GL_FALSE, 0, null);

    generate_buffer_for_vertex_attribute(*passthrough_normals_buffer_gl_handle, Vector3, max_num_elements_in_each_buffer);
    init_vertex_attribute(shader_program_gl_handle, vertex_attribute_array_gl_handle, passthrough_normals_buffer_gl_handle, "passthrough_normal", 3, GL_FLOAT, GL_FALSE, 0, null);

    generate_buffer_for_vertex_attribute(*passthrough_tangents_buffer_gl_handle, Vector4, max_num_elements_in_each_buffer);
    init_vertex_attribute(shader_program_gl_handle, vertex_attribute_array_gl_handle, passthrough_tangents_buffer_gl_handle, "passthrough_tangent", 4, GL_FLOAT, GL_FALSE, 0, null);

    generate_buffer_for_vertex_attribute(*passthrough_texture_coordinates_0_buffer_gl_handle, Vector4, max_num_elements_in_each_buffer);
    init_vertex_attribute(shader_program_gl_handle, vertex_attribute_array_gl_handle, passthrough_texture_coordinates_0_buffer_gl_handle, "passthrough_texture_coordinate_0", 4, GL_FLOAT, GL_FALSE, 0, null);

    generate_buffer_for_vertex_attribute(*passthrough_texture_coordinates_1_buffer_gl_handle, Vector4, max_num_elements_in_each_buffer);
    init_vertex_attribute(shader_program_gl_handle, vertex_attribute_array_gl_handle, passthrough_texture_coordinates_1_buffer_gl_handle, "passthrough_texture_coordinate_1", 4, GL_FLOAT, GL_FALSE, 0, null);

    generate_buffer_for_vertex_attribute(*passthrough_base_color_factors_buffer_gl_handle, Vector4, max_num_elements_in_each_buffer);
    init_vertex_attribute(shader_program_gl_handle, vertex_attribute_array_gl_handle, passthrough_base_color_factors_buffer_gl_handle, "passthrough_base_color_factor", 4, GL_FLOAT, GL_FALSE, 0, null);

    generate_buffer_for_vertex_attribute(*passthrough_material_parameters_buffer_gl_handle, Vector4, max_num_elements_in_each_buffer);
    init_vertex_attribute(shader_program_gl_handle, vertex_attribute_array_gl_handle, passthrough_material_parameters_buffer_gl_handle, "passthrough_material_parameters", 4, GL_FLOAT, GL_FALSE, 0, null);

    generate_buffer_for_vertex_attribute(*passthrough_glass_parameters_buffer_gl_handle, Vector4, max_num_elements_in_each_buffer);
    init_vertex_attribute(shader_program_gl_handle, vertex_attribute_array_gl_handle, passthrough_glass_parameters_buffer_gl_handle, "passthrough_glass_parameters", 4, GL_FLOAT, GL_FALSE, 0, null);

    generate_buffer_for_vertex_attribute(*passthrough_volume_parameters_buffer_gl_handle, Vector4, max_num_elements_in_each_buffer);
    init_vertex_attribute(shader_program_gl_handle, vertex_attribute_array_gl_handle, passthrough_volume_parameters_buffer_gl_handle, "passthrough_volume_parameters", 4, GL_FLOAT, GL_FALSE, 0, null);

    generate_buffer_for_vertex_attribute(*passthrough_alpha_parameters_buffer_gl_handle, Vector4, max_num_elements_in_each_buffer);
    init_vertex_attribute(shader_program_gl_handle, vertex_attribute_array_gl_handle, passthrough_alpha_parameters_buffer_gl_handle, "passthrough_alpha_parameters", 4, GL_FLOAT, GL_FALSE, 0, null);

    generate_buffer_for_vertex_attribute(*passthrough_specular_parameters_buffer_gl_handle, Vector4, max_num_elements_in_each_buffer);
    init_vertex_attribute(shader_program_gl_handle, vertex_attribute_array_gl_handle, passthrough_specular_parameters_buffer_gl_handle, "passthrough_specular_parameters", 4, GL_FLOAT, GL_FALSE, 0, null);

    generate_buffer_for_vertex_attribute(*passthrough_base_color_texture_bindings_buffer_gl_handle, [2] s32, max_num_elements_in_each_buffer);
    init_vertex_attribute(shader_program_gl_handle, vertex_attribute_array_gl_handle, passthrough_base_color_texture_bindings_buffer_gl_handle, "passthrough_base_color_texture_binding", 2, GL_INT, GL_FALSE, 0, null);

    generate_buffer_for_vertex_attribute(*passthrough_normal_texture_bindings_buffer_gl_handle, [2] s32, max_num_elements_in_each_buffer);
    init_vertex_attribute(shader_program_gl_handle, vertex_attribute_array_gl_handle, passthrough_normal_texture_bindings_buffer_gl_handle, "passthrough_normal_texture_binding", 2, GL_INT, GL_FALSE, 0, null);

    generate_buffer_for_vertex_attribute(*passthrough_metallic_roughness_texture_bindings_buffer_gl_handle, [2] s32, max_num_elements_in_each_buffer);
    init_vertex_attribute(shader_program_gl_handle, vertex_attribute_array_gl_handle, passthrough_metallic_roughness_texture_bindings_buffer_gl_handle, "passthrough_metallic_roughness_texture_binding", 2, GL_INT, GL_FALSE, 0, null);

    generate_buffer_for_vertex_attribute(*passthrough_ambient_occlusion_texture_bindings_buffer_gl_handle, [2] s32, max_num_elements_in_each_buffer);
    init_vertex_attribute(shader_program_gl_handle, vertex_attribute_array_gl_handle, passthrough_ambient_occlusion_texture_bindings_buffer_gl_handle, "passthrough_ambient_occlusion_texture_binding", 2, GL_INT, GL_FALSE, 0, null);



	gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, 0);
}

// todo ability to specify the transform matrix upon buffering?
buffer_object :: (
        using renderer: *Camera_Per_Object_Transform_Pbr_Packed_Texture_Skeletal_Animation_Renderer,
        indices : [] u32,
        positions : [] Vector3,
        bone_transform_indices : [] [4] u32,
        bone_weights : [] [4] float32,
        normals : [] Vector3,
        tangents : [] Vector4,
        texture_coordinates_0 : [] Vector4,
        texture_coordinates_1 : [] Vector4,
        base_color_factors : [] Vector4,
        material_parameters : [] Vector4,
        glass_parameters : [] Vector4,
        volume_parameters : [] Vector4,
        alpha_parameters : [] Vector4,
        specular_parameters : [] Vector4,
        base_color_texture_bindings : [] [2] s32,
        normal_texture_bindings : [] [2] s32,
        metallic_roughness_texture_bindings : [] [2] s32,
        ambient_occlusion_texture_bindings : [] [2] s32,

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



    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, bone_transform_indices_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(budgeter, GL_ARRAY_BUFFER, index * size_of([4] u32), bone_transform_indices.count * size_of([4] u32), bone_transform_indices.data);



    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, bone_weights_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(budgeter, GL_ARRAY_BUFFER, index * size_of([4] float32), bone_weights.count * size_of([4] float32), bone_weights.data);



    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_normals_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(budgeter, GL_ARRAY_BUFFER, index * size_of(Vector3), normals.count * size_of(Vector3), normals.data);



    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_tangents_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(budgeter, GL_ARRAY_BUFFER, index * size_of(Vector4), tangents.count * size_of(Vector4), tangents.data);



    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_texture_coordinates_0_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(budgeter, GL_ARRAY_BUFFER, index * size_of(Vector4), texture_coordinates_0.count * size_of(Vector4), texture_coordinates_0.data);



    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_texture_coordinates_1_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(budgeter, GL_ARRAY_BUFFER, index * size_of(Vector4), texture_coordinates_1.count * size_of(Vector4), texture_coordinates_1.data);



    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_base_color_factors_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(budgeter, GL_ARRAY_BUFFER, index * size_of(Vector4), base_color_factors.count * size_of(Vector4), base_color_factors.data);



    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_material_parameters_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(budgeter, GL_ARRAY_BUFFER, index * size_of(Vector4), material_parameters.count * size_of(Vector4), material_parameters.data);



    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_glass_parameters_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(budgeter, GL_ARRAY_BUFFER, index * size_of(Vector4), glass_parameters.count * size_of(Vector4), glass_parameters.data);



    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_volume_parameters_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(budgeter, GL_ARRAY_BUFFER, index * size_of(Vector4), volume_parameters.count * size_of(Vector4), volume_parameters.data);



    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_alpha_parameters_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(budgeter, GL_ARRAY_BUFFER, index * size_of(Vector4), alpha_parameters.count * size_of(Vector4), alpha_parameters.data);



    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_specular_parameters_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(budgeter, GL_ARRAY_BUFFER, index * size_of(Vector4), specular_parameters.count * size_of(Vector4), specular_parameters.data);



    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_base_color_texture_bindings_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(budgeter, GL_ARRAY_BUFFER, index * size_of([2] s32), base_color_texture_bindings.count * size_of([2] s32), base_color_texture_bindings.data);



    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_normal_texture_bindings_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(budgeter, GL_ARRAY_BUFFER, index * size_of([2] s32), normal_texture_bindings.count * size_of([2] s32), normal_texture_bindings.data);



    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_metallic_roughness_texture_bindings_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(budgeter, GL_ARRAY_BUFFER, index * size_of([2] s32), metallic_roughness_texture_bindings.count * size_of([2] s32), metallic_roughness_texture_bindings.data);



    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_ambient_occlusion_texture_bindings_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(budgeter, GL_ARRAY_BUFFER, index * size_of([2] s32), ambient_occlusion_texture_bindings.count * size_of([2] s32), ambient_occlusion_texture_bindings.data);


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
rebuffer_object :: (using renderer : *Camera_Per_Object_Transform_Pbr_Packed_Texture_Skeletal_Animation_Renderer, renderable : $T/interface Camera_Per_Object_Transform_Pbr_Packed_Texture_Skeletal_Animation_Renderable) {

    gl_bind_vertex_array(vertex_attribute_array_gl_handle);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, positions_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, renderable.object_index * size_of(Vector3), renderable.positions.count * size_of(Vector3), renderable.positions.data);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, bone_transform_indices_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, renderable.object_index * size_of([4] u32), renderable.bone_transform_indices.count * size_of([4] u32), renderable.bone_transform_indices.data);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, bone_weights_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, renderable.object_index * size_of([4] float32), renderable.bone_weights.count * size_of([4] float32), renderable.bone_weights.data);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_normals_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, renderable.object_index * size_of(Vector3), renderable.normals.count * size_of(Vector3), renderable.normals.data);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_tangents_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, renderable.object_index * size_of(Vector4), renderable.tangents.count * size_of(Vector4), renderable.tangents.data);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_texture_coordinates_0_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, renderable.object_index * size_of(Vector4), renderable.texture_coordinates_0.count * size_of(Vector4), renderable.texture_coordinates_0.data);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_texture_coordinates_1_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, renderable.object_index * size_of(Vector4), renderable.texture_coordinates_1.count * size_of(Vector4), renderable.texture_coordinates_1.data);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_base_color_factors_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, renderable.object_index * size_of(Vector4), renderable.base_color_factors.count * size_of(Vector4), renderable.base_color_factors.data);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_material_parameters_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, renderable.object_index * size_of(Vector4), renderable.material_parameters.count * size_of(Vector4), renderable.material_parameters.data);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_glass_parameters_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, renderable.object_index * size_of(Vector4), renderable.glass_parameters.count * size_of(Vector4), renderable.glass_parameters.data);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_volume_parameters_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, renderable.object_index * size_of(Vector4), renderable.volume_parameters.count * size_of(Vector4), renderable.volume_parameters.data);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_alpha_parameters_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, renderable.object_index * size_of(Vector4), renderable.alpha_parameters.count * size_of(Vector4), renderable.alpha_parameters.data);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_specular_parameters_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, renderable.object_index * size_of(Vector4), renderable.specular_parameters.count * size_of(Vector4), renderable.specular_parameters.data);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_base_color_texture_bindings_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, renderable.object_index * size_of([2] s32), renderable.base_color_texture_bindings.count * size_of([2] s32), renderable.base_color_texture_bindings.data);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_normal_texture_bindings_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, renderable.object_index * size_of([2] s32), renderable.normal_texture_bindings.count * size_of([2] s32), renderable.normal_texture_bindings.data);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_metallic_roughness_texture_bindings_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, renderable.object_index * size_of([2] s32), renderable.metallic_roughness_texture_bindings.count * size_of([2] s32), renderable.metallic_roughness_texture_bindings.data);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_ambient_occlusion_texture_bindings_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, renderable.object_index * size_of([2] s32), renderable.ambient_occlusion_texture_bindings.count * size_of([2] s32), renderable.ambient_occlusion_texture_bindings.data);


    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, 0);
    gl_unbind_vertex_array();
}

// Indices are relative to this buffered object's first vertex.
update_object_indices :: (renderer : *Camera_Per_Object_Transform_Pbr_Packed_Texture_Skeletal_Animation_Renderer, object_index : u32, indices : [] u32) -> bool {
    return update_object_indices(*renderer.psr, object_index, indices);
}

update_object_indices :: (renderer : *Camera_Per_Object_Transform_Pbr_Packed_Texture_Skeletal_Animation_Renderer, renderable : $T/interface Camera_Per_Object_Transform_Pbr_Packed_Texture_Skeletal_Animation_Renderable, indices : [] u32) -> bool {
    return update_object_indices(renderer, renderable.object_index, indices);
}

queue_render :: (renderer : *Camera_Per_Object_Transform_Pbr_Packed_Texture_Skeletal_Animation_Renderer, object_index : u32) {
    queue_render(*renderer.psr, object_index);
}


// Custom passes borrow this owner's authoritative cached values. Native upload
// needs contiguous matrices; stage only this temporary upload, never a second store.
upload_local_to_world_matrices_to_bound_shader_program :: (renderer: *Camera_Per_Object_Transform_Pbr_Packed_Texture_Skeletal_Animation_Renderer) -> bool {
    if gl_state.bound_shader_program == renderer.shader_program_gl_handle return flush_uniforms(renderer);
    if !set_cached_uniform(renderer.shader_program_gl_handle, *renderer.uniform_bindings.local_to_world_matrices[0], Matrix4_Identity) return false;
    count := renderer.local_to_world_matrix_indices.current_index;
    matrices := NewArray(count, Matrix4,, allocator = temp);
    for i: 0..count-1 matrices[i] = renderer.uniform_bindings.local_to_world_matrices[i].value;
    return gl_upload_matrix_array_to_bound_shader_program("local_to_world_matrices", matrices);
}

set_local_to_world_matrix :: (renderer: *Camera_Per_Object_Transform_Pbr_Packed_Texture_Skeletal_Animation_Renderer, renderable: Camera_Per_Object_Transform_Pbr_Packed_Texture_Skeletal_Animation_Renderable, matrix: Matrix4) {
    index := renderable.local_to_world_index;
    if index == 0 {
        set_cached_uniform(renderer.shader_program_gl_handle, *renderer.uniform_bindings.local_to_world_matrices[0], Matrix4_Identity);
        return;
    }
    if index_is_allocated(*renderer.local_to_world_matrix_indices, index)
        set_cached_uniform(renderer.shader_program_gl_handle, *renderer.uniform_bindings.local_to_world_matrices[index], matrix);
}

render :: (using renderer : *Camera_Per_Object_Transform_Pbr_Packed_Texture_Skeletal_Animation_Renderer, primitive_mode: GL_Primitive_Topology = .TRIANGLES) {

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


Camera_Per_Object_Transform_Pbr_Packed_Texture_Skeletal_Animation_Renderable :: struct {
    indices : [..] u32;
    object_index : u32;

    local_to_world_index : u32;

    shading: Surface_Shading;
    positions: [..] Vector3;
    bone_transform_indices: [..] [4] u32;
    bone_weights: [..] [4] float32;
    normals: [..] Vector3;
    tangents: [..] Vector4;
    texture_coordinates_0: [..] Vector4;
    texture_coordinates_1: [..] Vector4;
    base_color_factors: [..] Vector4;
    material_parameters: [..] Vector4;
    glass_parameters: [..] Vector4;
    volume_parameters: [..] Vector4;
    alpha_parameters: [..] Vector4;
    specular_parameters: [..] Vector4;
    base_color_texture_bindings: [..] [2] s32;
    normal_texture_bindings: [..] [2] s32;
    metallic_roughness_texture_bindings: [..] [2] s32;
    ambient_occlusion_texture_bindings: [..] [2] s32;

}


Camera_Per_Object_Transform_Pbr_Packed_Texture_Skeletal_Animation_Geometry :: struct {
    indices : [..] u32;
    shading: Surface_Shading;
    positions: [..] Vector3;
    bone_transform_indices: [..] [4] u32;
    bone_weights: [..] [4] float32;
    normals: [..] Vector3;
    tangents: [..] Vector4;
    texture_coordinates_0: [..] Vector4;
    texture_coordinates_1: [..] Vector4;
    base_color_factors: [..] Vector4;
    material_parameters: [..] Vector4;
    glass_parameters: [..] Vector4;
    volume_parameters: [..] Vector4;
    alpha_parameters: [..] Vector4;
    specular_parameters: [..] Vector4;
    base_color_texture_bindings: [..] [2] s32;
    normal_texture_bindings: [..] [2] s32;
    metallic_roughness_texture_bindings: [..] [2] s32;
    ambient_occlusion_texture_bindings: [..] [2] s32;
}

assign_geometry_copy :: (renderable: *Camera_Per_Object_Transform_Pbr_Packed_Texture_Skeletal_Animation_Renderable, geometry: $T/interface Camera_Per_Object_Transform_Pbr_Packed_Texture_Skeletal_Animation_Geometry) {
    array_copy(*renderable.indices, geometry.indices);
    renderable.shading = geometry.shading;
    array_copy(*renderable.positions, geometry.positions);
    array_copy(*renderable.bone_transform_indices, geometry.bone_transform_indices);
    array_copy(*renderable.bone_weights, geometry.bone_weights);
    array_copy(*renderable.normals, geometry.normals);
    array_copy(*renderable.tangents, geometry.tangents);
    array_copy(*renderable.texture_coordinates_0, geometry.texture_coordinates_0);
    array_copy(*renderable.texture_coordinates_1, geometry.texture_coordinates_1);
    array_copy(*renderable.base_color_factors, geometry.base_color_factors);
    array_copy(*renderable.material_parameters, geometry.material_parameters);
    array_copy(*renderable.glass_parameters, geometry.glass_parameters);
    array_copy(*renderable.volume_parameters, geometry.volume_parameters);
    array_copy(*renderable.alpha_parameters, geometry.alpha_parameters);
    array_copy(*renderable.specular_parameters, geometry.specular_parameters);
    array_copy(*renderable.base_color_texture_bindings, geometry.base_color_texture_bindings);
    array_copy(*renderable.normal_texture_bindings, geometry.normal_texture_bindings);
    array_copy(*renderable.metallic_roughness_texture_bindings, geometry.metallic_roughness_texture_bindings);
    array_copy(*renderable.ambient_occlusion_texture_bindings, geometry.ambient_occlusion_texture_bindings);
}

assign_geometry :: (renderable: *Camera_Per_Object_Transform_Pbr_Packed_Texture_Skeletal_Animation_Renderable, geometry: $T/interface Camera_Per_Object_Transform_Pbr_Packed_Texture_Skeletal_Animation_Geometry) {
    renderable.indices = geometry.indices;
    renderable.shading = geometry.shading;
    renderable.positions = geometry.positions;
    renderable.bone_transform_indices = geometry.bone_transform_indices;
    renderable.bone_weights = geometry.bone_weights;
    renderable.normals = geometry.normals;
    renderable.tangents = geometry.tangents;
    renderable.texture_coordinates_0 = geometry.texture_coordinates_0;
    renderable.texture_coordinates_1 = geometry.texture_coordinates_1;
    renderable.base_color_factors = geometry.base_color_factors;
    renderable.material_parameters = geometry.material_parameters;
    renderable.glass_parameters = geometry.glass_parameters;
    renderable.volume_parameters = geometry.volume_parameters;
    renderable.alpha_parameters = geometry.alpha_parameters;
    renderable.specular_parameters = geometry.specular_parameters;
    renderable.base_color_texture_bindings = geometry.base_color_texture_bindings;
    renderable.normal_texture_bindings = geometry.normal_texture_bindings;
    renderable.metallic_roughness_texture_bindings = geometry.metallic_roughness_texture_bindings;
    renderable.ambient_occlusion_texture_bindings = geometry.ambient_occlusion_texture_bindings;
}


deinit :: (renderable: *Camera_Per_Object_Transform_Pbr_Packed_Texture_Skeletal_Animation_Renderable) {
    array_free(renderable.indices);
    array_free(renderable.positions);
    array_free(renderable.bone_transform_indices);
    array_free(renderable.bone_weights);
    array_free(renderable.normals);
    array_free(renderable.tangents);
    array_free(renderable.texture_coordinates_0);
    array_free(renderable.texture_coordinates_1);
    array_free(renderable.base_color_factors);
    array_free(renderable.material_parameters);
    array_free(renderable.glass_parameters);
    array_free(renderable.volume_parameters);
    array_free(renderable.alpha_parameters);
    array_free(renderable.specular_parameters);
    array_free(renderable.base_color_texture_bindings);
    array_free(renderable.normal_texture_bindings);
    array_free(renderable.metallic_roughness_texture_bindings);
    array_free(renderable.ambient_occlusion_texture_bindings);
}

/*

so deinit exists but also unbuffer object exists, the difference is that deinit takes in a renderable and frees its CPU-side arrays and resets its transform slot, whereas unbuffer_object only frees the GPU-side virtual allocation, leaving the CPU data intact for potential re-buffering later.

*/
deinit :: (renderable: *Camera_Per_Object_Transform_Pbr_Packed_Texture_Skeletal_Animation_Renderable, renderer: *Camera_Per_Object_Transform_Pbr_Packed_Texture_Skeletal_Animation_Renderer) {
    unbuffer_object(*renderer.psr, renderable.object_index);
    if free_index(*renderer.local_to_world_matrix_indices, renderable.local_to_world_index) set_cached_uniform(renderer.shader_program_gl_handle, *renderer.uniform_bindings.local_to_world_matrices[renderable.local_to_world_index], Matrix4_Identity);
    renderable.local_to_world_index = 0;
    renderable.object_index = 0;
    array_free(renderable.indices);
    array_free(renderable.positions);
    array_free(renderable.bone_transform_indices);
    array_free(renderable.bone_weights);
    array_free(renderable.normals);
    array_free(renderable.tangents);
    array_free(renderable.texture_coordinates_0);
    array_free(renderable.texture_coordinates_1);
    array_free(renderable.base_color_factors);
    array_free(renderable.material_parameters);
    array_free(renderable.glass_parameters);
    array_free(renderable.volume_parameters);
    array_free(renderable.alpha_parameters);
    array_free(renderable.specular_parameters);
    array_free(renderable.base_color_texture_bindings);
    array_free(renderable.normal_texture_bindings);
    array_free(renderable.metallic_roughness_texture_bindings);
    array_free(renderable.ambient_occlusion_texture_bindings);
}


buffer_object :: (
    using renderer : *Camera_Per_Object_Transform_Pbr_Packed_Texture_Skeletal_Animation_Renderer,
    renderable : *$T/interface Camera_Per_Object_Transform_Pbr_Packed_Texture_Skeletal_Animation_Renderable,
    budgeter: *GL_Budgeter = null,
) -> success: bool {


    object_index, local_to_world_index, success := buffer_object(renderer,
            renderable.indices,

            renderable.positions,
            renderable.bone_transform_indices,
            renderable.bone_weights,
            renderable.normals,
            renderable.tangents,
            renderable.texture_coordinates_0,
            renderable.texture_coordinates_1,
            renderable.base_color_factors,
            renderable.material_parameters,
            renderable.glass_parameters,
            renderable.volume_parameters,
            renderable.alpha_parameters,
            renderable.specular_parameters,
            renderable.base_color_texture_bindings,
            renderable.normal_texture_bindings,
            renderable.metallic_roughness_texture_bindings,
            renderable.ambient_occlusion_texture_bindings,
            budgeter
    );

    if success {
        renderable.object_index = object_index;
        renderable.local_to_world_index = local_to_world_index;

    };
    return success;
}


unbuffer_object :: (renderer: *Camera_Per_Object_Transform_Pbr_Packed_Texture_Skeletal_Animation_Renderer, renderable: *Camera_Per_Object_Transform_Pbr_Packed_Texture_Skeletal_Animation_Renderable) {
    unbuffer_object(*renderer.psr, renderable.object_index);
    if free_index(*renderer.local_to_world_matrix_indices, renderable.local_to_world_index) set_cached_uniform(renderer.shader_program_gl_handle, *renderer.uniform_bindings.local_to_world_matrices[renderable.local_to_world_index], Matrix4_Identity);
    renderable.local_to_world_index = 0;
    renderable.object_index = 0;
}


queue_render :: (using renderer: *Camera_Per_Object_Transform_Pbr_Packed_Texture_Skeletal_Animation_Renderer, renderable: Camera_Per_Object_Transform_Pbr_Packed_Texture_Skeletal_Animation_Renderable) {
    queue_render(*renderer.psr, renderable.object_index);
}

Camera_Per_Object_Transform_Pbr_Packed_Texture_Skeletal_Animation_Vertex_Source :: #string END_Camera_Per_Object_Transform_Pbr_Packed_Texture_Skeletal_Animation_Vertex_Source
#version 330 core
// Generated from Jai procedure skeletal_pbr_packed_vertex_shader.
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
struct GLSL_Vertex_Shader_Input_Built_In_Variables {
    int vertex_index;
    int instance_index;
};
struct PBR_Packed_Vertex {
    GLSL_Vertex_Shader_Input_Built_In_Variables gpu;
    vec3 position;
    vec3 passthrough_normal;
    vec4 passthrough_tangent;
    vec4 passthrough_texture_coordinate_0;
    vec4 passthrough_texture_coordinate_1;
    vec4 passthrough_base_color_factor;
    vec4 passthrough_material_parameters;
    vec4 passthrough_alpha_parameters;
    vec4 passthrough_specular_parameters;
    ivec2 passthrough_base_color_texture_binding;
    ivec2 passthrough_normal_texture_binding;
    ivec2 passthrough_metallic_roughness_texture_binding;
    ivec2 passthrough_ambient_occlusion_texture_binding;
    uint local_to_world_index;
};
struct GLSL_Vertex_Shader_Output_Built_In_Variables {
    vec4 position;
};
struct GLSL_Flat_Interpolation_Fields {
    int jai_empty_marker;
};
struct PBR_Packed_Material_Varyings {
    GLSL_Flat_Interpolation_Fields interpolation;
    vec4 base_factor;
    vec4 material_values;
    vec4 specular_values;
    vec2 alpha_settings;
    ivec2 base_binding;
    ivec2 normal_binding;
    ivec2 metallic_binding;
    ivec2 occlusion_binding;
    int material_slot;
};
struct PBR_Packed_Vertex_Output {
    GLSL_Vertex_Shader_Output_Built_In_Variables gpu;
    vec3 world_position;
    vec3 world_normal;
    vec4 world_tangent;
    vec4 combined_uv0;
    vec4 combined_uv1;
    vec2 specular_uv;
    vec4 light_clip_position;
    PBR_Packed_Material_Varyings material;
};
struct Skeletal_PBR_Packed_Vertex {
    PBR_Packed_Vertex mesh;
    ivec4 bone_transform_indices;
    vec4 bone_weights;
};
in vec3 position;
in vec3 passthrough_normal;
in vec4 passthrough_tangent;
in vec4 passthrough_texture_coordinate_0;
in vec4 passthrough_texture_coordinate_1;
in vec4 passthrough_base_color_factor;
in vec4 passthrough_material_parameters;
in vec4 passthrough_alpha_parameters;
in vec4 passthrough_specular_parameters;
in ivec2 passthrough_base_color_texture_binding;
in ivec2 passthrough_normal_texture_binding;
in ivec2 passthrough_metallic_roughness_texture_binding;
in ivec2 passthrough_ambient_occlusion_texture_binding;
in uint local_to_world_index;
in ivec4 bone_transform_indices;
in vec4 bone_weights;
out vec3 passthrough_world_position;
out vec3 passthrough_world_normal;
out vec4 passthrough_world_tangent;
out vec4 passthrough_combined_uv0;
out vec4 passthrough_combined_uv1;
out vec2 passthrough_specular_uv;
out vec4 passthrough_light_clip_position;
flat out vec4 passthrough_base_factor;
flat out vec4 passthrough_material_values;
flat out vec4 passthrough_specular_values;
flat out vec2 passthrough_alpha_settings;
flat out ivec2 passthrough_base_binding;
flat out ivec2 passthrough_normal_binding;
flat out ivec2 passthrough_metallic_binding;
flat out ivec2 passthrough_occlusion_binding;
flat out int passthrough_material_slot;
uniform mat4 camera_to_clip;
uniform mat4 world_to_camera;
uniform mat4 world_to_light_clip;
uniform mat4 local_to_world_matrices[1024];
uniform mat4 bone_animation_transforms[100];

mat4 jai_pbr_bone_matrix(mat4 table[100], int index, float weight) {
    if ((((index < 0) || (index >= 100)) || (weight <= 0.0))) {
        return mat4(0.0);
    }
    return (table[index] * weight);
}

mat4 jai_pbr_animation_matrix(mat4 table[100], ivec4 ids, vec4 weights) {
    float total = 0.0;
    if ((((ids.x >= 0) && (ids.x < 100)) && (weights.x > 0.0))) {
        total += weights.x;
    }
    if ((((ids.y >= 0) && (ids.y < 100)) && (weights.y > 0.0))) {
        total += weights.y;
    }
    if ((((ids.z >= 0) && (ids.z < 100)) && (weights.z > 0.0))) {
        total += weights.z;
    }
    if ((((ids.w >= 0) && (ids.w < 100)) && (weights.w > 0.0))) {
        total += weights.w;
    }
    if ((total <= 0.0)) {
        return mat4(1.0);
    }
    return (((jai_pbr_bone_matrix(table, ids.x, weights.x) + jai_pbr_bone_matrix(table, ids.y, weights.y)) + jai_pbr_bone_matrix(table, ids.z, weights.z)) + jai_pbr_bone_matrix(table, ids.w, weights.w));
}

void jai_pbr_packed_vertex_values(mat4 camera_to_clip, mat4 world_to_camera, mat4 world_to_light_clip, mat4 local_to_world, mat4 animation, PBR_Packed_Vertex jai_var_input, out PBR_Packed_Vertex_Output jai_var_output) {
    vec4 p = (local_to_world * (animation * vec4(jai_var_input.position.x, jai_var_input.position.y, jai_var_input.position.z, 1.0)));
    mat3 tangent_matrix = (mat3(local_to_world) * mat3(animation));
    mat3 normal_matrix = transpose(inverse(tangent_matrix));
    float handedness = 1.0;
    if ((determinant(tangent_matrix) < 0.0)) {
        handedness = -(1.0);
    }
    vec3 tangent = normalize((tangent_matrix * jai_var_input.passthrough_tangent.xyz));
    jai_var_output.gpu.position = ((camera_to_clip * world_to_camera) * p);
    jai_var_output.world_position = p.xyz;
    jai_var_output.world_normal = normalize((normal_matrix * jai_var_input.passthrough_normal));
    jai_var_output.world_tangent = vec4(tangent.x, tangent.y, tangent.z, (jai_var_input.passthrough_tangent.w * handedness));
    jai_var_output.combined_uv0 = jai_var_input.passthrough_texture_coordinate_0;
    jai_var_output.combined_uv1 = jai_var_input.passthrough_texture_coordinate_1;
    jai_var_output.specular_uv = jai_var_input.passthrough_alpha_parameters.zw;
    jai_var_output.light_clip_position = (world_to_light_clip * p);
    jai_var_output.material.base_factor = jai_var_input.passthrough_base_color_factor;
    jai_var_output.material.material_values = jai_var_input.passthrough_material_parameters;
    jai_var_output.material.alpha_settings = jai_var_input.passthrough_alpha_parameters.xy;
    jai_var_output.material.specular_values = jai_var_input.passthrough_specular_parameters;
    jai_var_output.material.base_binding = jai_var_input.passthrough_base_color_texture_binding;
    jai_var_output.material.normal_binding = jai_var_input.passthrough_normal_texture_binding;
    jai_var_output.material.metallic_binding = jai_var_input.passthrough_metallic_roughness_texture_binding;
    jai_var_output.material.occlusion_binding = jai_var_input.passthrough_ambient_occlusion_texture_binding;
    jai_var_output.material.material_slot = int(jai_var_input.local_to_world_index);
}

void main() {
    Skeletal_PBR_Packed_Vertex jai_var_input;
    jai_var_input.mesh.gpu.vertex_index = gl_VertexID;
    jai_var_input.mesh.gpu.instance_index = gl_InstanceID;
    jai_var_input.mesh.position = position;
    jai_var_input.mesh.passthrough_normal = passthrough_normal;
    jai_var_input.mesh.passthrough_tangent = passthrough_tangent;
    jai_var_input.mesh.passthrough_texture_coordinate_0 = passthrough_texture_coordinate_0;
    jai_var_input.mesh.passthrough_texture_coordinate_1 = passthrough_texture_coordinate_1;
    jai_var_input.mesh.passthrough_base_color_factor = passthrough_base_color_factor;
    jai_var_input.mesh.passthrough_material_parameters = passthrough_material_parameters;
    jai_var_input.mesh.passthrough_alpha_parameters = passthrough_alpha_parameters;
    jai_var_input.mesh.passthrough_specular_parameters = passthrough_specular_parameters;
    jai_var_input.mesh.passthrough_base_color_texture_binding = passthrough_base_color_texture_binding;
    jai_var_input.mesh.passthrough_normal_texture_binding = passthrough_normal_texture_binding;
    jai_var_input.mesh.passthrough_metallic_roughness_texture_binding = passthrough_metallic_roughness_texture_binding;
    jai_var_input.mesh.passthrough_ambient_occlusion_texture_binding = passthrough_ambient_occlusion_texture_binding;
    jai_var_input.mesh.local_to_world_index = local_to_world_index;
    jai_var_input.bone_transform_indices = bone_transform_indices;
    jai_var_input.bone_weights = bone_weights;
    PBR_Packed_Vertex_Output jai_var_output;
    mat4 animation = jai_pbr_animation_matrix(bone_animation_transforms, jai_var_input.bone_transform_indices, jai_var_input.bone_weights);
    jai_pbr_packed_vertex_values(camera_to_clip, world_to_camera, world_to_light_clip, local_to_world_matrices[jai_var_input.mesh.local_to_world_index], animation, jai_var_input.mesh, jai_var_output);
    gl_Position = jai_var_output.gpu.position;
    passthrough_world_position = jai_var_output.world_position;
    passthrough_world_normal = jai_var_output.world_normal;
    passthrough_world_tangent = jai_var_output.world_tangent;
    passthrough_combined_uv0 = jai_var_output.combined_uv0;
    passthrough_combined_uv1 = jai_var_output.combined_uv1;
    passthrough_specular_uv = jai_var_output.specular_uv;
    passthrough_light_clip_position = jai_var_output.light_clip_position;
    passthrough_base_factor = jai_var_output.material.base_factor;
    passthrough_material_values = jai_var_output.material.material_values;
    passthrough_specular_values = jai_var_output.material.specular_values;
    passthrough_alpha_settings = jai_var_output.material.alpha_settings;
    passthrough_base_binding = jai_var_output.material.base_binding;
    passthrough_normal_binding = jai_var_output.material.normal_binding;
    passthrough_metallic_binding = jai_var_output.material.metallic_binding;
    passthrough_occlusion_binding = jai_var_output.material.occlusion_binding;
    passthrough_material_slot = jai_var_output.material.material_slot;
}

END_Camera_Per_Object_Transform_Pbr_Packed_Texture_Skeletal_Animation_Vertex_Source

Camera_Per_Object_Transform_Pbr_Packed_Texture_Skeletal_Animation_Fragment_Source :: #string END_Camera_Per_Object_Transform_Pbr_Packed_Texture_Skeletal_Animation_Fragment_Source
#version 330 core
// Generated from Jai procedure packed_pbr_fragment_shader.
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
struct Packed_PBR_Direct {
    vec3 diffuse;
    vec3 specular;
};
struct Packed_PBR_Point_Light {
    vec3 position;
    vec3 color;
    float intensity;
    float range;
    bool enabled;
};
struct Packed_PBR_Spot_Light {
    vec3 position;
    vec3 direction;
    vec3 color;
    float intensity;
    float inner_cos;
    float outer_cos;
    float range;
    bool enabled;
};
struct Packed_PBR_Directional_Light {
    vec3 direction;
    vec3 color;
    float intensity;
    bool enabled;
};
struct Shader_Vector4_Gradient {
    vec4 value;
    vec4 dx;
    vec4 dy;
};
in vec3 passthrough_world_position;
in vec3 passthrough_world_normal;
in vec4 passthrough_world_tangent;
in vec4 passthrough_combined_uv0;
in vec4 passthrough_combined_uv1;
in vec2 passthrough_specular_uv;
in vec4 passthrough_light_clip_position;
flat in vec4 passthrough_base_factor;
flat in vec4 passthrough_material_values;
flat in vec4 passthrough_specular_values;
flat in vec2 passthrough_alpha_settings;
flat in ivec2 passthrough_base_binding;
flat in ivec2 passthrough_normal_binding;
flat in ivec2 passthrough_metallic_binding;
flat in ivec2 passthrough_occlusion_binding;
flat in int passthrough_material_slot;
layout(location=0) out vec4 gpu_rendering_pipeline_stage_attachment_color;
uniform TextureUnitSampler2DArray packed_textures;
uniform TextureUnitSampler1D packed_texture_bounding_boxes;
uniform float packed_texture_max_mip_level;
uniform TextureUnitSamplerBuffer surface_materials;
uniform Packed_PBR_Point_Light lights[16];
uniform int num_active_lights;
uniform Packed_PBR_Spot_Light spot_lights[16];
uniform int num_active_spot_lights;
uniform vec3 camera_position;
uniform TextureUnitSamplerCube reflection_cubemap;
uniform bool use_reflection_cubemap;
uniform float reflection_strength = 1.0;
uniform float reflection_max_mip_level;
uniform TextureUnitSampler2D environment_brdf;
uniform bool use_environment_brdf;
uniform TextureUnitSamplerCube diffuse_irradiance_cubemap;
uniform bool use_diffuse_irradiance_cubemap;
uniform bool skylight_enabled;
uniform vec3 skylight_color = vec3(1.0, 1.0, 1.0);
uniform float skylight_intensity = 1.0;
uniform vec3 skylight_fallback_radiance = vec3(0.03, 0.03, 0.03);
uniform float ambient_strength = 0.03;
uniform TextureUnitSampler2D directional_shadow_map;
uniform bool use_directional_shadow_map;
uniform bool debug_render_normals;
uniform int pbr_transparency_pass;
uniform Packed_PBR_Directional_Light directional_light;
uniform float default_ambient_occlusion = 1.0;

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

float jai_srgb_decode_component(float encoded) {
    if ((encoded <= 0.04045)) {
        return (encoded / 12.92);
    }
    return pow(((encoded + 0.055) / 1.055), 2.4);
}

vec3 jai_srgb_to_linear(vec3 value) {
    return vec3(jai_srgb_decode_component(value.x), jai_srgb_decode_component(value.y), jai_srgb_decode_component(value.z));
}

float jai_packed_pbr_component(vec4 value, int index) {
    if ((index == 0)) {
        return value.x;
    }
    if ((index == 1)) {
        return value.y;
    }
    if ((index == 2)) {
        return value.z;
    }
    return value.w;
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

float jai_packed_pbr_range_fade(float distance, float range) {
    if ((range <= 0.0)) {
        return 1.0;
    }
    float fade = (1.0 - pow((distance / range), 4.0));
    return clamp(fade, 0.0, 1.0);
}

float jai_environment_distribution_ggx(float normal_dot_halfway, float alpha_squared) {
    float pi = 3.1415927;
    float denominator = (((normal_dot_halfway * normal_dot_halfway) * (alpha_squared - 1.0)) + 1.0);
    return (alpha_squared / max(float(((pi * denominator) * denominator)), float(0.0000001)));
}

float jai_packed_pbr_geometry(float no_direction, float roughness) {
    float r = (roughness + 1.0);
    float k = ((r * r) / 8.0);
    return (no_direction / ((no_direction * (1.0 - k)) + k));
}

vec3 jai_packed_pbr_fresnel(float cosine, vec3 f0, vec3 f90) {
    float remaining = (1.0 - cosine);
    remaining = clamp(remaining, 0.0, 1.0);
    return (f0 + ((f90 - f0) * pow(remaining, 5.0)));
}

vec3 jai_packed_pbr_legacy_specular(int model, vec3 normal, vec3 view, vec3 light, vec3 color, float exponent) {
    if (((model == 4) || (dot(normal, light) <= 0.0))) {
        return vec3(0.0);
    }
    float angle = max(dot(normal, normalize((view + light))), 0.0);
    if ((model == 3)) {
        angle = max(dot(((normal * (2.0 * dot(normal, light))) - light), view), 0.0);
    }
    return (color * pow(angle, max(exponent, 0.0001)));
}

Packed_PBR_Direct jai_packed_pbr_direct(vec3 normal, vec3 view, vec3 light, vec3 radiance, vec3 base, vec3 specular_color, float shininess, float metallic, float roughness, vec3 f0, vec3 f90, int model) {
    float pi = 3.1415927;
    vec3 halfway = normalize((view + light));
    float no_view = max(dot(normal, view), 0.0);
    float no_light = max(dot(normal, light), 0.0);
    float no_halfway = max(dot(normal, halfway), 0.0);
    float alpha = (roughness * roughness);
    float distribution = jai_environment_distribution_ggx(no_halfway, (alpha * alpha));
    float geometry = (jai_packed_pbr_geometry(no_view, roughness) * jai_packed_pbr_geometry(no_light, roughness));
    vec3 fresnel = jai_packed_pbr_fresnel(max(dot(halfway, view), 0.0), f0, f90);
    float denominator = (((4.0 * no_view) * no_light) + 0.0001);
    vec3 specular = (fresnel * ((distribution * geometry) / denominator));
    vec3 diffuse = (((vec3(1.0, 1.0, 1.0) - fresnel) * base) * ((1.0 - metallic) / pi));
    float specular_factor = no_light;
    if ((model >= 2)) {
        diffuse = base;
        specular = jai_packed_pbr_legacy_specular(model, normal, view, light, specular_color, shininess);
        specular_factor = 1.0;
    }
    return Packed_PBR_Direct(((diffuse * radiance) * no_light), ((specular * radiance) * specular_factor));
}

float jai_packed_pbr_shadow(bool enabled, TextureUnitSampler2D shadow, vec4 clip, vec3 normal, vec3 light) {
    if (!(enabled)) {
        return 1.0;
    }
    vec3 projected = (((clip.xyz / clip.w) * 0.5) + vec3(0.5, 0.5, 0.5));
    if ((((((projected.x < 0.0) || (projected.x > 1.0)) || (projected.y < 0.0)) || (projected.y > 1.0)) || (projected.z > 1.0))) {
        return 1.0;
    }
    float bias_value = (0.0015 * (1.0 - dot(normal, light)));
    float bias = max(bias_value, 0.0004);
    ivec2 size = textureSize(shadow, 0);
    vec2 texel = vec2((1.0 / float(size.x)), (1.0 / float(size.y)));
    float visibility = 0.0;
    for (int x = -(1), jai_glsl_range_end_2 = 1; x <= jai_glsl_range_end_2; ++x) {
        for (int y = -(1), jai_glsl_range_end_3 = 1; y <= jai_glsl_range_end_3; ++y) {
            vec2 coordinate = (projected.xy + (vec2(float(x), float(y)) * texel));
            float closest = texture(shadow, coordinate).x;
            if (((projected.z - bias) <= closest)) {
                visibility += 1.0;
            }
        }
    }
    return (visibility / 9.0);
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

vec3 jai_aces_fitted(vec3 value) {
    vec3 color = max(value, vec3(0.0));
    vec3 working = vec3(dot(vec3(0.59719, 0.35458, 0.04823), color), dot(vec3(0.07600, 0.90834, 0.01566), color), dot(vec3(0.02840, 0.13383, 0.83777), color));
    vec3 numerator = ((working * (working + vec3(0.0245786, 0.0245786, 0.0245786))) - vec3(0.000090537, 0.000090537, 0.000090537));
    vec3 denominator = ((working * ((working * 0.983729) + vec3(0.4329510, 0.4329510, 0.4329510))) + vec3(0.238081, 0.238081, 0.238081));
    vec3 fitted = (numerator / denominator);
    vec3 display = vec3(dot(vec3(1.60475, -(0.53108), -(0.07367)), fitted), dot(vec3(-(0.10208), 1.10813, -(0.00605)), fitted), dot(vec3(-(0.00327), -(0.07276), 1.07602), fitted));
    return clamp(display, 0.0, 1.0);
}

vec3 jai_tone_map_aces_to_srgb(vec3 value) {
    return jai_linear_to_srgb(jai_aces_fitted(value));
}

void main() {
    Shader_Vector4_Gradient gradient_combined_uv0 = Shader_Vector4_Gradient(passthrough_combined_uv0, dFdx(passthrough_combined_uv0), dFdy(passthrough_combined_uv0));
    Shader_Vector4_Gradient gradient_combined_uv1 = Shader_Vector4_Gradient(passthrough_combined_uv1, dFdx(passthrough_combined_uv1), dFdy(passthrough_combined_uv1));
    Shader_Vector2_Gradient gradient_specular_uv = Shader_Vector2_Gradient(passthrough_specular_uv, dFdx(passthrough_specular_uv), dFdy(passthrough_specular_uv));
    bool jai_fragment_discarded = false;
    vec4 surface = texelFetch(surface_materials, (passthrough_material_slot * 3));
    vec4 legacy = texelFetch(surface_materials, ((passthrough_material_slot * 3) + 1));
    vec4 emission = texelFetch(surface_materials, ((passthrough_material_slot * 3) + 2));
    int model = int(surface.w);
    Shader_Vector2_Gradient base_uv = Shader_Vector2_Gradient(gradient_combined_uv0.value.xy, gradient_combined_uv0.dx.xy, gradient_combined_uv0.dy.xy);
    Shader_Vector2_Gradient normal_uv = Shader_Vector2_Gradient(gradient_combined_uv0.value.zw, gradient_combined_uv0.dx.zw, gradient_combined_uv0.dy.zw);
    Shader_Vector2_Gradient metallic_uv = Shader_Vector2_Gradient(gradient_combined_uv1.value.xy, gradient_combined_uv1.dx.xy, gradient_combined_uv1.dy.xy);
    Shader_Vector2_Gradient occlusion_uv = Shader_Vector2_Gradient(gradient_combined_uv1.value.zw, gradient_combined_uv1.dx.zw, gradient_combined_uv1.dy.zw);
    vec4 base_sample = jai_sample_packed_color(packed_textures, packed_texture_bounding_boxes, packed_texture_max_mip_level, base_uv, passthrough_base_binding.x, passthrough_base_binding.y, vec4(1.0, 1.0, 1.0, 1.0));
    vec4 normal_sample = jai_sample_packed_color(packed_textures, packed_texture_bounding_boxes, packed_texture_max_mip_level, normal_uv, passthrough_normal_binding.x, passthrough_normal_binding.y, vec4(0.5, 0.5, 1.0, 1.0));
    vec4 mr = jai_sample_packed_color(packed_textures, packed_texture_bounding_boxes, packed_texture_max_mip_level, metallic_uv, passthrough_metallic_binding.x, passthrough_metallic_binding.y, vec4(1.0, 1.0, 1.0, 1.0));
    float default_ao = default_ambient_occlusion;
    vec4 ao_sample = jai_sample_packed_color(packed_textures, packed_texture_bounding_boxes, packed_texture_max_mip_level, occlusion_uv, passthrough_occlusion_binding.x, passthrough_occlusion_binding.y, vec4(default_ao, default_ao, default_ao, default_ao));
    vec3 decoded_base = base_sample.xyz;
    if ((passthrough_base_binding.x >= 0)) {
        decoded_base = jai_srgb_to_linear(decoded_base);
    }
    vec3 base = (decoded_base * passthrough_base_factor.xyz);
    float alpha = (base_sample.w * passthrough_base_factor.w);
    float metallic = clamp((mr.z * passthrough_material_values.x), 0.0, 1.0);
    float roughness = clamp((mr.y * passthrough_material_values.y), 0.04, 1.0);
    float ao = mix(1.0, ao_sample.x, clamp(passthrough_material_values.w, 0.0, 1.0));
    if ((model == 1)) {
        metallic = 0.0;
        float gloss = (jai_packed_pbr_component(mr, clamp(int(emission.w), 0, 3)) * passthrough_material_values.y);
        float inverse_gloss = (1.0 - gloss);
        roughness = clamp(inverse_gloss, 0.04, 1.0);
    }
    if (((passthrough_alpha_settings.x == 1.0) && (alpha < passthrough_alpha_settings.y))) {
        jai_fragment_discarded = true;
        if (jai_fragment_discarded) discard;
        return;
    }
    float coverage = 1.0;
    if ((passthrough_alpha_settings.x == 2.0)) {
        coverage = clamp(alpha, 0.0, 1.0);
    }
    if (((pbr_transparency_pass == 1) && (coverage < 1.0))) {
        jai_fragment_discarded = true;
        if (jai_fragment_discarded) discard;
        return;
    }
    if (((pbr_transparency_pass == 2) && ((coverage <= 0.0) || (coverage >= 1.0)))) {
        jai_fragment_discarded = true;
        if (jai_fragment_discarded) discard;
        return;
    }
    if ((((passthrough_alpha_settings.x == 2.0) && (coverage <= 0.0)) && (pbr_transparency_pass != 3))) {
        jai_fragment_discarded = true;
        if (jai_fragment_discarded) discard;
        return;
    }
    vec3 normal = jai_light_baked_normal(normal_sample.xyz, passthrough_world_normal, passthrough_world_tangent, passthrough_material_values.z);
    if (debug_render_normals) {
        vec3 color = ((normal * 0.5) + vec3(0.5, 0.5, 0.5));
        gpu_rendering_pipeline_stage_attachment_color = vec4(color.x, color.y, color.z, 1.0);
        if (jai_fragment_discarded) discard;
        return;
    }
    vec3 view = normalize((camera_position - passthrough_world_position));
    vec4 specular_sample = jai_sample_packed_color(packed_textures, packed_texture_bounding_boxes, packed_texture_max_mip_level, gradient_specular_uv, int(passthrough_specular_values.z), int(passthrough_specular_values.w), vec4(1.0, 1.0, 1.0, 1.0));
    int channel = clamp(int(passthrough_specular_values.y), 0, 3);
    float strength = clamp((passthrough_specular_values.x * jai_packed_pbr_component(specular_sample, channel)), 0.0, 1.0);
    float dielectric = (0.04 * strength);
    vec3 f0 = mix(vec3(dielectric, dielectric, dielectric), base, metallic);
    float grazing = mix(strength, 1.0, metallic);
    vec3 f90 = vec3(grazing, grazing, grazing);
    vec3 decoded_specular = specular_sample.xyz;
    if ((int(passthrough_specular_values.z) >= 0)) {
        decoded_specular = jai_srgb_to_linear(decoded_specular);
    }
    vec3 specular_color = (surface.xyz * decoded_specular);
    float shininess = (legacy.w * mr.y);
    if ((model == 1)) {
        f0 = clamp(specular_color, 0.0, 1.0);
        f90 = vec3(1.0, 1.0, 1.0);
        base *= (1.0 - max(f0.x, max(f0.y, f0.z)));
    }
    vec3 diffuse = vec3(0.0);
    vec3 specular = vec3(0.0);
    for (int i = 0, jai_glsl_range_end_0 = 15; i <= jai_glsl_range_end_0; ++i) {
        if ((i >= num_active_lights)) {
            break;
        }
        Packed_PBR_Point_Light light = lights[i];
        if (!(light.enabled)) {
            continue;
        }
        vec3 offset = (light.position - passthrough_world_position);
        float distance = length(offset);
        vec3 direction = (offset / max(distance, 0.0001));
        float attenuation_value = (distance * distance);
        float attenuation = (1.0 / max(attenuation_value, 0.0001));
        vec3 radiance = (light.color * ((light.intensity * attenuation) * jai_packed_pbr_range_fade(distance, light.range)));
        Packed_PBR_Direct contribution = jai_packed_pbr_direct(normal, view, direction, radiance, base, specular_color, shininess, metallic, roughness, f0, f90, model);
        diffuse += contribution.diffuse;
        specular += contribution.specular;
    }
    for (int i = 0, jai_glsl_range_end_1 = 15; i <= jai_glsl_range_end_1; ++i) {
        if ((i >= num_active_spot_lights)) {
            break;
        }
        Packed_PBR_Spot_Light light = spot_lights[i];
        if (!(light.enabled)) {
            continue;
        }
        vec3 offset = (light.position - passthrough_world_position);
        float distance = length(offset);
        vec3 direction = (offset / max(distance, 0.0001));
        float cosine = dot(normalize(light.direction), -(direction));
        float cone_width = (light.inner_cos - light.outer_cos);
        float fade = clamp(((cosine - light.outer_cos) / max(cone_width, 0.0001)), 0.0, 1.0);
        float attenuation_value = (distance * distance);
        float attenuation = (1.0 / max(attenuation_value, 0.0001));
        vec3 radiance = (light.color * (((light.intensity * attenuation) * fade) * jai_packed_pbr_range_fade(distance, light.range)));
        Packed_PBR_Direct contribution = jai_packed_pbr_direct(normal, view, direction, radiance, base, specular_color, shininess, metallic, roughness, f0, f90, model);
        diffuse += contribution.diffuse;
        specular += contribution.specular;
    }
    if (directional_light.enabled) {
        Packed_PBR_Directional_Light light = directional_light;
        vec3 direction = normalize(-(light.direction));
        float visibility = jai_packed_pbr_shadow(use_directional_shadow_map, directional_shadow_map, passthrough_light_clip_position, normal, direction);
        Packed_PBR_Direct contribution = jai_packed_pbr_direct(normal, view, direction, (light.color * light.intensity), base, specular_color, shininess, metallic, roughness, f0, f90, model);
        diffuse += (contribution.diffuse * visibility);
        specular += (contribution.specular * visibility);
    }
    vec3 ambient = (base * (ambient_strength * ao));
    if (skylight_enabled) {
        vec3 environment = skylight_fallback_radiance;
        if (use_diffuse_irradiance_cubemap) {
            environment = texture(diffuse_irradiance_cubemap, normal).xyz;
        }
        vec3 fresnel = jai_packed_pbr_fresnel(max(dot(normal, view), 0.0), f0, f90);
        ambient = (((((vec3(1.0, 1.0, 1.0) - fresnel) * base) * environment) * skylight_color) * (((1.0 - metallic) * skylight_intensity) * ao));
    }
    if ((model >= 2)) {
        ambient = (legacy.xyz * (ambient_strength * ao));
    }
    vec3 environment_specular = vec3(0.0);
    if ((use_reflection_cubemap && (model < 2))) {
        vec3 reflected = ((normal * (2.0 * dot(normal, view))) - view);
        vec3 environment = textureLod(reflection_cubemap, reflected, (roughness * reflection_max_mip_level)).xyz;
        float no_view = max(dot(normal, view), 0.0);
        vec2 brdf;
        if (use_environment_brdf) {
            brdf = texture(environment_brdf, vec2(no_view, roughness)).xy;
        } else {
            vec4 r = ((vec4(-(1.0), -(0.0275), -(0.572), 0.022) * roughness) + vec4(1.0, 0.0425, 1.04, -(0.04)));
            float a = ((min((r.x * r.x), exp2((-(9.28) * no_view))) * r.x) + r.y);
            brdf = ((vec2(-(1.04), 1.04) * a) + r.zw);
        }
        environment_specular = ((environment * max(((f0 * brdf.x) + (f90 * brdf.y)), vec3(0.0))) * (reflection_strength * ao));
    }
    float output_alpha = coverage;
    if ((pbr_transparency_pass == 3)) {
        vec3 fresnel = jai_packed_pbr_fresnel(max(dot(normal, view), 0.0), f0, f90);
        float fresnel_alpha = clamp((max(max(fresnel.x, fresnel.y), fresnel.z) * 0.35), 0.0, 0.35);
        output_alpha = clamp(max(alpha, fresnel_alpha), 0.0, 0.95);
    }
    vec3 color = ((((ambient + diffuse) + specular) + environment_specular) + emission.xyz);
    if ((model == 5)) {
        color = (base + emission.xyz);
    }
    color = jai_tone_map_aces_to_srgb(color);
    gpu_rendering_pipeline_stage_attachment_color = vec4(color.x, color.y, color.z, output_alpha);
    if (jai_fragment_discarded) discard;
}

END_Camera_Per_Object_Transform_Pbr_Packed_Texture_Skeletal_Animation_Fragment_Source
