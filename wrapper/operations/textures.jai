// Texture objects own their images, dimensions, formats, mip levels and texture
// parameters. The first binding establishes the texture target.
// In this OpenGL 3.3 wrapper layer, image and parameter procedures act on the
// texture bound to the specified target of the active context texture unit.
// Their changes are stored in that texture object. Choosing a temporary unit
// for setup does not assign a program's sampler uniform or select a draw unit.
// texture_helpers.jai configures objects by handle and restores borrowed bindings.
// See texture_units.jai and terminology.txt for binding and sampling state.

// The kind is compile-time metadata; only the native name is stored. This does
// not prove that the object is still alive or belongs to the current share group.
GL_Texture_Handle :: struct(Kind: GL_Texture_Binding_Target) {
    value: u32;
}

operator == :: (a: GL_Texture_Handle($Kind), b: GL_Texture_Handle(Kind)) -> bool { return a.value == b.value; }
operator != :: (a: GL_Texture_Handle($Kind), b: GL_Texture_Handle(Kind)) -> bool { return a.value != b.value; }

GL_Cubemap_Face :: enum u32 #specified {
    POSITIVE_X :: GL_TEXTURE_CUBE_MAP_POSITIVE_X;
    NEGATIVE_X :: GL_TEXTURE_CUBE_MAP_NEGATIVE_X;
    POSITIVE_Y :: GL_TEXTURE_CUBE_MAP_POSITIVE_Y;
    NEGATIVE_Y :: GL_TEXTURE_CUBE_MAP_NEGATIVE_Y;
    POSITIVE_Z :: GL_TEXTURE_CUBE_MAP_POSITIVE_Z;
    NEGATIVE_Z :: GL_TEXTURE_CUBE_MAP_NEGATIVE_Z;
}

gl_texture_object_exists :: (texture: GL_Texture_Handle($Kind)) -> bool {
    return glIsTexture(cast(GLuint) texture.value);
}

// Targets accepted by glBindTexture. Individual cubemap faces are image targets.
GL_Texture_Binding_Target :: enum u32 #specified {
    TEXTURE_1D                    :: GL_TEXTURE_1D;
    TEXTURE_2D                    :: GL_TEXTURE_2D;
    TEXTURE_3D                    :: GL_TEXTURE_3D;
    TEXTURE_1D_ARRAY              :: GL_TEXTURE_1D_ARRAY;
    TEXTURE_2D_ARRAY              :: GL_TEXTURE_2D_ARRAY;
    TEXTURE_RECTANGLE             :: GL_TEXTURE_RECTANGLE;
    TEXTURE_CUBE_MAP              :: GL_TEXTURE_CUBE_MAP;
    TEXTURE_BUFFER                :: GL_TEXTURE_BUFFER;
    TEXTURE_2D_MULTISAMPLE        :: GL_TEXTURE_2D_MULTISAMPLE;
    TEXTURE_2D_MULTISAMPLE_ARRAY  :: GL_TEXTURE_2D_MULTISAMPLE_ARRAY;
    // Reflection probes use this on OpenGL 4.0 or with ARB_texture_cube_map_array.
    TEXTURE_CUBE_MAP_ARRAY        :: GL_TEXTURE_CUBE_MAP_ARRAY;
}

GL_Texture_Magnification_Filter :: enum u32 #specified {
    NEAREST :: GL_NEAREST;
    LINEAR  :: GL_LINEAR;
}

GL_Texture_Minification_Filter :: enum u32 #specified {
    NEAREST                :: GL_NEAREST;
    LINEAR                 :: GL_LINEAR;
    NEAREST_MIPMAP_NEAREST :: GL_NEAREST_MIPMAP_NEAREST;
    LINEAR_MIPMAP_NEAREST  :: GL_LINEAR_MIPMAP_NEAREST;
    NEAREST_MIPMAP_LINEAR  :: GL_NEAREST_MIPMAP_LINEAR;
    LINEAR_MIPMAP_LINEAR   :: GL_LINEAR_MIPMAP_LINEAR;
}

