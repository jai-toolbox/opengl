/*
GL_State mirrors the current context's rendering settings and bindings. Users
may inspect it, but ONLY Better API procedures may write it or mutate native GL
state. Do not issue raw state-changing GL calls: there is no resync API. Object
properties are grouped under their owning resource records (shared_objects or
framebuffer_objects/vertex_array_bindings). GPU-produced contents and completion
results are live queries, not stale copies.

The render thread keeps one record per native context. After making a context
current and loading GL, call gl_use_context_state with its record. Reuse that
record on every switch back. Call gl_release_context_state when retiring it.
Registration reads the context's actual initial state once; subsequent switches
reuse that context's mirror. This pointer is selected on the single render thread;
it is not thread-local and does not activate a native context by itself.
*/

GL_Buffer_Binding_Metadata :: struct {
    binding_target: GLenum;
    buffer: GL_Buffer_Handle;
    object_generation: u64;
}

GL_Buffer_Range_Mode :: enum { UNKNOWN; WHOLE_BUFFER; RANGE; }

GL_Indexed_Buffer_Binding_Metadata :: struct {
    binding_target: GLenum;
    binding_point: GL_Buffer_Binding_Point;
    buffer: GL_Buffer_Handle;
    byte_offset, byte_count: s64;
    object_generation: u64;
    range_mode: GL_Buffer_Range_Mode;
}

GL_Sampler_Binding_State :: struct {
    sampler: GL_Sampler_Handle;
    object_generation: u64;
}

GL_Texture_Binding_Metadata :: struct(Kind: GL_Texture_Binding_Target) {
    texture_unit: GL_Texture_Unit;
    texture: GL_Texture_Handle(Kind);
    object_generation: u64;
}

GL_Texture_Binding_Registries :: struct {
    texture_1d: [..] GL_Texture_Binding_Metadata(.TEXTURE_1D);
    texture_2d: [..] GL_Texture_Binding_Metadata(.TEXTURE_2D);
    texture_3d: [..] GL_Texture_Binding_Metadata(.TEXTURE_3D);
    texture_1d_array: [..] GL_Texture_Binding_Metadata(.TEXTURE_1D_ARRAY);
    texture_2d_array: [..] GL_Texture_Binding_Metadata(.TEXTURE_2D_ARRAY);
    texture_rectangle: [..] GL_Texture_Binding_Metadata(.TEXTURE_RECTANGLE);
    texture_cube_map: [..] GL_Texture_Binding_Metadata(.TEXTURE_CUBE_MAP);
    texture_buffer: [..] GL_Texture_Binding_Metadata(.TEXTURE_BUFFER);
    texture_2d_multisample: [..] GL_Texture_Binding_Metadata(.TEXTURE_2D_MULTISAMPLE);
    texture_2d_multisample_array: [..] GL_Texture_Binding_Metadata(.TEXTURE_2D_MULTISAMPLE_ARRAY);
    texture_cube_map_array: [..] GL_Texture_Binding_Metadata(.TEXTURE_CUBE_MAP_ARRAY);
}

GL_Vertex_Array_Binding_Metadata :: struct {
    vertex_array: GL_Vertex_Array_Handle;
    element_array_buffer: GL_Buffer_Handle;
    attributes: [..] GL_Vertex_Attribute_State;
    attributes_initialized: bool;
    generation: u64;
    element_array_buffer_generation: u64;
}

GL_Integer_State_Metadata :: struct {
    parameter_name: GLenum;
    value: GLint;
}

// Texture kind belongs to the shared object, independently of unit bindings.
GL_Texture_Object_Metadata :: struct(Kind: GL_Texture_Binding_Target) {
    texture: GL_Texture_Handle(Kind);
    generation: u64;
    parameters: GL_Texture_Parameters;
    images: [..]GL_Texture_Image_State;
}

