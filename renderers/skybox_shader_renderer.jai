// auto-generated renderer for shader: Skybox_Shader
// do not edit manually.

#scope_file
vertex_source :: #import "tbx/virtual_gpu_rendering/shaders/skybox";
fragment_source :: #import "tbx/virtual_gpu_rendering/shaders/skybox";
#scope_export
Skybox_Shader_original_vertex_shader :: vertex_source.skybox_vertex_shader;
Skybox_Shader_original_fragment_shader :: fragment_source.skybox_fragment_shader;

#scope_file
Uniform_Bindings :: struct {
    world_to_camera: Cached_Uniform(Matrix4);
    camera_to_clip: Cached_Uniform(Matrix4);
    skybox_cubemap: Cached_Uniform(GL_Texture_Unit);
    exposure: Cached_Uniform(float32);
}
#scope_export


Skybox_Shader_Renderer :: struct {
    using #as psr : Per_Shader_Renderer = .{max_num_elements_in_each_buffer = 100000};


    uniform_bindings: Uniform_Bindings;

    positions_buffer_gl_handle: GL_Buffer_Handle;


}


init :: (using renderer : *Skybox_Shader_Renderer) -> bool {
    vertex_shader_source := Skybox_Shader_Vertex_Source;
    fragment_shader_source := Skybox_Shader_Fragment_Source;

    if !init(*renderer.psr, vertex_shader_source, fragment_shader_source, max_num_elements_in_each_buffer) return false;
    init_buffers_no_data(renderer);


    cache_uniform_bindings(renderer);

    return true;
}


deinit :: (using renderer : *Skybox_Shader_Renderer) {
    renderer.uniform_bindings=.{};
    deinit(*psr);

    gl_delete_buffer(positions_buffer_gl_handle);
}

// Refresh destinations after linking; existing owned CPU values survive a rebind.
cache_uniform_bindings :: (using renderer:*Skybox_Shader_Renderer) {
    initialize_sampler_units:=uniform_bindings.skybox_cubemap.binding.reference.program==0;
    rebind_cached_uniform(*uniform_bindings.world_to_camera,shader_program_gl_handle,"world_to_camera");
    rebind_cached_uniform(*uniform_bindings.camera_to_clip,shader_program_gl_handle,"camera_to_clip");
    rebind_cached_uniform(*uniform_bindings.skybox_cubemap,shader_program_gl_handle,"skybox_cubemap");
    rebind_cached_uniform(*uniform_bindings.exposure,shader_program_gl_handle,"exposure");
    if initialize_sampler_units {
    next_unit:GL_Texture_Unit;
    if gl_uniform_binding_is_valid(renderer.uniform_bindings.skybox_cubemap.binding) { set_cached_uniform(shader_program_gl_handle,*renderer.uniform_bindings.skybox_cubemap,next_unit); next_unit += 1; }
    }
}

// Draws flush automatically. Call explicitly before a manual draw or native readback.
flush_uniforms :: (renderer:*Skybox_Shader_Renderer)->bool {
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.world_to_camera) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.camera_to_clip) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.skybox_cubemap) return false;
    if !flush_cached_uniform(renderer.shader_program_gl_handle,*renderer.uniform_bindings.exposure) return false;
    return true;
}

// Stage one owned value. Draws or flush_uniforms upload pending values.
set_uniform :: (renderer:*Skybox_Shader_Renderer, uniform:*Cached_Uniform($T), value:T)->bool {
    return set_cached_uniform(renderer.shader_program_gl_handle,uniform,value);
}

bind_texture_to_unit_selected_by_sampler_uniform :: (renderer:*Skybox_Shader_Renderer, sampler_uniform:*Cached_Uniform(GL_Texture_Unit), texture_handle:GL_Texture_Handle($Kind)) {
    // Binding a texture needs the current sampler unit before the draw flush.
    if !flush_cached_uniform(renderer.shader_program_gl_handle,sampler_uniform) return;
    if !gl_uniform_binding_is_valid(sampler_uniform.binding) return;
    gl_bind_texture_to_unit_selected_by_sampler_uniform(renderer.shader_program_gl_handle,gl_native_uniform_location(sampler_uniform.binding),texture_handle);
}



init_buffers_no_data :: (using apcr : *Skybox_Shader_Renderer) { // todo change renderer name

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



	gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, 0);
}

// todo ability to specify the transform matrix upon buffering?
buffer_object :: (
        using renderer: *Skybox_Shader_Renderer,
        indices : [] u32,
        positions : [] Vector3,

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




    gl_unbind_vertex_array();

    return index, true;
}