// Establish the native target before publishing the typed object in its registry.
gl_create_texture :: ($Kind: GL_Texture_Binding_Target) -> GL_Texture_Handle(Kind) {
    if !gl_state || !gl_texture_binding_target_supported(Kind) return .{};
    previous := gl_get_tracked_texture_bound_to_binding_target_of_active_texture_unit(Kind);
    unit := gl_state.active_texture_unit;
    if !gl_texture_binding_can_be_restored(Kind, previous, unit) return .{};
    changes:=gl_start_state_recording();
    defer gl_restore_state_changes(changes);

    if gl_state.active_texture_unit != unit gl_set_active_texture_unit(unit);
    texture: GL_Texture_Handle(Kind);
    glGenTextures(1, *texture.value);
    if texture.value == 0 return .{};
    record_native_texture_binding_mutation(Kind);
    glBindTexture(cast(GLenum) Kind, texture.value);
    if !native_texture_binding_matches(texture) || !gl_texture_object_exists(texture) {
        glDeleteTextures(1, *texture.value);
        return .{};
    }
    gl_register_texture_object(texture);
    gl_track_texture_binding_of_active_texture_unit(Kind, texture);
    capture_typed_texture_parameters(Kind);
    return texture;
}

gl_create_textures :: ($Kind: GL_Texture_Binding_Target, textures: [] GL_Texture_Handle(Kind)) {
    for *texture: textures texture.* = gl_create_texture(Kind);
}

gl_delete_texture :: (texture: GL_Texture_Handle($Kind)) {
    if gl_texture_object_generation(texture) == 0 return;
    glDeleteTextures(1, *texture.value);
    gl_forget_texture_object(texture);
    bindings := gl_texture_binding_registry(Kind, gl_state);
    for *binding: bindings.* if binding.texture == texture {binding.texture= .{};binding.object_generation=0;}
    capture_framebuffer_object(gl_state.draw_framebuffer,true);
    if gl_state.read_framebuffer!=gl_state.draw_framebuffer capture_framebuffer_object(gl_state.read_framebuffer,true);
}

gl_delete_textures :: (textures: [] GL_Texture_Handle($Kind)) {
    for texture: textures gl_delete_texture(texture);
}

// Kind is already known from the type. The boolean reports registration/lifetime.
gl_get_texture_binding_target :: (texture: GL_Texture_Handle($Kind)) -> (GL_Texture_Binding_Target, bool) {
    return Kind, gl_texture_object_generation(texture) != 0;
}

gl_forget_texture_object :: (texture: GL_Texture_Handle($Kind)) {
    objects := gl_texture_object_registry(Kind, gl_state.shared_objects);
    for object, i: objects.* if object.texture == texture {
        array_free(objects.*[i].images);
        array_ordered_remove_by_index(objects, i);
        return;
    }
}

gl_register_texture_object :: (texture: GL_Texture_Handle($Kind)) {
    push_allocator(gl_state.shared_objects.allocator);
    gl_forget_texture_object(texture);
    group := gl_state.shared_objects;
    group.next_texture_generation += 1;
    objects := gl_texture_object_registry(Kind, group);
    array_add(objects, .{texture = texture, generation = group.next_texture_generation});
}

gl_texture_object_generation :: (texture: GL_Texture_Handle($Kind)) -> u64 {
    if texture.value == 0 || !gl_state || !gl_state.shared_objects return 0;
    objects := gl_texture_object_registry(Kind, gl_state.shared_objects);
    if !objects return 0;
    for object: objects.* if object.texture == texture return object.generation;
    return 0;
}

// Native names share one GL namespace. This typed predicate detects a reused
// name in another collection; it does not convert handles or discover a kind.
gl_texture_name_is_registered_with_another_kind :: (texture: GL_Texture_Handle($Kind)) -> bool {
    #if Kind != .TEXTURE_1D for object: gl_state.shared_objects.textures.texture_1d
        if object.texture.value == texture.value return true;
    #if Kind != .TEXTURE_2D for object: gl_state.shared_objects.textures.texture_2d
        if object.texture.value == texture.value return true;
    #if Kind != .TEXTURE_3D for object: gl_state.shared_objects.textures.texture_3d
        if object.texture.value == texture.value return true;
    #if Kind != .TEXTURE_1D_ARRAY for object: gl_state.shared_objects.textures.texture_1d_array
        if object.texture.value == texture.value return true;
    #if Kind != .TEXTURE_2D_ARRAY for object: gl_state.shared_objects.textures.texture_2d_array
        if object.texture.value == texture.value return true;
    #if Kind != .TEXTURE_RECTANGLE for object: gl_state.shared_objects.textures.texture_rectangle
        if object.texture.value == texture.value return true;
    #if Kind != .TEXTURE_CUBE_MAP for object: gl_state.shared_objects.textures.texture_cube_map
        if object.texture.value == texture.value return true;
    #if Kind != .TEXTURE_BUFFER for object: gl_state.shared_objects.textures.texture_buffer
        if object.texture.value == texture.value return true;
    #if Kind != .TEXTURE_2D_MULTISAMPLE for object: gl_state.shared_objects.textures.texture_2d_multisample
        if object.texture.value == texture.value return true;
    #if Kind != .TEXTURE_2D_MULTISAMPLE_ARRAY for object: gl_state.shared_objects.textures.texture_2d_multisample_array
        if object.texture.value == texture.value return true;
    #if Kind != .TEXTURE_CUBE_MAP_ARRAY for object: gl_state.shared_objects.textures.texture_cube_map_array
        if object.texture.value == texture.value return true;
    return false;
}