GL_Texture_Object_Registries :: struct {
    texture_1d: [..] GL_Texture_Object_Metadata(.TEXTURE_1D);
    texture_2d: [..] GL_Texture_Object_Metadata(.TEXTURE_2D);
    texture_3d: [..] GL_Texture_Object_Metadata(.TEXTURE_3D);
    texture_1d_array: [..] GL_Texture_Object_Metadata(.TEXTURE_1D_ARRAY);
    texture_2d_array: [..] GL_Texture_Object_Metadata(.TEXTURE_2D_ARRAY);
    texture_rectangle: [..] GL_Texture_Object_Metadata(.TEXTURE_RECTANGLE);
    texture_cube_map: [..] GL_Texture_Object_Metadata(.TEXTURE_CUBE_MAP);
    texture_buffer: [..] GL_Texture_Object_Metadata(.TEXTURE_BUFFER);
    texture_2d_multisample: [..] GL_Texture_Object_Metadata(.TEXTURE_2D_MULTISAMPLE);
    texture_2d_multisample_array: [..] GL_Texture_Object_Metadata(.TEXTURE_2D_MULTISAMPLE_ARRAY);
    texture_cube_map_array: [..] GL_Texture_Object_Metadata(.TEXTURE_CUBE_MAP_ARRAY);
}

GL_Shared_Object_State :: struct {
    identity:u64;
    allocator: Allocator;
    context_count: int;
    next_texture_generation: u64;
    next_resource_generation: u64;
    textures: GL_Texture_Object_Registries;
    buffers: [..]GL_Buffer_Object_State;
    samplers: [..]GL_Sampler_Object_State;
    renderbuffers: [..]GL_Renderbuffer_Object_State;
    shaders: [..]GL_Shader_Object_State;
    programs: [..]GL_Program_Object_State;
    sync_objects: [..]GL_Sync_Object_State;
}

GL_State :: struct {
    active_state_recording:*GL_State_Changes;
    state_recording_suppression:u32;
    // Persistent cache ownership is independent of a caller's temp allocator.
    allocator: Allocator;
    initialized: bool;
    registration_id: u64;
    next_local_resource_generation: u64;
    information: GL_Context_Information;
    limits: GL_Limits;
    depth_test: GL_Depth_Test_State;
    blending: GL_Blending_State;
    rasterization: GL_Rasterization_State;
    scissor: GL_Scissor_State;
    viewport: GL_Viewport_Rectangle;
    maximum_viewport_dimensions: [2]s32;
    color: GL_Color_State;
    draw_outputs: [..]GL_Draw_Output_State;
    seamless_cubemap_sampling: bool;
    stencil: GL_Stencil_Test_State;
    multisampling: GL_Multisampling_State;
    hints: GL_Hints;
    clipping: GL_Clipping_State;
    vertex_processing: GL_Vertex_Processing_State;
    query_targets: [..]GL_Query_Target_State;
    query_objects: [..]GL_Query_Object_State;
    command_phases: GL_Command_Phases;
    proxy_texture_images: [..]GL_Texture_Image_State;
    default_textures: GL_Texture_Object_Registries;
    framebuffer_objects: [..]GL_Framebuffer_Object_State;

    shared_objects: *GL_Shared_Object_State;
    bound_shader_program: GL_Shader_Program_Handle;
    combined_texture_image_unit_count: GLint;
    active_texture_unit: GL_Texture_Unit;
    sampler_bindings: [..] GL_Sampler_Binding_State;

    buffer_bindings: [..] GL_Buffer_Binding_Metadata;
    indexed_buffer_bindings: [..] GL_Indexed_Buffer_Binding_Metadata;
    texture_bindings: GL_Texture_Binding_Registries;

    vertex_array: GL_Vertex_Array_Handle;
    element_array_buffer: GL_Buffer_Handle;
    element_array_buffer_generation: u64;
    vertex_array_bindings: [..] GL_Vertex_Array_Binding_Metadata;

    draw_framebuffer: GL_Framebuffer_Handle;
    read_framebuffer: GL_Framebuffer_Handle;
    renderbuffer: GL_Renderbuffer_Handle;
    renderbuffer_generation: u64;

    integer_pixel_storage_parameters: [..] GL_Integer_State_Metadata;
}

// Read-only, use setters to change the members, this allows us to keep this
// state in sync with opengl.
gl_state: *GL_State;

