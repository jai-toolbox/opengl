// auto-generated renderer for shader: Ui_Image
// do not edit manually.

#scope_file
vertex_source :: #import "tbx/virtual_gpu_rendering/shaders/ui";
fragment_source :: #import "tbx/virtual_gpu_rendering/shaders/ui";
#scope_export
Ui_Image_original_vertex_shader :: vertex_source.ui_image_vertex_shader;
Ui_Image_original_fragment_shader :: fragment_source.ui_image_fragment_shader;

#scope_file
Uniform_Bindings :: struct {
    texture_sampler: Cached_Uniform(GL_Texture_Unit);
}
#scope_export


Ui_Image_Renderer :: struct {
    using #as psr : Per_Shader_Renderer = .{max_num_elements_in_each_buffer = 100000};


    uniform_bindings: Uniform_Bindings;

    positions_buffer_gl_handle: GL_Buffer_Handle;
    passthrough_rgba_colors_buffer_gl_handle: GL_Buffer_Handle;
    passthrough_texture_coordinates_buffer_gl_handle: GL_Buffer_Handle;


    // immediate-mode buffers
    immediate_vertex_attribute_array_gl_handle: GL_Vertex_Array_Handle;
    immediate_index_buffer_gl_handle: GL_Buffer_Handle;
    immediate_positions_buffer_gl_handle: GL_Buffer_Handle;
    immediate_passthrough_rgba_colors_buffer_gl_handle: GL_Buffer_Handle;
    immediate_passthrough_texture_coordinates_buffer_gl_handle: GL_Buffer_Handle;

}


init :: (using renderer : *Ui_Image_Renderer) -> bool {
    vertex_shader_source := Ui_Image_Vertex_Source;
    fragment_shader_source := Ui_Image_Fragment_Source;

    if !init(*renderer.psr, vertex_shader_source, fragment_shader_source, max_num_elements_in_each_buffer) return false;
    init_buffers_no_data(renderer);
    init_immediate_buffers(renderer);


    cache_uniform_bindings(renderer);

    return true;
}


deinit :: (using renderer : *Ui_Image_Renderer) {
    renderer.uniform_bindings=.{};
    deinit(*psr);

    gl_delete_buffer(positions_buffer_gl_handle);
    gl_delete_buffer(passthrough_rgba_colors_buffer_gl_handle);
    gl_delete_buffer(passthrough_texture_coordinates_buffer_gl_handle);

    // immediate-mode cleanup
    gl_delete_buffer(immediate_index_buffer_gl_handle);
    gl_delete_buffer(immediate_positions_buffer_gl_handle);
    gl_delete_buffer(immediate_passthrough_rgba_colors_buffer_gl_handle);
    gl_delete_buffer(immediate_passthrough_texture_coordinates_buffer_gl_handle);
    gl_delete_vertex_array(immediate_vertex_attribute_array_gl_handle);
}

// Refresh destinations after linking; existing owned CPU values survive a rebind.
cache_uniform_bindings :: (using renderer:*Ui_Image_Renderer) {
    initialize_sampler_units:=uniform_bindings.texture_sampler.binding.reference.program==0;
    rebind_cached_uniform(*uniform_bindings.texture_sampler,shader_program_gl_handle,"texture_sampler");
    if initialize_sampler_units {
    next_unit:GL_Texture_Unit;
    if gl_uniform_binding_is_valid(renderer.uniform_bindings.texture_sampler.binding) { set_cached_uniform(shader_program_gl_handle,*renderer.uniform_bindings.texture_sampler,next_unit); next_unit += 1; }
    }
}

// Draws flush automatically. Call explicitly before a manual draw or native readback.
flush_uniforms :: (renderer:*Ui_Image_Renderer)->bool {
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.texture_sampler) return false;
    return true;
}

// Stage one owned value. Draws or flush_uniforms upload pending values.
set_uniform :: (renderer:*Ui_Image_Renderer, uniform:*Cached_Uniform($T), value:T)->bool {
    return set_cached_uniform(renderer.shader_program_gl_handle,uniform,value);
}

bind_texture_to_unit_selected_by_sampler_uniform :: (renderer:*Ui_Image_Renderer, sampler_uniform:*Cached_Uniform(GL_Texture_Unit), texture_handle:GL_Texture_Handle($Kind)) {
    // Binding a texture needs the current sampler unit before the draw flush.
    if !flush_cached_uniform(renderer.shader_program_gl_handle,sampler_uniform) return;
    if !gl_uniform_binding_is_valid(sampler_uniform.binding) return;
    gl_bind_texture_to_unit_selected_by_sampler_uniform(renderer.shader_program_gl_handle,gl_native_uniform_location(sampler_uniform.binding),texture_handle);
}