// A foreign native name is untyped only at this explicit import boundary.
// Validate the supplied kind by binding, retaining all other kinds' registries.
gl_register_external_texture :: ($Kind: GL_Texture_Binding_Target, native_name: u32) -> (GL_Texture_Handle(Kind), bool) {
    if !gl_state || native_name == 0 || !gl_texture_binding_target_supported(Kind) return .{}, false;
    texture := GL_Texture_Handle(Kind).{native_name};
    if !gl_texture_object_exists(texture) return .{}, false;
    if gl_texture_object_generation(texture) != 0 return texture, true;
    if gl_texture_name_is_registered_with_another_kind(texture) return .{}, false;
    previous := gl_get_tracked_texture_bound_to_binding_target_of_active_texture_unit(Kind);
    unit := gl_state.active_texture_unit;
    if !gl_texture_binding_can_be_restored(Kind, previous, unit) return .{}, false;
    changes:=gl_start_state_recording();
    defer gl_restore_state_changes(changes);

    if gl_state.active_texture_unit != unit gl_set_active_texture_unit(unit);
    record_native_texture_binding_mutation(Kind);
    glBindTexture(cast(GLenum) Kind, texture.value);
    ok := native_texture_binding_matches(texture);
    if ok {
        gl_register_texture_object(texture);
        gl_track_texture_binding_of_active_texture_unit(Kind, texture);
        capture_typed_texture_parameters(Kind);
        capture_all_texture_images(Kind);
    }
    if !ok return .{}, false;
    return texture, true;
}

GL_Texture_Wrap_Mode :: enum u32 #specified {
    CLAMP_TO_EDGE   :: GL_CLAMP_TO_EDGE;
    CLAMP_TO_BORDER :: GL_CLAMP_TO_BORDER;
    MIRRORED_REPEAT :: GL_MIRRORED_REPEAT;
    REPEAT          :: GL_REPEAT;
}

GL_Texture_Coordinate_Axis :: enum u32 #specified {
    S :: GL_TEXTURE_WRAP_S;
    T :: GL_TEXTURE_WRAP_T;
    R :: GL_TEXTURE_WRAP_R;
}

gl_set_wrap_mode_for_texture_bound_to_binding_target_of_active_texture_unit :: (target: GL_Texture_Binding_Target, axis: GL_Texture_Coordinate_Axis, mode: GL_Texture_Wrap_Mode) {
    glTexParameteri(cast(GLenum) target, cast(GLenum) axis, cast(GLint) mode);
    capture_texture_parameters(cast(GLenum) target);
}

gl_get_wrap_mode_for_texture_bound_to_binding_target_of_active_texture_unit :: (target: GL_Texture_Binding_Target, axis: GL_Texture_Coordinate_Axis) -> GL_Texture_Wrap_Mode {
    mode: GLint;
    glGetTexParameteriv(cast(GLenum) target, cast(GLenum) axis, *mode);
    return cast(GL_Texture_Wrap_Mode) mode;
}

gl_define_texture_2d_image_for_active_texture_unit :: (
    target: GLenum, level: GLint, internal_format: GL_Texture_Internal_Format,
    width: GLsizei, height: GLsizei, border: GLint, pixel_format: GL_Pixel_Format,
    pixel_data_type: GL_Pixel_Data_Type, pixels: *void,
) {
    glTexImage2D(target, level, cast(GLint) internal_format, width, height, border,
        cast(GLenum) pixel_format, cast(GLenum) pixel_data_type, pixels);
    capture_texture_image(target, level);
}