// Pass share_with when registering another native context in the same share
// group. Switching an already registered context keeps its original group.
gl_use_context_state :: (state: *GL_State, share_with: *GL_State = null, newly_created:bool=false) -> bool {
    if !state.initialized && !gl_current_context_supports_target() {
        gl_state = null;
        log_error("The current OpenGL context does not support the %.% target.", GL_TARGET_MAJOR_VERSION, GL_TARGET_MINOR_VERSION);
        return false;
    }
    if share_with && (!share_with.shared_objects || (state.shared_objects && state.shared_objects != share_with.shared_objects)) {
        log_error("OpenGL context state must match its native share group.");
        return false;
    }
    if state.combined_texture_image_unit_count <= 0 {
        glGetIntegerv(GL_MAX_COMBINED_TEXTURE_IMAGE_UNITS, *state.combined_texture_image_unit_count);
        if state.combined_texture_image_unit_count <= 0 {
            gl_state = null;
            log_error("Could not read the current OpenGL context's texture unit limit.");
            return false;
        }
        active: GLint;
        glGetIntegerv(GL_ACTIVE_TEXTURE, *active);
        state.active_texture_unit = cast(GL_Texture_Unit) (active - GL_TEXTURE0);
    }
    if !state.shared_objects {
        if share_with state.shared_objects = share_with.shared_objects;
        else {state.shared_objects = New(GL_Shared_Object_State);next_shared_state_id+=1;state.shared_objects.identity=next_shared_state_id;state.shared_objects.allocator=context.allocator;}
        state.shared_objects.context_count += 1;
    }
    gl_state = state;
    if !state.initialized {
        state.allocator=context.allocator;
        next_state_registration_id += 1;
        state.registration_id = next_state_registration_id;
        initialize_context_limits(state);
        initialize_render_state(state);
        initialize_core33_state(state);
        initialize_vertex_values(state);
        initialize_query_targets(state);
        initialize_command_phases(newly_created);
        initialize_binding_state(state);
        initialize_proxy_texture_images();
        initialize_default_texture_objects();
        state.initialized = true;
    }
    return true;
}

