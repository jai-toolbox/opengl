GL_Framebuffer_Texture_References :: struct {
    kind_known: bool;
    kind: GL_Texture_Binding_Target;
    // Only foreign, not-yet-registered attachments use this diagnostic native
    // name. It is not a handle accepted by texture APIs or a normal registry.
    unregistered_native_name: u32;
    texture_1d: GL_Texture_Handle(.TEXTURE_1D);
    texture_2d: GL_Texture_Handle(.TEXTURE_2D);
    texture_3d: GL_Texture_Handle(.TEXTURE_3D);
    texture_1d_array: GL_Texture_Handle(.TEXTURE_1D_ARRAY);
    texture_2d_array: GL_Texture_Handle(.TEXTURE_2D_ARRAY);
    texture_rectangle: GL_Texture_Handle(.TEXTURE_RECTANGLE);
    texture_cube_map: GL_Texture_Handle(.TEXTURE_CUBE_MAP);
    texture_buffer: GL_Texture_Handle(.TEXTURE_BUFFER);
    texture_2d_multisample: GL_Texture_Handle(.TEXTURE_2D_MULTISAMPLE);
    texture_2d_multisample_array: GL_Texture_Handle(.TEXTURE_2D_MULTISAMPLE_ARRAY);
    texture_cube_map_array: GL_Texture_Handle(.TEXTURE_CUBE_MAP_ARRAY);
}

GL_Framebuffer_Attachment_State :: struct {
    attachment: GLenum;
    object_type: GLenum;
    renderbuffer: GL_Renderbuffer_Handle;
    texture: GL_Framebuffer_Texture_References;
    texture_level, texture_layer: s32;
    cube_map_face: GLenum;
    layered: bool;
    color_encoding, component_type: GLenum;
    red_bits, green_bits, blue_bits, alpha_bits, depth_bits, stencil_bits: s32;
}

GL_Framebuffer_Object_State :: struct {
    framebuffer: GL_Framebuffer_Handle;
    generation: u64;
    initialized: bool;
    draw_buffers: [..]GL_Draw_Buffer;
    read_buffer: GL_Read_Buffer;
    attachments: [..]GL_Framebuffer_Attachment_State;
    double_buffered, stereo: bool;
    sample_buffers, samples: s32;
    sample_positions: [..]Vector2;
}

GL_Renderbuffer_Object_State :: struct {
    renderbuffer: GL_Renderbuffer_Handle;
    generation: u64;
    initialized: bool;
    width, height: s32;
    internal_format: GL_Texture_Internal_Format;
    red_bits, green_bits, blue_bits, alpha_bits, depth_bits, stencil_bits, samples: s32;
}

// Collection lookups, not driver queries; consumers may inspect the returned
// record but must use mutation procedures to change it.
gl_find_framebuffer_object_state :: (framebuffer: GL_Framebuffer_Handle) -> *GL_Framebuffer_Object_State {
    for *object:gl_state.framebuffer_objects if object.framebuffer==framebuffer return object;
    return null;
}

gl_set_draw_buffers_for_bound_draw_framebuffer :: (buffers: []GL_Draw_Buffer) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_draw_buffers_for_bound_draw_framebuffer(recording,buffers);}
            recording=recording.previous;
        }
    }

    glDrawBuffers(cast(GLsizei) buffers.count, cast(*GLenum) buffers.data);
    capture_draw_buffer_selections();
}

gl_allocate_multisample_storage_for_bound_renderbuffer :: (samples: GLsizei, internal_format: GL_Texture_Internal_Format, width: GLsizei, height: GLsizei) {
    glRenderbufferStorageMultisample(GL_RENDERBUFFER, samples, cast(GLenum) internal_format, width, height);
    capture_renderbuffer_object(true);
}

gl_attach_texture_layer_to_framebuffer_bound_to_binding_target :: (target: GL_Framebuffer_Binding_Target, attachment: GL_Framebuffer_Attachment,
    texture: GL_Texture_Handle($Kind), level: s32, layer: s32) {
    #assert Kind==.TEXTURE_3D || Kind==.TEXTURE_1D_ARRAY || Kind==.TEXTURE_2D_ARRAY || Kind==.TEXTURE_2D_MULTISAMPLE_ARRAY || Kind==.TEXTURE_CUBE_MAP_ARRAY;
    glFramebufferTextureLayer(cast(GLenum) target, cast(GLenum) attachment, texture.value, level, layer);
    capture_changed_framebuffer_attachment(target);
}