gl_define_buffer_texture_for_active_texture_unit :: (target: GLenum, format: GL_Texture_Internal_Format, buffer: GL_Buffer_Handle) {
    glTexBuffer(target, cast(GLenum) format, cast(GLuint) buffer);
    capture_texture_image(target, 0);
}

gl_get_minification_filter_for_texture_bound_to_binding_target_of_active_texture_unit :: (binding_target: GL_Texture_Binding_Target) -> GL_Texture_Minification_Filter {
    value: GLint;
    glGetTexParameteriv(cast(GLenum) binding_target, GL_TEXTURE_MIN_FILTER, *value);
    return cast(GL_Texture_Minification_Filter) value;
}

gl_set_minification_filter_for_texture_bound_to_binding_target_of_active_texture_unit :: (binding_target: GL_Texture_Binding_Target, filter: GL_Texture_Minification_Filter) {
    glTexParameteri(cast(GLenum) binding_target, GL_TEXTURE_MIN_FILTER, cast(GLint) filter);
    capture_texture_parameters(cast(GLenum) binding_target);
}

gl_get_magnification_filter_for_texture_bound_to_binding_target_of_active_texture_unit :: (binding_target: GL_Texture_Binding_Target) -> GL_Texture_Magnification_Filter {
    value: GLint;
    glGetTexParameteriv(cast(GLenum) binding_target, GL_TEXTURE_MAG_FILTER, *value);
    return cast(GL_Texture_Magnification_Filter) value;
}

gl_set_magnification_filter_for_texture_bound_to_binding_target_of_active_texture_unit :: (binding_target: GL_Texture_Binding_Target, filter: GL_Texture_Magnification_Filter) {
    glTexParameteri(cast(GLenum) binding_target, GL_TEXTURE_MAG_FILTER, cast(GLint) filter);
    capture_texture_parameters(cast(GLenum) binding_target);
}

gl_set_integer_parameter_for_texture_bound_to_binding_target_of_active_texture_unit :: (binding_target: GL_Texture_Binding_Target, parameter_name: GLenum, value: GLint) {
    glTexParameteri(cast(GLenum) binding_target, parameter_name, value);
    capture_texture_parameters(cast(GLenum) binding_target);
}

gl_get_integer_parameter_for_texture_bound_to_binding_target_of_active_texture_unit :: (
    texture_binding_target: GL_Texture_Binding_Target, parameter_name: GLenum, values: *GLint,
) {
    glGetTexParameteriv(cast(GLenum) texture_binding_target, parameter_name, values);
}

gl_get_float_parameters_for_texture_bound_to_binding_target_of_active_texture_unit :: (
    texture_binding_target: GL_Texture_Binding_Target, parameter_name: GLenum, values: *GLfloat,
) {
    glGetTexParameterfv(cast(GLenum) texture_binding_target, parameter_name, values);
}

gl_get_integer_parameter_for_texture_level_bound_to_binding_target_of_active_texture_unit :: (
    binding_target: GLenum,
    mipmap_level: GLint,
    parameter_name: GLenum,
    parameter_value: *GLint,
) {
    glGetTexLevelParameteriv(
        binding_target,
        mipmap_level,
        parameter_name,
        parameter_value,
    );
}

// GPU contents are live readbacks rather than entries in the context mirror.
gl_read_image_from_texture_bound_to_binding_target_of_active_texture_unit :: (
    target:GLenum, level:GLint, format:GLenum, pixel_type:GLenum, pixels:*void,
) {
    glGetTexImage(target,level,format,pixel_type,pixels);
}

gl_read_compressed_image_from_texture_bound_to_binding_target_of_active_texture_unit :: (
    target:GLenum, level:GLint, pixels:*void,
) {
    glGetCompressedTexImage(target,level,pixels);
}

// Texture contents change, while image allocation and context bindings do not.
gl_copy_texture_image_region :: (
    source:GL_Texture_Handle($Source), source_level:GLint, sx:GLint, sy:GLint, sz:GLint,
    destination:GL_Texture_Handle($Destination), destination_level:GLint, dx:GLint, dy:GLint, dz:GLint,
    width:GLsizei, height:GLsizei, depth:GLsizei,
) -> bool {
    if gl_texture_object_generation(source)==0 || gl_texture_object_generation(destination)==0 return false;
    glCopyImageSubData(source.value,cast(GLenum)Source,source_level,sx,sy,sz,
        destination.value,cast(GLenum)Destination,destination_level,dx,dy,dz,width,height,depth);
    return true;
}

