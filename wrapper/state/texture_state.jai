// Resource-owned texture configuration. Image bytes remain GPU data and use
// explicit readback; this cache stores image definitions and sampling settings.
GL_Texture_Parameters :: struct {
    sampling_applicable: bool;
    sampling: GL_Sampling_Parameters;
    base_level, maximum_level: s32;
    swizzle: [4]GLenum;
}

GL_Texture_Image_State :: struct {
    image_target: GLenum;
    level: s32;
    width, height, depth: s32;
    internal_format: GL_Texture_Internal_Format;
    red_bits, green_bits, blue_bits, alpha_bits, depth_bits, stencil_bits, shared_bits: s32;
    red_type, green_type, blue_type, alpha_type, depth_type: GLenum;
    compressed: bool;
    compressed_bytes: s32;
    samples: s32;
    fixed_sample_locations: bool;
    buffer_data_store: GL_Buffer_Handle;
}

gl_define_multisample_texture_2d_image_for_active_texture_unit :: (
    target: GLenum, samples: GLsizei, internal_format: GL_Texture_Internal_Format,
    width: GLsizei, height: GLsizei, fixed_sample_locations: bool,
) {
    glTexImage2DMultisample(target, samples, cast(GLenum) internal_format, width, height, fixed_sample_locations);
    capture_texture_image(target, 0);
}

gl_define_multisample_texture_3d_image_for_active_texture_unit :: (
    target: GLenum, samples: GLsizei, internal_format: GL_Texture_Internal_Format,
    width: GLsizei, height: GLsizei, depth: GLsizei, fixed_sample_locations: bool,
) {
    glTexImage3DMultisample(target, samples, cast(GLenum) internal_format, width, height, depth, fixed_sample_locations);
    capture_texture_image(target, 0);
}

gl_define_compressed_texture_1d_image_for_active_texture_unit :: (
    target:GLenum,level:s32,format:GL_Texture_Internal_Format,width:GLsizei,byte_count:GLsizei,data:*void,
) {
    glCompressedTexImage1D(target,level,cast(GLenum)format,width,0,byte_count,data);
    capture_texture_image(target,level);
}

gl_define_compressed_texture_2d_image_for_active_texture_unit :: (
    target:GLenum,level:s32,format:GL_Texture_Internal_Format,width:GLsizei,height:GLsizei,byte_count:GLsizei,data:*void,
) {
    glCompressedTexImage2D(target,level,cast(GLenum)format,width,height,0,byte_count,data);
    capture_texture_image(target,level);
}

gl_define_compressed_texture_3d_image_for_active_texture_unit :: (
    target:GLenum,level:s32,format:GL_Texture_Internal_Format,width:GLsizei,height:GLsizei,depth:GLsizei,byte_count:GLsizei,data:*void,
) {
    glCompressedTexImage3D(target,level,cast(GLenum)format,width,height,depth,0,byte_count,data);
    capture_texture_image(target,level);
}

gl_copy_framebuffer_to_texture_1d_image_for_active_texture_unit :: (
    target:GLenum,level:s32,format:GL_Texture_Internal_Format,x:s32,y:s32,width:GLsizei,
) {
    glCopyTexImage1D(target,level,cast(GLenum)format,x,y,width,0);
    capture_texture_image(target,level);
}

gl_copy_framebuffer_to_texture_2d_image_for_active_texture_unit :: (
    target:GLenum,level:s32,format:GL_Texture_Internal_Format,x:s32,y:s32,width:GLsizei,height:GLsizei,
) {
    glCopyTexImage2D(target,level,cast(GLenum)format,x,y,width,height,0);
    capture_texture_image(target,level);
}

gl_set_integer_vector_parameters_for_texture_bound_to_binding_target_of_active_texture_unit :: (
    target: GL_Texture_Binding_Target, parameter_name: GLenum, values: *s32,
) {
    glTexParameterIiv(cast(GLenum) target, parameter_name, values);
    capture_texture_parameters(cast(GLenum) target);
}

gl_set_unsigned_vector_parameters_for_texture_bound_to_binding_target_of_active_texture_unit :: (
    target: GL_Texture_Binding_Target, parameter_name: GLenum, values: *u32,
) {
    glTexParameterIuiv(cast(GLenum) target, parameter_name, values);
    capture_texture_parameters(cast(GLenum) target);
}

#scope_module