gl_release_context_state :: (state: *GL_State) {
    recording:=state.active_state_recording;
    while recording {recording.active=false;recording=recording.previous;}
    state.active_state_recording=null;
    if !state.initialized && state.shared_objects==null {
        if gl_state==state gl_state=null;
        state.*=.{};return;
    }
    push_allocator(state.allocator);
    if gl_state == state gl_state = null;
    array_free(state.buffer_bindings);
    array_free(state.sampler_bindings);
    array_free(state.clipping.clip_distances);
    array_free(state.multisampling.mask_words);
    array_free(state.draw_outputs);
    array_free(state.information.extensions);
    array_free(state.limits.compressed_texture_formats);
    array_free(state.vertex_processing.current_attributes);
    array_free(state.query_targets);
    array_free(state.query_objects);
    array_free(state.proxy_texture_images);
    deinit_texture_registry(*state.default_textures.texture_cube_map_array);
    deinit_texture_registry(*state.default_textures.texture_2d_multisample_array);
    deinit_texture_registry(*state.default_textures.texture_2d_multisample);
    deinit_texture_registry(*state.default_textures.texture_buffer);
    deinit_texture_registry(*state.default_textures.texture_cube_map);
    deinit_texture_registry(*state.default_textures.texture_rectangle);
    deinit_texture_registry(*state.default_textures.texture_2d_array);
    deinit_texture_registry(*state.default_textures.texture_1d_array);
    deinit_texture_registry(*state.default_textures.texture_3d);
    deinit_texture_registry(*state.default_textures.texture_2d);
    deinit_texture_registry(*state.default_textures.texture_1d);
    for *object:state.framebuffer_objects {
        array_free(object.draw_buffers);array_free(object.attachments);array_free(object.sample_positions);
    }
    array_free(state.framebuffer_objects);
    array_free(state.indexed_buffer_bindings);
    array_free(state.texture_bindings.texture_1d);
    array_free(state.texture_bindings.texture_2d);
    array_free(state.texture_bindings.texture_3d);
    array_free(state.texture_bindings.texture_1d_array);
    array_free(state.texture_bindings.texture_2d_array);
    array_free(state.texture_bindings.texture_rectangle);
    array_free(state.texture_bindings.texture_cube_map);
    array_free(state.texture_bindings.texture_buffer);
    array_free(state.texture_bindings.texture_2d_multisample);
    array_free(state.texture_bindings.texture_2d_multisample_array);
    array_free(state.texture_bindings.texture_cube_map_array);
    for *binding: state.vertex_array_bindings array_free(binding.attributes);
    array_free(state.vertex_array_bindings);
    array_free(state.integer_pixel_storage_parameters);
    if state.shared_objects {
        state.shared_objects.context_count -= 1;
        if state.shared_objects.context_count == 0 {
            push_allocator(state.shared_objects.allocator);
            array_free(state.shared_objects.sync_objects);
            array_free(state.shared_objects.buffers);
            array_free(state.shared_objects.samplers);
            array_free(state.shared_objects.renderbuffers);
            for *program:state.shared_objects.programs deinit_program_object(program,false);
            array_free(state.shared_objects.programs);
            for shader:state.shared_objects.shaders {
                if shader.source.data free(shader.source.data);
                if shader.information_log.data free(shader.information_log.data);
            }
            array_free(state.shared_objects.shaders);
            deinit_texture_registry(*state.shared_objects.textures.texture_1d);
            deinit_texture_registry(*state.shared_objects.textures.texture_2d);
            deinit_texture_registry(*state.shared_objects.textures.texture_3d);
            deinit_texture_registry(*state.shared_objects.textures.texture_1d_array);
            deinit_texture_registry(*state.shared_objects.textures.texture_2d_array);
            deinit_texture_registry(*state.shared_objects.textures.texture_rectangle);
            deinit_texture_registry(*state.shared_objects.textures.texture_cube_map);
            deinit_texture_registry(*state.shared_objects.textures.texture_buffer);
            deinit_texture_registry(*state.shared_objects.textures.texture_2d_multisample);
            deinit_texture_registry(*state.shared_objects.textures.texture_2d_multisample_array);
            deinit_texture_registry(*state.shared_objects.textures.texture_cube_map_array);
            free(state.shared_objects);
        }
    }
    state.* = .{};
}

gl_track_integer_pixel_storage_parameter :: (
    parameter_name: GLenum,
    value: GLint,
) {
    push_allocator(gl_state.allocator);
    for *parameter: gl_state.integer_pixel_storage_parameters {
        if parameter.parameter_name == parameter_name {
            parameter.value = value;
            return;
        }
    }

    array_add(*gl_state.integer_pixel_storage_parameters, .{
        parameter_name = parameter_name,
        value = value,
    });
}

gl_get_tracked_integer_pixel_storage_parameter :: (
    parameter_name: GLenum,
) -> value: GLint, was_set: bool {
    for parameter: gl_state.integer_pixel_storage_parameters {
        if parameter.parameter_name == parameter_name {
            return parameter.value, true;
        }
    }
    return 0, false;
}

gl_get_integer_state_parameter :: (parameter_name: GLenum, value: *GLint) {
    glGetIntegerv(parameter_name, value);
}

gl_get_boolean_state_parameter :: glGetBooleanv;
gl_get_error :: glGetError;

// Fallback for generic state inspection; ordinary queries are named in drawing.jai.
gl_is_capability_enabled :: glIsEnabled;

gl_get_context_string :: glGetString;

gl_get_float_values_for_state_parameter :: (
    parameter_name: GLenum,
    values: *GLfloat,
) {
    glGetFloatv(parameter_name, values);
}

gl_set_integer_pixel_storage_parameter :: (
    parameter_name: GLenum,
    parameter_value: GLint,
) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_integer_pixel_storage_parameter(recording,parameter_name, parameter_value);}
            recording=recording.previous;
        }
    }

    glPixelStorei(parameter_name, parameter_value);
    for parameter: gl_state.integer_pixel_storage_parameters if parameter.parameter_name == parameter_name {
        actual: GLint;
        glGetIntegerv(parameter_name, *actual);
        gl_track_integer_pixel_storage_parameter(parameter_name, actual);
        return;
    }
}