gl_attach_texture_to_framebuffer_bound_to_binding_target :: (target: GL_Framebuffer_Binding_Target, attachment: GL_Framebuffer_Attachment,
    texture: GL_Texture_Handle($Kind), level: s32) {
    #assert Kind!=.TEXTURE_BUFFER;
    glFramebufferTexture(cast(GLenum) target, cast(GLenum) attachment, texture.value, level);
    capture_changed_framebuffer_attachment(target);
}

gl_attach_1d_texture_image_to_framebuffer_bound_to_binding_target :: (target: GL_Framebuffer_Binding_Target, attachment: GL_Framebuffer_Attachment,
    texture: GL_Texture_Handle(.TEXTURE_1D), level: s32) {
    glFramebufferTexture1D(cast(GLenum) target, cast(GLenum) attachment, GL_TEXTURE_1D, texture.value, level);
    capture_changed_framebuffer_attachment(target);
}

#scope_module

capture_changed_framebuffer_attachment :: (target: GL_Framebuffer_Binding_Target) {
    framebuffer:=ifx target==.READ_FRAMEBUFFER then gl_state.read_framebuffer else gl_state.draw_framebuffer;
    capture_framebuffer_object(framebuffer,true);
}

capture_framebuffer_object :: (framebuffer: GL_Framebuffer_Handle, force: bool=false) {
    push_allocator(gl_state.allocator);
    entry:=gl_find_framebuffer_object_state(framebuffer);
    if entry && entry.initialized && !force return;
    if !entry {
        generation:=ifx framebuffer==0 then cast(u64)0 else next_local_resource_generation();
        array_add(*gl_state.framebuffer_objects,.{framebuffer=framebuffer,generation=generation});
        entry=*gl_state.framebuffer_objects[gl_state.framebuffer_objects.count-1];
    }
    // Temporarily query this object through both native binding points, then
    // restore the caller's split bindings. No public state is exposed mid-call.
    draw:=gl_state.draw_framebuffer;read:=gl_state.read_framebuffer;
    glBindFramebuffer(GL_FRAMEBUFFER,cast(GLuint)framebuffer);
    defer {glBindFramebuffer(GL_DRAW_FRAMEBUFFER,cast(GLuint)draw);glBindFramebuffer(GL_READ_FRAMEBUFFER,cast(GLuint)read);}
    array_resize(*entry.draw_buffers,gl_state.limits.max_draw_buffers);
    for *buffer,index:entry.draw_buffers glGetIntegerv(GL_DRAW_BUFFER0+cast(u32)index,cast(*GLint)buffer);
    glGetIntegerv(GL_READ_BUFFER,cast(*GLint)*entry.read_buffer);
    glGetBooleanv(GL_DOUBLEBUFFER,*entry.double_buffered);
    glGetBooleanv(GL_STEREO,*entry.stereo);
    glGetIntegerv(GL_SAMPLE_BUFFERS,*entry.sample_buffers);
    glGetIntegerv(GL_SAMPLES,*entry.samples);
    array_resize(*entry.sample_positions,entry.samples);
    for *position,index:entry.sample_positions glGetMultisamplefv(GL_SAMPLE_POSITION,cast(u32)index,*position.x);
    array_reset(*entry.attachments);
    if framebuffer==0 {
        for attachment:GLenum.[GL_FRONT_LEFT,GL_DEPTH,GL_STENCIL] {
            state:=GL_Framebuffer_Attachment_State.{attachment=attachment};read_framebuffer_attachment(*state);array_add(*entry.attachments,state);
        }
        if entry.stereo {state:=GL_Framebuffer_Attachment_State.{attachment=GL_FRONT_RIGHT};read_framebuffer_attachment(*state);array_add(*entry.attachments,state);}
        if entry.double_buffered {state:=GL_Framebuffer_Attachment_State.{attachment=GL_BACK_LEFT};read_framebuffer_attachment(*state);array_add(*entry.attachments,state);}
        if entry.double_buffered && entry.stereo {state:=GL_Framebuffer_Attachment_State.{attachment=GL_BACK_RIGHT};read_framebuffer_attachment(*state);array_add(*entry.attachments,state);}
    } else {
        for index:0..gl_state.limits.max_color_attachments-1 {
            state:=GL_Framebuffer_Attachment_State.{attachment=GL_COLOR_ATTACHMENT0+cast(u32)index};read_framebuffer_attachment(*state);array_add(*entry.attachments,state);
        }
        for attachment:GLenum.[GL_DEPTH_ATTACHMENT,GL_STENCIL_ATTACHMENT] {
            state:=GL_Framebuffer_Attachment_State.{attachment=attachment};read_framebuffer_attachment(*state);array_add(*entry.attachments,state);
        }
    }
    entry.initialized=true;
}