capture_texture_parameters :: (target: GLenum) {
    if target == {
        case GL_TEXTURE_1D; capture_typed_texture_parameters(.TEXTURE_1D);
        case GL_TEXTURE_2D; capture_typed_texture_parameters(.TEXTURE_2D);
        case GL_TEXTURE_3D; capture_typed_texture_parameters(.TEXTURE_3D);
        case GL_TEXTURE_1D_ARRAY; capture_typed_texture_parameters(.TEXTURE_1D_ARRAY);
        case GL_TEXTURE_2D_ARRAY; capture_typed_texture_parameters(.TEXTURE_2D_ARRAY);
        case GL_TEXTURE_RECTANGLE; capture_typed_texture_parameters(.TEXTURE_RECTANGLE);
        case GL_TEXTURE_CUBE_MAP; capture_typed_texture_parameters(.TEXTURE_CUBE_MAP);
        case GL_TEXTURE_BUFFER; capture_typed_texture_parameters(.TEXTURE_BUFFER);
        case GL_TEXTURE_2D_MULTISAMPLE; capture_typed_texture_parameters(.TEXTURE_2D_MULTISAMPLE);
        case GL_TEXTURE_2D_MULTISAMPLE_ARRAY; capture_typed_texture_parameters(.TEXTURE_2D_MULTISAMPLE_ARRAY);
        case GL_TEXTURE_CUBE_MAP_ARRAY; capture_typed_texture_parameters(.TEXTURE_CUBE_MAP_ARRAY);
    }
}

capture_typed_texture_parameters :: ($Kind: GL_Texture_Binding_Target) {
    texture := gl_get_tracked_texture_bound_to_binding_target_of_active_texture_unit(Kind);
    for *object: texture_configuration_registry(Kind,texture).* if object.texture==texture {
        #if Kind == .TEXTURE_BUFFER || Kind == .TEXTURE_2D_MULTISAMPLE || Kind == .TEXTURE_2D_MULTISAMPLE_ARRAY {
            object.parameters.sampling_applicable=false;
        } else {
            object.parameters.sampling_applicable=true;
            target :: cast(GLenum) Kind;
            p := *object.parameters.sampling;
            glGetTexParameteriv(target, GL_TEXTURE_MIN_FILTER, cast(*GLint) *p.minification_filter);
            glGetTexParameteriv(target, GL_TEXTURE_MAG_FILTER, cast(*GLint) *p.magnification_filter);
            glGetTexParameteriv(target, GL_TEXTURE_WRAP_S, cast(*GLint) *p.wrap_s);
            glGetTexParameteriv(target, GL_TEXTURE_WRAP_T, cast(*GLint) *p.wrap_t);
            glGetTexParameteriv(target, GL_TEXTURE_WRAP_R, cast(*GLint) *p.wrap_r);
            glGetTexParameteriv(target, GL_TEXTURE_COMPARE_MODE, cast(*GLint) *p.compare_mode);
            glGetTexParameteriv(target, GL_TEXTURE_COMPARE_FUNC, cast(*GLint) *p.compare_function);
            glGetTexParameterfv(target, GL_TEXTURE_MIN_LOD, *p.minimum_lod);
            glGetTexParameterfv(target, GL_TEXTURE_MAX_LOD, *p.maximum_lod);
            glGetTexParameterfv(target, GL_TEXTURE_LOD_BIAS, *p.lod_bias);
            glGetTexParameterfv(target, GL_TEXTURE_BORDER_COLOR, *p.border_color.x);
            glGetTexParameterIiv(target, GL_TEXTURE_BORDER_COLOR, p.integer_border_color.data);
            glGetTexParameterIuiv(target, GL_TEXTURE_BORDER_COLOR, p.unsigned_border_color.data);
            glGetTexParameteriv(target, GL_TEXTURE_BASE_LEVEL, *object.parameters.base_level);
            glGetTexParameteriv(target, GL_TEXTURE_MAX_LEVEL, *object.parameters.maximum_level);
            glGetTexParameteriv(target, GL_TEXTURE_SWIZZLE_RGBA, cast(*GLint) object.parameters.swizzle.data);
        }
        return;
    }
}