init_buffers_no_data :: (using apcr : *Ui_Image_Renderer) { // todo change renderer name

    vertex_attribute_array_gl_handle = gl_create_vertex_array();
    gl_bind_vertex_array(vertex_attribute_array_gl_handle);



    index_buffer_gl_handle = gl_create_buffer();
    gl_bind_buffer_to_binding_target(GL_ELEMENT_ARRAY_BUFFER, index_buffer_gl_handle);
    // note: it's probably wrong to use  max_num_elements_in_each_buffer because as noted before the number of indices
    // could be larger than this value if we try and render all objects, but we won't care about that until it's a problem.
    gl_allocate_storage_for_buffer_bound_to_binding_target(GL_ELEMENT_ARRAY_BUFFER, size_of(u32) * max_num_elements_in_each_buffer, null, GL_DYNAMIC_DRAW);
    index_buffer_capacity_in_indices = cast(int) max_num_elements_in_each_buffer;
    // note: we don't have to init the vertex attribute for indices because they used in the shader program for rendering, they're just used during glDrawElements.

    generate_buffer_for_vertex_attribute(*positions_buffer_gl_handle, Vector3, max_num_elements_in_each_buffer);
    init_vertex_attribute(shader_program_gl_handle, vertex_attribute_array_gl_handle, positions_buffer_gl_handle, "position", 3, GL_FLOAT, GL_FALSE, 0, null);

    generate_buffer_for_vertex_attribute(*passthrough_rgba_colors_buffer_gl_handle, Vector4, max_num_elements_in_each_buffer);
    init_vertex_attribute(shader_program_gl_handle, vertex_attribute_array_gl_handle, passthrough_rgba_colors_buffer_gl_handle, "passthrough_rgba_color", 4, GL_FLOAT, GL_FALSE, 0, null);

    generate_buffer_for_vertex_attribute(*passthrough_texture_coordinates_buffer_gl_handle, Vector2, max_num_elements_in_each_buffer);
    init_vertex_attribute(shader_program_gl_handle, vertex_attribute_array_gl_handle, passthrough_texture_coordinates_buffer_gl_handle, "passthrough_texture_coordinate", 2, GL_FLOAT, GL_FALSE, 0, null);



	gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, 0);
}



init_immediate_buffers :: (using renderer : *Ui_Image_Renderer) {

    immediate_vertex_attribute_array_gl_handle = gl_create_vertex_array();
    gl_bind_vertex_array(immediate_vertex_attribute_array_gl_handle);

    immediate_index_buffer_gl_handle = gl_create_buffer();
    gl_bind_buffer_to_binding_target(GL_ELEMENT_ARRAY_BUFFER, immediate_index_buffer_gl_handle);
    gl_allocate_storage_for_buffer_bound_to_binding_target(GL_ELEMENT_ARRAY_BUFFER, size_of(u32) * 65536, null, GL_STREAM_DRAW);


    generate_buffer_for_vertex_attribute(*immediate_positions_buffer_gl_handle, Vector3, 65536);
    init_vertex_attribute(shader_program_gl_handle, immediate_vertex_attribute_array_gl_handle, immediate_positions_buffer_gl_handle, "position", 3, GL_FLOAT, GL_FALSE, 0, null);

    generate_buffer_for_vertex_attribute(*immediate_passthrough_rgba_colors_buffer_gl_handle, Vector4, 65536);
    init_vertex_attribute(shader_program_gl_handle, immediate_vertex_attribute_array_gl_handle, immediate_passthrough_rgba_colors_buffer_gl_handle, "passthrough_rgba_color", 4, GL_FLOAT, GL_FALSE, 0, null);

    generate_buffer_for_vertex_attribute(*immediate_passthrough_texture_coordinates_buffer_gl_handle, Vector2, 65536);
    init_vertex_attribute(shader_program_gl_handle, immediate_vertex_attribute_array_gl_handle, immediate_passthrough_texture_coordinates_buffer_gl_handle, "passthrough_texture_coordinate", 2, GL_FLOAT, GL_FALSE, 0, null);



    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, 0);
}