read_framebuffer_attachment :: (state: *GL_Framebuffer_Attachment_State) {
    attachment:=state.attachment;
    glGetFramebufferAttachmentParameteriv(GL_FRAMEBUFFER,attachment,GL_FRAMEBUFFER_ATTACHMENT_OBJECT_TYPE,cast(*GLint)*state.object_type);
    if state.object_type==GL_NONE return;
    if state.object_type==GL_RENDERBUFFER glGetFramebufferAttachmentParameteriv(GL_FRAMEBUFFER,attachment,GL_FRAMEBUFFER_ATTACHMENT_OBJECT_NAME,cast(*GLint)*state.renderbuffer);
    else if state.object_type==GL_TEXTURE {
        name:u32;
        glGetFramebufferAttachmentParameteriv(GL_FRAMEBUFFER,attachment,GL_FRAMEBUFFER_ATTACHMENT_OBJECT_NAME,cast(*GLint)*name);
        identify_framebuffer_texture(name,*state.texture);
        glGetFramebufferAttachmentParameteriv(GL_FRAMEBUFFER,attachment,GL_FRAMEBUFFER_ATTACHMENT_TEXTURE_LEVEL,*state.texture_level);
        glGetFramebufferAttachmentParameteriv(GL_FRAMEBUFFER,attachment,GL_FRAMEBUFFER_ATTACHMENT_TEXTURE_LAYER,*state.texture_layer);
        glGetFramebufferAttachmentParameteriv(GL_FRAMEBUFFER,attachment,GL_FRAMEBUFFER_ATTACHMENT_TEXTURE_CUBE_MAP_FACE,cast(*GLint)*state.cube_map_face);
        value:s32;glGetFramebufferAttachmentParameteriv(GL_FRAMEBUFFER,attachment,GL_FRAMEBUFFER_ATTACHMENT_LAYERED,*value);state.layered=value!=0;
    }
    glGetFramebufferAttachmentParameteriv(GL_FRAMEBUFFER,attachment,GL_FRAMEBUFFER_ATTACHMENT_COLOR_ENCODING,cast(*GLint)*state.color_encoding);
    glGetFramebufferAttachmentParameteriv(GL_FRAMEBUFFER,attachment,GL_FRAMEBUFFER_ATTACHMENT_COMPONENT_TYPE,cast(*GLint)*state.component_type);
    glGetFramebufferAttachmentParameteriv(GL_FRAMEBUFFER,attachment,GL_FRAMEBUFFER_ATTACHMENT_RED_SIZE,cast(*GLint)*state.red_bits);
    glGetFramebufferAttachmentParameteriv(GL_FRAMEBUFFER,attachment,GL_FRAMEBUFFER_ATTACHMENT_GREEN_SIZE,cast(*GLint)*state.green_bits);
    glGetFramebufferAttachmentParameteriv(GL_FRAMEBUFFER,attachment,GL_FRAMEBUFFER_ATTACHMENT_BLUE_SIZE,cast(*GLint)*state.blue_bits);
    glGetFramebufferAttachmentParameteriv(GL_FRAMEBUFFER,attachment,GL_FRAMEBUFFER_ATTACHMENT_ALPHA_SIZE,cast(*GLint)*state.alpha_bits);
    glGetFramebufferAttachmentParameteriv(GL_FRAMEBUFFER,attachment,GL_FRAMEBUFFER_ATTACHMENT_DEPTH_SIZE,cast(*GLint)*state.depth_bits);
    glGetFramebufferAttachmentParameteriv(GL_FRAMEBUFFER,attachment,GL_FRAMEBUFFER_ATTACHMENT_STENCIL_SIZE,cast(*GLint)*state.stencil_bits);
}