// Each branch returns a different concrete array type, chosen at compile time.
gl_texture_object_registry :: ($Kind: GL_Texture_Binding_Target, group: *GL_Shared_Object_State) -> *[..] GL_Texture_Object_Metadata(Kind) {
    return texture_registry_for_kind(Kind,*group.textures);
}

#scope_module
texture_registry_for_kind :: ($Kind:GL_Texture_Binding_Target,registries:*GL_Texture_Object_Registries) -> *[..]GL_Texture_Object_Metadata(Kind) {
    #if Kind == .TEXTURE_1D { return *registries.texture_1d; }
    else #if Kind == .TEXTURE_2D { return *registries.texture_2d; }
    else #if Kind == .TEXTURE_3D { return *registries.texture_3d; }
    else #if Kind == .TEXTURE_1D_ARRAY { return *registries.texture_1d_array; }
    else #if Kind == .TEXTURE_2D_ARRAY { return *registries.texture_2d_array; }
    else #if Kind == .TEXTURE_RECTANGLE { return *registries.texture_rectangle; }
    else #if Kind == .TEXTURE_CUBE_MAP { return *registries.texture_cube_map; }
    else #if Kind == .TEXTURE_BUFFER { return *registries.texture_buffer; }
    else #if Kind == .TEXTURE_2D_MULTISAMPLE { return *registries.texture_2d_multisample; }
    else #if Kind == .TEXTURE_2D_MULTISAMPLE_ARRAY { return *registries.texture_2d_multisample_array; }
    else #if Kind == .TEXTURE_CUBE_MAP_ARRAY { return *registries.texture_cube_map_array; }
    else { return null; }
}

#scope_export
gl_texture_binding_registry :: ($Kind: GL_Texture_Binding_Target, state: *GL_State) -> *[..] GL_Texture_Binding_Metadata(Kind) {
    #if Kind == .TEXTURE_1D { return *state.texture_bindings.texture_1d; }
    else #if Kind == .TEXTURE_2D { return *state.texture_bindings.texture_2d; }
    else #if Kind == .TEXTURE_3D { return *state.texture_bindings.texture_3d; }
    else #if Kind == .TEXTURE_1D_ARRAY { return *state.texture_bindings.texture_1d_array; }
    else #if Kind == .TEXTURE_2D_ARRAY { return *state.texture_bindings.texture_2d_array; }
    else #if Kind == .TEXTURE_RECTANGLE { return *state.texture_bindings.texture_rectangle; }
    else #if Kind == .TEXTURE_CUBE_MAP { return *state.texture_bindings.texture_cube_map; }
    else #if Kind == .TEXTURE_BUFFER { return *state.texture_bindings.texture_buffer; }
    else #if Kind == .TEXTURE_2D_MULTISAMPLE { return *state.texture_bindings.texture_2d_multisample; }
    else #if Kind == .TEXTURE_2D_MULTISAMPLE_ARRAY { return *state.texture_bindings.texture_2d_multisample_array; }
    else #if Kind == .TEXTURE_CUBE_MAP_ARRAY { return *state.texture_bindings.texture_cube_map_array; }
    else { return null; }
}

#scope_module

next_state_registration_id: u64;
next_shared_state_id:u64;

// glGetIntegerv may clamp unsigned state such as stencil masks to INT_MAX.
// Read into 64 bits, then preserve the native 32-bit unsigned representation.
read_unsigned_state_parameter :: (name: GLenum) -> u32 {
    value: GLint64;
    glGetInteger64v(name,*value);
    return cast,no_check(u32)value;
}

next_shared_resource_generation :: () -> u64 {
    gl_state.shared_objects.next_resource_generation += 1;
    return gl_state.shared_objects.next_resource_generation;
}

next_local_resource_generation :: () -> u64 {
    gl_state.next_local_resource_generation += 1;
    return gl_state.next_local_resource_generation;
}