// todo ability to specify the transform matrix upon buffering?
buffer_object :: (
        using renderer: *Ui_Image_Renderer,
        indices : [] u32,
        positions : [] Vector3,
        rgba_colors : [] Vector4,
        texture_coordinates : [] Vector2,

        budgeter: *GL_Budgeter = null

        ) -> object_index: u32, success: bool {

    /*
    note: we use the positions as count, becaues that is the actual data that needs to be in the buffer
    the indices use duplicates sometimes to refer to the same vertex multiple times.
    */
    length := positions.count;
    if length == 0 { return 0, false; }
    index, success := allocate_buffered_object(*renderer.psr, cast(u32) length, indices);
    if !success {
        log("ran out of virtual memory");
        return 0, false;
    }



    gl_bind_vertex_array(vertex_attribute_array_gl_handle);


    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, positions_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(budgeter, GL_ARRAY_BUFFER, index * size_of(Vector3), positions.count * size_of(Vector3), positions.data);



    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_rgba_colors_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(budgeter, GL_ARRAY_BUFFER, index * size_of(Vector4), rgba_colors.count * size_of(Vector4), rgba_colors.data);



    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_texture_coordinates_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(budgeter, GL_ARRAY_BUFFER, index * size_of(Vector2), texture_coordinates.count * size_of(Vector2), texture_coordinates.data);




    gl_unbind_vertex_array();

    return index, true;
}

/*

so this function is kinda sketchy right now, you can only rebuffer an object if it takes up the exact same size,
if you're rebuffering things and using up more space then you did before you'll start having undefined behavior in rendering and things
will go off the rails.

*/
rebuffer_object :: (using renderer : *Ui_Image_Renderer, renderable : $T/interface Ui_Image_Renderable) {

    gl_bind_vertex_array(vertex_attribute_array_gl_handle);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, positions_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, renderable.object_index * size_of(Vector3), renderable.positions.count * size_of(Vector3), renderable.positions.data);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_rgba_colors_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, renderable.object_index * size_of(Vector4), renderable.rgba_colors.count * size_of(Vector4), renderable.rgba_colors.data);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, passthrough_texture_coordinates_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, renderable.object_index * size_of(Vector2), renderable.texture_coordinates.count * size_of(Vector2), renderable.texture_coordinates.data);


    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, 0);
    gl_unbind_vertex_array();
}

// Indices are relative to this buffered object's first vertex.
update_object_indices :: (renderer : *Ui_Image_Renderer, object_index : u32, indices : [] u32) -> bool {
    return update_object_indices(*renderer.psr, object_index, indices);
}

update_object_indices :: (renderer : *Ui_Image_Renderer, renderable : $T/interface Ui_Image_Renderable, indices : [] u32) -> bool {
    return update_object_indices(renderer, renderable.object_index, indices);
}

queue_render :: (renderer : *Ui_Image_Renderer, object_index : u32) {
    queue_render(*renderer.psr, object_index);
}


unbuffer_object :: (renderer : *Ui_Image_Renderer, object_index : u32) {
    unbuffer_object(*renderer.psr, object_index);
}

render :: (using renderer : *Ui_Image_Renderer, primitive_mode: GL_Primitive_Topology = .TRIANGLES) {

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


immediate_render :: (
        using renderer: *Ui_Image_Renderer,
        indices : [] u32,
        positions : [] Vector3,
        rgba_colors : [] Vector4,
        texture_coordinates : [] Vector2
        ) {

    assert(indices.count > 0, "No indices to render.");

    gl_bind_shader_program(shader_program_gl_handle);
    gl_bind_vertex_array(immediate_vertex_attribute_array_gl_handle);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, immediate_positions_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, 0, positions.count * size_of(Vector3), positions.data);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, immediate_passthrough_rgba_colors_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, 0, rgba_colors.count * size_of(Vector4), rgba_colors.data);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, immediate_passthrough_texture_coordinates_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, 0, texture_coordinates.count * size_of(Vector2), texture_coordinates.data);


    gl_bind_buffer_to_binding_target(GL_ELEMENT_ARRAY_BUFFER, immediate_index_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ELEMENT_ARRAY_BUFFER, 0, indices.count * size_of(u32), indices.data);

    if !flush_uniforms(renderer) {gl_unbind_vertex_array();gl_unbind_shader_program();return;}
    gl_draw_indexed_vertices_from_bound_vertex_array(.TRIANGLES, xx indices.count, GL_UNSIGNED_INT, cast(*void) 0);

    gl_unbind_vertex_array();
    gl_unbind_shader_program();
}