/*

so this function is kinda sketchy right now, you can only rebuffer an object if it takes up the exact same size,
if you're rebuffering things and using up more space then you did before you'll start having undefined behavior in rendering and things
will go off the rails.

*/
rebuffer_object :: (using renderer : *Skybox_Shader_Renderer, renderable : $T/interface Skybox_Shader_Renderable) {

    gl_bind_vertex_array(vertex_attribute_array_gl_handle);

    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, positions_buffer_gl_handle);
    gl_update_subdata_in_buffer_bound_to_binding_target(GL_ARRAY_BUFFER, renderable.object_index * size_of(Vector3), renderable.positions.count * size_of(Vector3), renderable.positions.data);


    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER, 0);
    gl_unbind_vertex_array();
}

// Indices are relative to this buffered object's first vertex.
update_object_indices :: (renderer : *Skybox_Shader_Renderer, object_index : u32, indices : [] u32) -> bool {
    return update_object_indices(*renderer.psr, object_index, indices);
}

update_object_indices :: (renderer : *Skybox_Shader_Renderer, renderable : $T/interface Skybox_Shader_Renderable, indices : [] u32) -> bool {
    return update_object_indices(renderer, renderable.object_index, indices);
}

queue_render :: (renderer : *Skybox_Shader_Renderer, object_index : u32) {
    queue_render(*renderer.psr, object_index);
}


unbuffer_object :: (renderer : *Skybox_Shader_Renderer, object_index : u32) {
    unbuffer_object(*renderer.psr, object_index);
}

render :: (using renderer : *Skybox_Shader_Renderer, primitive_mode: GL_Primitive_Topology = .TRIANGLES) {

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


Skybox_Shader_Renderable :: struct {
    indices : [..] u32;
    object_index : u32;

    positions: [..] Vector3;

}


Skybox_Shader_Geometry :: struct {
    indices : [..] u32;
    positions: [..] Vector3;
}

assign_geometry_copy :: (renderable: *Skybox_Shader_Renderable, geometry: $T/interface Skybox_Shader_Geometry) {
    array_copy(*renderable.indices, geometry.indices);
    array_copy(*renderable.positions, geometry.positions);
}

assign_geometry :: (renderable: *Skybox_Shader_Renderable, geometry: $T/interface Skybox_Shader_Geometry) {
    renderable.indices = geometry.indices;
    renderable.positions = geometry.positions;
}


deinit :: (renderable: *Skybox_Shader_Renderable) {
    array_free(renderable.indices);
    array_free(renderable.positions);
}

/*

so deinit exists but also unbuffer object exists, the difference is that deinit takes in a renderable and frees its CPU-side arrays and resets its transform slot, whereas unbuffer_object only frees the GPU-side virtual allocation, leaving the CPU data intact for potential re-buffering later.

*/
deinit :: (renderable: *Skybox_Shader_Renderable, renderer: *Skybox_Shader_Renderer) {
    unbuffer_object(*renderer.psr, renderable.object_index);
    array_free(renderable.indices);
    array_free(renderable.positions);
}


buffer_object :: (
    using renderer : *Skybox_Shader_Renderer,
    renderable : *$T/interface Skybox_Shader_Renderable,
    budgeter: *GL_Budgeter = null,
) -> success: bool {


    object_index, success := buffer_object(renderer,
            renderable.indices,

            renderable.positions,
            budgeter
    );

    if success {
        renderable.object_index = object_index;

    };
    return success;
}


unbuffer_object :: (renderer: *Skybox_Shader_Renderer, renderable: *Skybox_Shader_Renderable) {
    unbuffer_object(*renderer.psr, renderable.object_index);
    renderable.object_index = 0;
}


queue_render :: (using renderer: *Skybox_Shader_Renderer, renderable: Skybox_Shader_Renderable) {
    queue_render(*renderer.psr, renderable.object_index);
}

Skybox_Shader_Vertex_Source :: #string END_Skybox_Shader_Vertex_Source
#version 330 core
// Generated from Jai procedure skybox_vertex_shader.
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
out vec3 passthrough_cubemap_direction;
uniform mat4 world_to_camera;
uniform mat4 camera_to_clip;

void main() {
    vec4 clip = ((camera_to_clip * world_to_camera) * vec4(position.x, position.y, position.z, 1.0));
    gl_Position = vec4(clip.x, clip.y, clip.w, clip.w);
    passthrough_cubemap_direction = position;
}

END_Skybox_Shader_Vertex_Source

Skybox_Shader_Fragment_Source :: #string END_Skybox_Shader_Fragment_Source
#version 330 core
// Generated from Jai procedure skybox_fragment_shader.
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
in vec3 passthrough_cubemap_direction;
layout(location=0) out vec4 gpu_rendering_pipeline_stage_attachment_color;
uniform TextureUnitSamplerCube skybox_cubemap;
uniform float exposure;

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
    vec3 color = max(texture(skybox_cubemap, passthrough_cubemap_direction).xyz, vec3(0.0));
    color = jai_tone_map_aces_to_srgb((color * exposure));
    gpu_rendering_pipeline_stage_attachment_color = vec4(color.x, color.y, color.z, 1.0);
}

END_Skybox_Shader_Fragment_Source