capture_texture_image :: (target: GLenum, level: s32) {
    if level < 0 || level > maximum_texture_level(target) return;
    if target == {
        case GL_TEXTURE_1D; capture_typed_texture_image(.TEXTURE_1D,target,level);
        case GL_TEXTURE_2D; capture_typed_texture_image(.TEXTURE_2D,target,level);
        case GL_TEXTURE_3D; capture_typed_texture_image(.TEXTURE_3D,target,level);
        case GL_TEXTURE_1D_ARRAY; capture_typed_texture_image(.TEXTURE_1D_ARRAY,target,level);
        case GL_TEXTURE_2D_ARRAY; capture_typed_texture_image(.TEXTURE_2D_ARRAY,target,level);
        case GL_TEXTURE_RECTANGLE; capture_typed_texture_image(.TEXTURE_RECTANGLE,target,level);
        case GL_TEXTURE_BUFFER; capture_typed_texture_image(.TEXTURE_BUFFER,target,level);
        case GL_TEXTURE_2D_MULTISAMPLE; capture_typed_texture_image(.TEXTURE_2D_MULTISAMPLE,target,level);
        case GL_TEXTURE_2D_MULTISAMPLE_ARRAY; capture_typed_texture_image(.TEXTURE_2D_MULTISAMPLE_ARRAY,target,level);
        case GL_TEXTURE_CUBE_MAP_ARRAY; capture_typed_texture_image(.TEXTURE_CUBE_MAP_ARRAY,target,level);
        case GL_TEXTURE_CUBE_MAP_POSITIVE_X; capture_typed_texture_image(.TEXTURE_CUBE_MAP,target,level);
        case GL_TEXTURE_CUBE_MAP_NEGATIVE_X; capture_typed_texture_image(.TEXTURE_CUBE_MAP,target,level);
        case GL_TEXTURE_CUBE_MAP_POSITIVE_Y; capture_typed_texture_image(.TEXTURE_CUBE_MAP,target,level);
        case GL_TEXTURE_CUBE_MAP_NEGATIVE_Y; capture_typed_texture_image(.TEXTURE_CUBE_MAP,target,level);
        case GL_TEXTURE_CUBE_MAP_POSITIVE_Z; capture_typed_texture_image(.TEXTURE_CUBE_MAP,target,level);
        case GL_TEXTURE_CUBE_MAP_NEGATIVE_Z; capture_typed_texture_image(.TEXTURE_CUBE_MAP,target,level);
        case GL_PROXY_TEXTURE_1D; capture_proxy_texture_image(target,level);
        case GL_PROXY_TEXTURE_2D; capture_proxy_texture_image(target,level);
        case GL_PROXY_TEXTURE_3D; capture_proxy_texture_image(target,level);
        case GL_PROXY_TEXTURE_1D_ARRAY; capture_proxy_texture_image(target,level);
        case GL_PROXY_TEXTURE_2D_ARRAY; capture_proxy_texture_image(target,level);
        case GL_PROXY_TEXTURE_RECTANGLE; capture_proxy_texture_image(target,level);
        case GL_PROXY_TEXTURE_CUBE_MAP; capture_proxy_texture_image(target,level);
        case GL_PROXY_TEXTURE_2D_MULTISAMPLE; capture_proxy_texture_image(target,level);
        case GL_PROXY_TEXTURE_2D_MULTISAMPLE_ARRAY; capture_proxy_texture_image(target,level);
    }
}

capture_typed_texture_image :: ($Kind: GL_Texture_Binding_Target, image_target: GLenum, level: s32) {
    push_allocator(ifx gl_get_tracked_texture_bound_to_binding_target_of_active_texture_unit(Kind).value==0 then gl_state.allocator else gl_state.shared_objects.allocator);
    texture := gl_get_tracked_texture_bound_to_binding_target_of_active_texture_unit(Kind);
    for *object: texture_configuration_registry(Kind,texture).* if object.texture==texture {
        entry := GL_Texture_Image_State.{image_target=image_target,level=level};
        read_texture_image(*entry);
        for *image:object.images if image.image_target==image_target && image.level==level { image.*=entry;capture_framebuffers_referencing_texture(texture);return; }
        array_add(*object.images,entry);
        capture_framebuffers_referencing_texture(texture);
        return;
    }
}

capture_proxy_texture_image :: (target: GLenum, level: s32) {
    push_allocator(gl_state.allocator);
    entry := GL_Texture_Image_State.{image_target=target,level=level};
    read_texture_image(*entry);
    for *image:gl_state.proxy_texture_images if image.image_target==target && image.level==level { image.*=entry;return; }
    array_add(*gl_state.proxy_texture_images,entry);
}