immediate_render :: (using renderer : *Ui_Image_Renderer, geometry : $T/interface Ui_Image_Geometry) {
    immediate_render(renderer,
            geometry.indices,
            geometry.positions,
            geometry.rgba_colors,
            geometry.texture_coordinates
    );
}


Ui_Image_Renderable :: struct {
    indices : [..] u32;
    object_index : u32;

    positions: [..] Vector3;
    rgba_colors: [..] Vector4;
    texture_coordinates: [..] Vector2;

}


Ui_Image_Geometry :: struct {
    indices : [..] u32;
    positions: [..] Vector3;
    rgba_colors: [..] Vector4;
    texture_coordinates: [..] Vector2;
}

assign_geometry_copy :: (renderable: *Ui_Image_Renderable, geometry: $T/interface Ui_Image_Geometry) {
    array_copy(*renderable.indices, geometry.indices);
    array_copy(*renderable.positions, geometry.positions);
    array_copy(*renderable.rgba_colors, geometry.rgba_colors);
    array_copy(*renderable.texture_coordinates, geometry.texture_coordinates);
}

assign_geometry :: (renderable: *Ui_Image_Renderable, geometry: $T/interface Ui_Image_Geometry) {
    renderable.indices = geometry.indices;
    renderable.positions = geometry.positions;
    renderable.rgba_colors = geometry.rgba_colors;
    renderable.texture_coordinates = geometry.texture_coordinates;
}


deinit :: (renderable: *Ui_Image_Renderable) {
    array_free(renderable.indices);
    array_free(renderable.positions);
    array_free(renderable.rgba_colors);
    array_free(renderable.texture_coordinates);
}

/*

so deinit exists but also unbuffer object exists, the difference is that deinit takes in a renderable and frees its CPU-side arrays and resets its transform slot, whereas unbuffer_object only frees the GPU-side virtual allocation, leaving the CPU data intact for potential re-buffering later.

*/
deinit :: (renderable: *Ui_Image_Renderable, renderer: *Ui_Image_Renderer) {
    unbuffer_object(*renderer.psr, renderable.object_index);
    array_free(renderable.indices);
    array_free(renderable.positions);
    array_free(renderable.rgba_colors);
    array_free(renderable.texture_coordinates);
}


buffer_object :: (
    using renderer : *Ui_Image_Renderer,
    renderable : *$T/interface Ui_Image_Renderable,
    budgeter: *GL_Budgeter = null,
) -> success: bool {


    object_index, success := buffer_object(renderer,
            renderable.indices,

            renderable.positions,
            renderable.rgba_colors,
            renderable.texture_coordinates,
            budgeter
    );

    if success {
        renderable.object_index = object_index;

    };
    return success;
}


unbuffer_object :: (renderer: *Ui_Image_Renderer, renderable: *Ui_Image_Renderable) {
    unbuffer_object(*renderer.psr, renderable.object_index);
    renderable.object_index = 0;
}


queue_render :: (using renderer: *Ui_Image_Renderer, renderable: Ui_Image_Renderable) {
    queue_render(*renderer.psr, renderable.object_index);
}

Ui_Image_Vertex_Source :: #string END_Ui_Image_Vertex_Source
#version 330 core
// Generated from Jai procedure ui_image_vertex_shader.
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
in vec4 passthrough_rgba_color;
in vec2 passthrough_texture_coordinate;
out vec4 passthrough_tint;
out vec2 passthrough_uv;

void main() {
    gl_Position = vec4(position.x, position.y, 0.0, 1.0);
    passthrough_tint = passthrough_rgba_color;
    passthrough_uv = passthrough_texture_coordinate;
}

END_Ui_Image_Vertex_Source

Ui_Image_Fragment_Source :: #string END_Ui_Image_Fragment_Source
#version 330 core
// Generated from Jai procedure ui_image_fragment_shader.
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
in vec4 passthrough_tint;
in vec2 passthrough_uv;
layout(location=0) out vec4 gpu_rendering_pipeline_stage_attachment_color;
uniform TextureUnitSampler2D texture_sampler;

void main() {
    vec4 sample = texture(texture_sampler, passthrough_uv);
    gpu_rendering_pipeline_stage_attachment_color = vec4((sample.x * passthrough_tint.x), (sample.y * passthrough_tint.y), (sample.z * passthrough_tint.z), (sample.w * passthrough_tint.w));
}

END_Ui_Image_Fragment_Source