gl_define_1d_image_for_texture_bound_to_binding_target_of_active_texture_unit :: (
    binding_target: GLenum,
    mipmap_level: GLint,
    internal_format: GL_Texture_Internal_Format,
    width: GLsizei,
    border: GLint, // legacy texture border; modern OpenGL requires zero.
    pixel_format: GL_Pixel_Format,
    pixel_data_type: GL_Pixel_Data_Type,
    pixels: *void,
) {
    glTexImage1D(
        binding_target,
        mipmap_level,
        cast(GLint) internal_format,
        width,
        border,
        cast(GLenum) pixel_format,
        cast(GLenum) pixel_data_type,
        pixels,
    );
    capture_texture_image(binding_target, mipmap_level);
}

gl_define_3d_image_for_texture_bound_to_binding_target_of_active_texture_unit :: (
    binding_target: GLenum,
    mipmap_level: GLint,
    internal_format: GL_Texture_Internal_Format,
    width: GLsizei,
    height: GLsizei,
    depth: GLsizei,
    border: GLint, // legacy texture border; modern OpenGL requires zero.
    pixel_format: GL_Pixel_Format,
    pixel_data_type: GL_Pixel_Data_Type,
    pixels: *void,
) {
    glTexImage3D(
        binding_target,
        mipmap_level,
        cast(GLint) internal_format,
        width,
        height,
        depth,
        border,
        cast(GLenum) pixel_format,
        cast(GLenum) pixel_data_type,
        pixels,
    );
    capture_texture_image(binding_target, mipmap_level);
}

gl_update_3d_subimage_of_texture_bound_to_binding_target_of_active_texture_unit :: (
    binding_target: GLenum,
    mipmap_level: GLint,
    x_offset: GLint,
    y_offset: GLint,
    z_offset: GLint,
    width: GLsizei,
    height: GLsizei,
    depth: GLsizei,
    pixel_format: GL_Pixel_Format,
    pixel_data_type: GL_Pixel_Data_Type,
    pixels: *void,
) {
    glTexSubImage3D(
        binding_target,
        mipmap_level,
        x_offset,
        y_offset,
        z_offset,
        width,
        height,
        depth,
        cast(GLenum) pixel_format,
        cast(GLenum) pixel_data_type,
        pixels,
    );
}

// data must already be encoded in compression_format; this uploads the encoded blocks.
gl_update_compressed_3d_subimage_of_texture_bound_to_binding_target_of_active_texture_unit :: (
    binding_target: GLenum,
    mipmap_level: GLint,
    x_offset: GLint,
    y_offset: GLint,
    z_offset: GLint,
    width: GLsizei,
    height: GLsizei,
    depth: GLsizei,
    compression_format: GLenum,
    compressed_byte_count: GLsizei,
    compressed_pixels: *void,
) {
    glCompressedTexSubImage3D(binding_target, mipmap_level, x_offset, y_offset, z_offset,
        width, height, depth, compression_format, compressed_byte_count, compressed_pixels);
}

gl_update_2d_subimage_of_texture_bound_to_binding_target_of_active_texture_unit :: (
    binding_target: GLenum, mipmap_level: GLint, x_offset: GLint, y_offset: GLint,
    width: GLsizei, height: GLsizei, pixel_format: GL_Pixel_Format, pixel_data_type: GL_Pixel_Data_Type, pixels: *void,
) {
    glTexSubImage2D(binding_target,mipmap_level,x_offset,y_offset,width,height,cast(GLenum) pixel_format,cast(GLenum) pixel_data_type,pixels);
}

gl_set_float_parameter_for_texture_bound_to_binding_target_of_active_texture_unit :: (
    binding_target: GLenum,
    parameter_name: GLenum,
    parameter_value: GLfloat,
) {
    glTexParameterf(binding_target, parameter_name, parameter_value);
    capture_texture_parameters(binding_target);
}

gl_set_float_vector_parameter_for_texture_bound_to_binding_target_of_active_texture_unit :: (
    binding_target: GL_Texture_Binding_Target,
    parameter_name: GLenum,
    parameter_values: *GLfloat,
) {
    glTexParameterfv(cast(GLenum) binding_target, parameter_name, parameter_values);
    capture_texture_parameters(cast(GLenum) binding_target);
}

gl_generate_mipmap_levels_for_texture_bound_to_binding_target_of_active_texture_unit :: (
    binding_target: GLenum,
) {
    glGenerateMipmap(binding_target);
    capture_generated_mipmap_images(binding_target);
}