read_texture_image :: (image: *GL_Texture_Image_State) {
    target:=image.image_target;level:=image.level;
    glGetTexLevelParameteriv(target,level,GL_TEXTURE_WIDTH,*image.width);
    if target != GL_TEXTURE_BUFFER {
        glGetTexLevelParameteriv(target,level,GL_TEXTURE_HEIGHT,*image.height);
        glGetTexLevelParameteriv(target,level,GL_TEXTURE_DEPTH,*image.depth);
    }
    glGetTexLevelParameteriv(target,level,GL_TEXTURE_INTERNAL_FORMAT,cast(*GLint) *image.internal_format);
    glGetTexLevelParameteriv(target,level,GL_TEXTURE_RED_SIZE,cast(*GLint) *image.red_bits);
    glGetTexLevelParameteriv(target,level,GL_TEXTURE_GREEN_SIZE,cast(*GLint) *image.green_bits);
    glGetTexLevelParameteriv(target,level,GL_TEXTURE_BLUE_SIZE,cast(*GLint) *image.blue_bits);
    glGetTexLevelParameteriv(target,level,GL_TEXTURE_ALPHA_SIZE,cast(*GLint) *image.alpha_bits);
    glGetTexLevelParameteriv(target,level,GL_TEXTURE_DEPTH_SIZE,cast(*GLint) *image.depth_bits);
    glGetTexLevelParameteriv(target,level,GL_TEXTURE_STENCIL_SIZE,cast(*GLint) *image.stencil_bits);
    glGetTexLevelParameteriv(target,level,GL_TEXTURE_SHARED_SIZE,cast(*GLint) *image.shared_bits);
    glGetTexLevelParameteriv(target,level,GL_TEXTURE_RED_TYPE,cast(*GLint) *image.red_type);
    glGetTexLevelParameteriv(target,level,GL_TEXTURE_GREEN_TYPE,cast(*GLint) *image.green_type);
    glGetTexLevelParameteriv(target,level,GL_TEXTURE_BLUE_TYPE,cast(*GLint) *image.blue_type);
    glGetTexLevelParameteriv(target,level,GL_TEXTURE_ALPHA_TYPE,cast(*GLint) *image.alpha_type);
    glGetTexLevelParameteriv(target,level,GL_TEXTURE_DEPTH_TYPE,cast(*GLint) *image.depth_type);
    value:GLint;
    glGetTexLevelParameteriv(target,level,GL_TEXTURE_COMPRESSED,*value);image.compressed=value!=0;
    if image.compressed glGetTexLevelParameteriv(target,level,GL_TEXTURE_COMPRESSED_IMAGE_SIZE,*image.compressed_bytes);
    if target==GL_TEXTURE_BUFFER glGetTexLevelParameteriv(target,level,GL_TEXTURE_BUFFER_DATA_STORE_BINDING,cast(*GLint) *image.buffer_data_store);
    if target==GL_TEXTURE_2D_MULTISAMPLE || target==GL_TEXTURE_2D_MULTISAMPLE_ARRAY ||
       target==GL_PROXY_TEXTURE_2D_MULTISAMPLE || target==GL_PROXY_TEXTURE_2D_MULTISAMPLE_ARRAY {
        glGetTexLevelParameteriv(target,level,GL_TEXTURE_SAMPLES,*image.samples);
        glGetTexLevelParameteriv(target,level,GL_TEXTURE_FIXED_SAMPLE_LOCATIONS,*value);image.fixed_sample_locations=value!=0;
    }
}

deinit_texture_registry :: (objects: *[..]GL_Texture_Object_Metadata($Kind)) {
    for *object:objects.* array_free(object.images);
    array_free(objects.*);
}

maximum_texture_level :: (target: GLenum) -> s32 {
    if target==GL_TEXTURE_RECTANGLE || target==GL_PROXY_TEXTURE_RECTANGLE || target==GL_TEXTURE_BUFFER ||
       target==GL_TEXTURE_2D_MULTISAMPLE || target==GL_TEXTURE_2D_MULTISAMPLE_ARRAY ||
       target==GL_PROXY_TEXTURE_2D_MULTISAMPLE || target==GL_PROXY_TEXTURE_2D_MULTISAMPLE_ARRAY return 0;
    maximum := gl_state.limits.max_texture_size;
    if target==GL_TEXTURE_3D || target==GL_PROXY_TEXTURE_3D maximum=gl_state.limits.max_3d_texture_size;
    else if (target>=GL_TEXTURE_CUBE_MAP_POSITIVE_X && target<=GL_TEXTURE_CUBE_MAP_NEGATIVE_Z) || target==GL_TEXTURE_CUBE_MAP || target==GL_PROXY_TEXTURE_CUBE_MAP
        maximum=gl_state.limits.max_cube_map_texture_size;
    level:s32;
    while maximum>1 {maximum/=2;level+=1;}
    return level;
}

capture_all_texture_images :: ($Kind: GL_Texture_Binding_Target) {
    maximum := maximum_texture_level(cast(GLenum) Kind);
    for level:0..maximum {
        #if Kind==.TEXTURE_CUBE_MAP {
            for face:0..5 capture_typed_texture_image(Kind,GL_TEXTURE_CUBE_MAP_POSITIVE_X+cast(u32)face,cast(s32)level);
        } else capture_typed_texture_image(Kind,cast(GLenum) Kind,cast(s32)level);
    }
}