identify_framebuffer_texture :: (name:u32, reference:*GL_Framebuffer_Texture_References) {
    for object:gl_state.shared_objects.textures.texture_1d if object.texture.value==name {reference.kind_known=true;reference.kind=.TEXTURE_1D;reference.texture_1d=object.texture;return;}
    for object:gl_state.shared_objects.textures.texture_2d if object.texture.value==name {reference.kind_known=true;reference.kind=.TEXTURE_2D;reference.texture_2d=object.texture;return;}
    for object:gl_state.shared_objects.textures.texture_3d if object.texture.value==name {reference.kind_known=true;reference.kind=.TEXTURE_3D;reference.texture_3d=object.texture;return;}
    for object:gl_state.shared_objects.textures.texture_1d_array if object.texture.value==name {reference.kind_known=true;reference.kind=.TEXTURE_1D_ARRAY;reference.texture_1d_array=object.texture;return;}
    for object:gl_state.shared_objects.textures.texture_2d_array if object.texture.value==name {reference.kind_known=true;reference.kind=.TEXTURE_2D_ARRAY;reference.texture_2d_array=object.texture;return;}
    for object:gl_state.shared_objects.textures.texture_rectangle if object.texture.value==name {reference.kind_known=true;reference.kind=.TEXTURE_RECTANGLE;reference.texture_rectangle=object.texture;return;}
    for object:gl_state.shared_objects.textures.texture_cube_map if object.texture.value==name {reference.kind_known=true;reference.kind=.TEXTURE_CUBE_MAP;reference.texture_cube_map=object.texture;return;}
    for object:gl_state.shared_objects.textures.texture_buffer if object.texture.value==name {reference.kind_known=true;reference.kind=.TEXTURE_BUFFER;reference.texture_buffer=object.texture;return;}
    for object:gl_state.shared_objects.textures.texture_2d_multisample if object.texture.value==name {reference.kind_known=true;reference.kind=.TEXTURE_2D_MULTISAMPLE;reference.texture_2d_multisample=object.texture;return;}
    for object:gl_state.shared_objects.textures.texture_2d_multisample_array if object.texture.value==name {reference.kind_known=true;reference.kind=.TEXTURE_2D_MULTISAMPLE_ARRAY;reference.texture_2d_multisample_array=object.texture;return;}
    for object:gl_state.shared_objects.textures.texture_cube_map_array if object.texture.value==name {reference.kind_known=true;reference.kind=.TEXTURE_CUBE_MAP_ARRAY;reference.texture_cube_map_array=object.texture;return;}
    reference.unregistered_native_name=name;
}

capture_draw_buffer_selections :: () {
    push_allocator(gl_state.allocator);
    entry:=gl_find_framebuffer_object_state(gl_state.draw_framebuffer);
    if !entry return;
    for *buffer,index:entry.draw_buffers glGetIntegerv(GL_DRAW_BUFFER0+cast(u32)index,cast(*GLint)buffer);
}
capture_read_buffer_selection :: () {
    entry:=gl_find_framebuffer_object_state(gl_state.read_framebuffer);
    if entry glGetIntegerv(GL_READ_BUFFER,cast(*GLint)*entry.read_buffer);
}

forget_framebuffer_object :: (framebuffer:GL_Framebuffer_Handle) {
    for *object,index:gl_state.framebuffer_objects if object.framebuffer==framebuffer {
        array_free(object.draw_buffers);array_free(object.attachments);array_free(object.sample_positions);
        array_ordered_remove_by_index(*gl_state.framebuffer_objects,index);return;
    }
}