capture_generated_mipmap_images :: (target: GLenum) {
    if target==GL_TEXTURE_1D capture_all_texture_images(.TEXTURE_1D);
    else if target==GL_TEXTURE_2D capture_all_texture_images(.TEXTURE_2D);
    else if target==GL_TEXTURE_3D capture_all_texture_images(.TEXTURE_3D);
    else if target==GL_TEXTURE_1D_ARRAY capture_all_texture_images(.TEXTURE_1D_ARRAY);
    else if target==GL_TEXTURE_2D_ARRAY capture_all_texture_images(.TEXTURE_2D_ARRAY);
    else if target==GL_TEXTURE_CUBE_MAP capture_all_texture_images(.TEXTURE_CUBE_MAP);
}

initialize_proxy_texture_images :: () {
    for target:GLenum.[GL_PROXY_TEXTURE_1D,GL_PROXY_TEXTURE_2D,GL_PROXY_TEXTURE_3D,
        GL_PROXY_TEXTURE_1D_ARRAY,GL_PROXY_TEXTURE_2D_ARRAY,GL_PROXY_TEXTURE_RECTANGLE,
        GL_PROXY_TEXTURE_CUBE_MAP,GL_PROXY_TEXTURE_2D_MULTISAMPLE,GL_PROXY_TEXTURE_2D_MULTISAMPLE_ARRAY] {
        for level:0..maximum_texture_level(target) capture_proxy_texture_image(target,cast(s32)level);
    }
}

texture_configuration_registry :: ($Kind:GL_Texture_Binding_Target,texture:GL_Texture_Handle(Kind)) -> *[..]GL_Texture_Object_Metadata(Kind) {
    if texture.value==0 return texture_registry_for_kind(Kind,*gl_state.default_textures);
    return gl_texture_object_registry(Kind,gl_state.shared_objects);
}

initialize_default_texture_objects :: () {
    initialize_default_texture_object(.TEXTURE_1D);
    initialize_default_texture_object(.TEXTURE_2D);
    initialize_default_texture_object(.TEXTURE_3D);
    initialize_default_texture_object(.TEXTURE_1D_ARRAY);
    initialize_default_texture_object(.TEXTURE_2D_ARRAY);
    initialize_default_texture_object(.TEXTURE_RECTANGLE);
    initialize_default_texture_object(.TEXTURE_CUBE_MAP);
    initialize_default_texture_object(.TEXTURE_BUFFER);
    initialize_default_texture_object(.TEXTURE_2D_MULTISAMPLE);
    initialize_default_texture_object(.TEXTURE_2D_MULTISAMPLE_ARRAY);
    initialize_default_texture_object(.TEXTURE_CUBE_MAP_ARRAY);
}

initialize_default_texture_object :: ($Kind:GL_Texture_Binding_Target) {
    if !gl_texture_binding_target_supported(Kind) return;
    entries:=texture_registry_for_kind(Kind,*gl_state.default_textures);
    array_add(entries,.{});
    saved:=gl_get_tracked_texture_bound_to_binding_target_of_active_texture_unit(Kind);
    glBindTexture(cast(GLenum)Kind,0);
    gl_track_texture_binding_of_active_texture_unit(Kind,.{});
    capture_typed_texture_parameters(Kind);capture_all_texture_images(Kind);
    glBindTexture(cast(GLenum)Kind,saved.value);
    gl_track_texture_binding_of_active_texture_unit(Kind,saved);
    // The native binding supplies an unambiguous kind at this import boundary.
    registry:=gl_texture_binding_registry(Kind,gl_state);
    bindings:=array_copy(registry.*,,allocator=temp);
    for binding:bindings if binding.texture.value!=0 && gl_texture_object_generation(binding.texture)==0 {
        glBindTexture(cast(GLenum)Kind,binding.texture.value);
        gl_track_texture_binding_of_active_texture_unit(Kind,binding.texture);
        gl_register_texture_object(binding.texture);
        for *entry:registry.* if entry.texture==binding.texture && entry.object_generation==0 entry.object_generation=gl_texture_object_generation(binding.texture);
        gl_track_texture_binding_of_active_texture_unit(Kind,binding.texture);
        capture_typed_texture_parameters(Kind);capture_all_texture_images(Kind);
    }
    glBindTexture(cast(GLenum)Kind,saved.value);
    gl_track_texture_binding_of_active_texture_unit(Kind,saved);
}