capture_renderbuffer_object :: (force:bool=false) {
    push_allocator(gl_state.shared_objects.allocator);
    handle:=gl_state.renderbuffer;if handle==0 return;
    entry:*GL_Renderbuffer_Object_State;
    for *object:gl_state.shared_objects.renderbuffers if object.renderbuffer==handle {entry=object;break;}
    if entry && entry.initialized && !force {gl_state.renderbuffer_generation=entry.generation;return;}
    if !entry {array_add(*gl_state.shared_objects.renderbuffers,.{renderbuffer=handle,generation=next_shared_resource_generation()});entry=*gl_state.shared_objects.renderbuffers[gl_state.shared_objects.renderbuffers.count-1];}
    glGetRenderbufferParameteriv(GL_RENDERBUFFER,GL_RENDERBUFFER_WIDTH,cast(*GLint)*entry.width);
    glGetRenderbufferParameteriv(GL_RENDERBUFFER,GL_RENDERBUFFER_HEIGHT,cast(*GLint)*entry.height);
    glGetRenderbufferParameteriv(GL_RENDERBUFFER,GL_RENDERBUFFER_INTERNAL_FORMAT,cast(*GLint)*entry.internal_format);
    glGetRenderbufferParameteriv(GL_RENDERBUFFER,GL_RENDERBUFFER_RED_SIZE,cast(*GLint)*entry.red_bits);
    glGetRenderbufferParameteriv(GL_RENDERBUFFER,GL_RENDERBUFFER_GREEN_SIZE,cast(*GLint)*entry.green_bits);
    glGetRenderbufferParameteriv(GL_RENDERBUFFER,GL_RENDERBUFFER_BLUE_SIZE,cast(*GLint)*entry.blue_bits);
    glGetRenderbufferParameteriv(GL_RENDERBUFFER,GL_RENDERBUFFER_ALPHA_SIZE,cast(*GLint)*entry.alpha_bits);
    glGetRenderbufferParameteriv(GL_RENDERBUFFER,GL_RENDERBUFFER_DEPTH_SIZE,cast(*GLint)*entry.depth_bits);
    glGetRenderbufferParameteriv(GL_RENDERBUFFER,GL_RENDERBUFFER_STENCIL_SIZE,cast(*GLint)*entry.stencil_bits);
    glGetRenderbufferParameteriv(GL_RENDERBUFFER,GL_RENDERBUFFER_SAMPLES,cast(*GLint)*entry.samples);
    entry.initialized=true;
    gl_state.renderbuffer_generation=entry.generation;
    for object:gl_state.framebuffer_objects {
        used:=false;
        for attachment:object.attachments if attachment.object_type==GL_RENDERBUFFER && attachment.renderbuffer==handle used=true;
        if used capture_framebuffer_object(object.framebuffer,true);
    }
}

forget_renderbuffer_object :: (renderbuffer:GL_Renderbuffer_Handle) {
    for object,index:gl_state.shared_objects.renderbuffers if object.renderbuffer==renderbuffer {array_ordered_remove_by_index(*gl_state.shared_objects.renderbuffers,index);return;}
}

capture_framebuffers_referencing_texture :: (texture:GL_Texture_Handle($Kind)) {
    for object:gl_state.framebuffer_objects {
        used:=false;
        for attachment:object.attachments if attachment.object_type==GL_TEXTURE && attachment.texture.kind_known && attachment.texture.kind==Kind {
            #if Kind==.TEXTURE_1D {if attachment.texture.texture_1d==texture used=true;}
            else #if Kind==.TEXTURE_2D {if attachment.texture.texture_2d==texture used=true;}
            else #if Kind==.TEXTURE_3D {if attachment.texture.texture_3d==texture used=true;}
            else #if Kind==.TEXTURE_1D_ARRAY {if attachment.texture.texture_1d_array==texture used=true;}
            else #if Kind==.TEXTURE_2D_ARRAY {if attachment.texture.texture_2d_array==texture used=true;}
            else #if Kind==.TEXTURE_RECTANGLE {if attachment.texture.texture_rectangle==texture used=true;}
            else #if Kind==.TEXTURE_CUBE_MAP {if attachment.texture.texture_cube_map==texture used=true;}
            else #if Kind==.TEXTURE_BUFFER {if attachment.texture.texture_buffer==texture used=true;}
            else #if Kind==.TEXTURE_2D_MULTISAMPLE {if attachment.texture.texture_2d_multisample==texture used=true;}
            else #if Kind==.TEXTURE_2D_MULTISAMPLE_ARRAY {if attachment.texture.texture_2d_multisample_array==texture used=true;}
            else #if Kind==.TEXTURE_CUBE_MAP_ARRAY {if attachment.texture.texture_cube_map_array==texture used=true;}
        }
        if used capture_framebuffer_object(object.framebuffer,true);
    }
}
