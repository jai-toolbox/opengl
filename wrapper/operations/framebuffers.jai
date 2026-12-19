GL_Framebuffer_Handle :: #type,distinct u32;

// FRAMEBUFFER selects both bindings when binding, and the draw binding for attachment/status operations.
GL_Framebuffer_Binding_Target :: enum u32 #specified {
    FRAMEBUFFER :: GL_FRAMEBUFFER;
    DRAW_FRAMEBUFFER :: GL_DRAW_FRAMEBUFFER;
    READ_FRAMEBUFFER :: GL_READ_FRAMEBUFFER;
}

// Color attachment indices must be below the current context's GL_MAX_COLOR_ATTACHMENTS.
GL_Framebuffer_Attachment :: enum u32 #specified {
    DEPTH_ATTACHMENT :: GL_DEPTH_ATTACHMENT;
    STENCIL_ATTACHMENT :: GL_STENCIL_ATTACHMENT;
    DEPTH_STENCIL_ATTACHMENT :: GL_DEPTH_STENCIL_ATTACHMENT;
    COLOR_ATTACHMENT0 :: GL_COLOR_ATTACHMENT0;
    COLOR_ATTACHMENT1 :: GL_COLOR_ATTACHMENT1;
    COLOR_ATTACHMENT2 :: GL_COLOR_ATTACHMENT2;
    COLOR_ATTACHMENT3 :: GL_COLOR_ATTACHMENT3;
    COLOR_ATTACHMENT4 :: GL_COLOR_ATTACHMENT4;
    COLOR_ATTACHMENT5 :: GL_COLOR_ATTACHMENT5;
    COLOR_ATTACHMENT6 :: GL_COLOR_ATTACHMENT6;
    COLOR_ATTACHMENT7 :: GL_COLOR_ATTACHMENT7;
    COLOR_ATTACHMENT8 :: GL_COLOR_ATTACHMENT8;
    COLOR_ATTACHMENT9 :: GL_COLOR_ATTACHMENT9;
    COLOR_ATTACHMENT10 :: GL_COLOR_ATTACHMENT10;
    COLOR_ATTACHMENT11 :: GL_COLOR_ATTACHMENT11;
    COLOR_ATTACHMENT12 :: GL_COLOR_ATTACHMENT12;
    COLOR_ATTACHMENT13 :: GL_COLOR_ATTACHMENT13;
    COLOR_ATTACHMENT14 :: GL_COLOR_ATTACHMENT14;
    COLOR_ATTACHMENT15 :: GL_COLOR_ATTACHMENT15;
    COLOR_ATTACHMENT16 :: GL_COLOR_ATTACHMENT16;
    COLOR_ATTACHMENT17 :: GL_COLOR_ATTACHMENT17;
    COLOR_ATTACHMENT18 :: GL_COLOR_ATTACHMENT18;
    COLOR_ATTACHMENT19 :: GL_COLOR_ATTACHMENT19;
    COLOR_ATTACHMENT20 :: GL_COLOR_ATTACHMENT20;
    COLOR_ATTACHMENT21 :: GL_COLOR_ATTACHMENT21;
    COLOR_ATTACHMENT22 :: GL_COLOR_ATTACHMENT22;
    COLOR_ATTACHMENT23 :: GL_COLOR_ATTACHMENT23;
    COLOR_ATTACHMENT24 :: GL_COLOR_ATTACHMENT24;
    COLOR_ATTACHMENT25 :: GL_COLOR_ATTACHMENT25;
    COLOR_ATTACHMENT26 :: GL_COLOR_ATTACHMENT26;
    COLOR_ATTACHMENT27 :: GL_COLOR_ATTACHMENT27;
    COLOR_ATTACHMENT28 :: GL_COLOR_ATTACHMENT28;
    COLOR_ATTACHMENT29 :: GL_COLOR_ATTACHMENT29;
    COLOR_ATTACHMENT30 :: GL_COLOR_ATTACHMENT30;
    COLOR_ATTACHMENT31 :: GL_COLOR_ATTACHMENT31;
}

// glFramebufferTexture2D selects one 2D image, including an individual cubemap face.
GL_Framebuffer_Texture_Image_Target :: enum u32 #specified {
    TEXTURE_2D :: GL_TEXTURE_2D;
    TEXTURE_RECTANGLE :: GL_TEXTURE_RECTANGLE;
    TEXTURE_2D_MULTISAMPLE :: GL_TEXTURE_2D_MULTISAMPLE;
    TEXTURE_CUBE_MAP_POSITIVE_X :: GL_TEXTURE_CUBE_MAP_POSITIVE_X;
    TEXTURE_CUBE_MAP_NEGATIVE_X :: GL_TEXTURE_CUBE_MAP_NEGATIVE_X;
    TEXTURE_CUBE_MAP_POSITIVE_Y :: GL_TEXTURE_CUBE_MAP_POSITIVE_Y;
    TEXTURE_CUBE_MAP_NEGATIVE_Y :: GL_TEXTURE_CUBE_MAP_NEGATIVE_Y;
    TEXTURE_CUBE_MAP_POSITIVE_Z :: GL_TEXTURE_CUBE_MAP_POSITIVE_Z;
    TEXTURE_CUBE_MAP_NEGATIVE_Z :: GL_TEXTURE_CUBE_MAP_NEGATIVE_Z;
}

GL_CUBEMAP_FRAMEBUFFER_IMAGE_TARGETS :: GL_Framebuffer_Texture_Image_Target.[.TEXTURE_CUBE_MAP_POSITIVE_X, .TEXTURE_CUBE_MAP_NEGATIVE_X, .TEXTURE_CUBE_MAP_POSITIVE_Y, .TEXTURE_CUBE_MAP_NEGATIVE_Y, .TEXTURE_CUBE_MAP_POSITIVE_Z, .TEXTURE_CUBE_MAP_NEGATIVE_Z];

GL_Renderbuffer_Handle :: #type,distinct u32;

GL_Draw_Buffer :: enum u32 #specified {
    NONE               :: GL_NONE;
    FRONT_LEFT         :: GL_FRONT_LEFT;
    FRONT_RIGHT        :: GL_FRONT_RIGHT;
    BACK_LEFT          :: GL_BACK_LEFT;
    BACK_RIGHT         :: GL_BACK_RIGHT;
    FRONT              :: GL_FRONT;
    BACK               :: GL_BACK;
    LEFT               :: GL_LEFT;
    RIGHT              :: GL_RIGHT;
    FRONT_AND_BACK     :: GL_FRONT_AND_BACK;
    // Framebuffer object attachment indices must be below GL_MAX_COLOR_ATTACHMENTS.
    COLOR_ATTACHMENT0  :: GL_COLOR_ATTACHMENT0;
    COLOR_ATTACHMENT1  :: GL_COLOR_ATTACHMENT1;
    COLOR_ATTACHMENT2  :: GL_COLOR_ATTACHMENT2;
    COLOR_ATTACHMENT3  :: GL_COLOR_ATTACHMENT3;
    COLOR_ATTACHMENT4  :: GL_COLOR_ATTACHMENT4;
    COLOR_ATTACHMENT5  :: GL_COLOR_ATTACHMENT5;
    COLOR_ATTACHMENT6  :: GL_COLOR_ATTACHMENT6;
    COLOR_ATTACHMENT7  :: GL_COLOR_ATTACHMENT7;
    COLOR_ATTACHMENT8  :: GL_COLOR_ATTACHMENT8;
    COLOR_ATTACHMENT9  :: GL_COLOR_ATTACHMENT9;
    COLOR_ATTACHMENT10 :: GL_COLOR_ATTACHMENT10;
    COLOR_ATTACHMENT11 :: GL_COLOR_ATTACHMENT11;
    COLOR_ATTACHMENT12 :: GL_COLOR_ATTACHMENT12;
    COLOR_ATTACHMENT13 :: GL_COLOR_ATTACHMENT13;
    COLOR_ATTACHMENT14 :: GL_COLOR_ATTACHMENT14;
    COLOR_ATTACHMENT15 :: GL_COLOR_ATTACHMENT15;
    COLOR_ATTACHMENT16 :: GL_COLOR_ATTACHMENT16;
    COLOR_ATTACHMENT17 :: GL_COLOR_ATTACHMENT17;
    COLOR_ATTACHMENT18 :: GL_COLOR_ATTACHMENT18;
    COLOR_ATTACHMENT19 :: GL_COLOR_ATTACHMENT19;
    COLOR_ATTACHMENT20 :: GL_COLOR_ATTACHMENT20;
    COLOR_ATTACHMENT21 :: GL_COLOR_ATTACHMENT21;
    COLOR_ATTACHMENT22 :: GL_COLOR_ATTACHMENT22;
    COLOR_ATTACHMENT23 :: GL_COLOR_ATTACHMENT23;
    COLOR_ATTACHMENT24 :: GL_COLOR_ATTACHMENT24;
    COLOR_ATTACHMENT25 :: GL_COLOR_ATTACHMENT25;
    COLOR_ATTACHMENT26 :: GL_COLOR_ATTACHMENT26;
    COLOR_ATTACHMENT27 :: GL_COLOR_ATTACHMENT27;
    COLOR_ATTACHMENT28 :: GL_COLOR_ATTACHMENT28;
    COLOR_ATTACHMENT29 :: GL_COLOR_ATTACHMENT29;
    COLOR_ATTACHMENT30 :: GL_COLOR_ATTACHMENT30;
    COLOR_ATTACHMENT31 :: GL_COLOR_ATTACHMENT31;
}

GL_Read_Buffer :: enum u32 #specified {
    NONE               :: GL_NONE;
    FRONT_LEFT         :: GL_FRONT_LEFT;
    FRONT_RIGHT        :: GL_FRONT_RIGHT;
    BACK_LEFT          :: GL_BACK_LEFT;
    BACK_RIGHT         :: GL_BACK_RIGHT;
    FRONT              :: GL_FRONT;
    BACK               :: GL_BACK;
    LEFT               :: GL_LEFT;
    RIGHT              :: GL_RIGHT;
    // On the default framebuffer this read selection uses the front-left buffer.
    FRONT_AND_BACK     :: GL_FRONT_AND_BACK;
    // Framebuffer object attachment indices must be below GL_MAX_COLOR_ATTACHMENTS.
    COLOR_ATTACHMENT0  :: GL_COLOR_ATTACHMENT0;
    COLOR_ATTACHMENT1  :: GL_COLOR_ATTACHMENT1;
    COLOR_ATTACHMENT2  :: GL_COLOR_ATTACHMENT2;
    COLOR_ATTACHMENT3  :: GL_COLOR_ATTACHMENT3;
    COLOR_ATTACHMENT4  :: GL_COLOR_ATTACHMENT4;
    COLOR_ATTACHMENT5  :: GL_COLOR_ATTACHMENT5;
    COLOR_ATTACHMENT6  :: GL_COLOR_ATTACHMENT6;
    COLOR_ATTACHMENT7  :: GL_COLOR_ATTACHMENT7;
    COLOR_ATTACHMENT8  :: GL_COLOR_ATTACHMENT8;
    COLOR_ATTACHMENT9  :: GL_COLOR_ATTACHMENT9;
    COLOR_ATTACHMENT10 :: GL_COLOR_ATTACHMENT10;
    COLOR_ATTACHMENT11 :: GL_COLOR_ATTACHMENT11;
    COLOR_ATTACHMENT12 :: GL_COLOR_ATTACHMENT12;
    COLOR_ATTACHMENT13 :: GL_COLOR_ATTACHMENT13;
    COLOR_ATTACHMENT14 :: GL_COLOR_ATTACHMENT14;
    COLOR_ATTACHMENT15 :: GL_COLOR_ATTACHMENT15;
    COLOR_ATTACHMENT16 :: GL_COLOR_ATTACHMENT16;
    COLOR_ATTACHMENT17 :: GL_COLOR_ATTACHMENT17;
    COLOR_ATTACHMENT18 :: GL_COLOR_ATTACHMENT18;
    COLOR_ATTACHMENT19 :: GL_COLOR_ATTACHMENT19;
    COLOR_ATTACHMENT20 :: GL_COLOR_ATTACHMENT20;
    COLOR_ATTACHMENT21 :: GL_COLOR_ATTACHMENT21;
    COLOR_ATTACHMENT22 :: GL_COLOR_ATTACHMENT22;
    COLOR_ATTACHMENT23 :: GL_COLOR_ATTACHMENT23;
    COLOR_ATTACHMENT24 :: GL_COLOR_ATTACHMENT24;
    COLOR_ATTACHMENT25 :: GL_COLOR_ATTACHMENT25;
    COLOR_ATTACHMENT26 :: GL_COLOR_ATTACHMENT26;
    COLOR_ATTACHMENT27 :: GL_COLOR_ATTACHMENT27;
    COLOR_ATTACHMENT28 :: GL_COLOR_ATTACHMENT28;
    COLOR_ATTACHMENT29 :: GL_COLOR_ATTACHMENT29;
    COLOR_ATTACHMENT30 :: GL_COLOR_ATTACHMENT30;
    COLOR_ATTACHMENT31 :: GL_COLOR_ATTACHMENT31;
}

gl_create_framebuffer :: () -> GL_Framebuffer_Handle {
    push_allocator(gl_state.allocator);
    framebuffer: GL_Framebuffer_Handle;
    glGenFramebuffers(1, cast(*GLuint) *framebuffer);
    if framebuffer!=0 array_add(*gl_state.framebuffer_objects,.{framebuffer=framebuffer,generation=next_local_resource_generation()});
    return framebuffer;
}

gl_delete_framebuffer :: (framebuffer: GL_Framebuffer_Handle) {
    glDeleteFramebuffers(1, cast(*GLuint) *framebuffer);
    if gl_state.draw_framebuffer == framebuffer {
        gl_state.draw_framebuffer = 0;
    }
    if gl_state.read_framebuffer == framebuffer {
        gl_state.read_framebuffer = 0;
    }
    forget_framebuffer_object(framebuffer);
    capture_framebuffer_object(gl_state.draw_framebuffer);
    capture_framebuffer_object(gl_state.read_framebuffer);
}

gl_create_renderbuffer :: () -> GL_Renderbuffer_Handle {
    push_allocator(gl_state.shared_objects.allocator);
    renderbuffer: GL_Renderbuffer_Handle;
    glGenRenderbuffers(1, cast(*GLuint) *renderbuffer);
    if renderbuffer!=0 array_add(*gl_state.shared_objects.renderbuffers,.{renderbuffer=renderbuffer,generation=next_shared_resource_generation()});
    return renderbuffer;
}

gl_delete_renderbuffer :: (renderbuffer: GL_Renderbuffer_Handle) {
    glDeleteRenderbuffers(1, cast(*GLuint) *renderbuffer);
    if gl_state.renderbuffer == renderbuffer {
        gl_state.renderbuffer = 0;
        gl_state.renderbuffer_generation = 0;
    }
    forget_renderbuffer_object(renderbuffer);
    capture_framebuffer_object(gl_state.draw_framebuffer,true);
    if gl_state.read_framebuffer!=gl_state.draw_framebuffer capture_framebuffer_object(gl_state.read_framebuffer,true);
}





gl_bind_framebuffer_to_binding_target :: (
    binding_target: GL_Framebuffer_Binding_Target,
    framebuffer: GL_Framebuffer_Handle,
) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_bind_framebuffer_to_binding_target(recording,binding_target, framebuffer);}
            recording=recording.previous;
        }
    }

    glBindFramebuffer(cast(GLenum) binding_target, cast(GLuint) framebuffer);
    if binding_target == GL_FRAMEBUFFER || binding_target == GL_DRAW_FRAMEBUFFER {
        glGetIntegerv(GL_DRAW_FRAMEBUFFER_BINDING, cast(*GLint) *gl_state.draw_framebuffer);
    }
    if binding_target == GL_FRAMEBUFFER || binding_target == GL_READ_FRAMEBUFFER {
        glGetIntegerv(GL_READ_FRAMEBUFFER_BINDING, cast(*GLint) *gl_state.read_framebuffer);
    }
    capture_framebuffer_object(gl_state.draw_framebuffer);
    capture_framebuffer_object(gl_state.read_framebuffer);
}

gl_bind_default_framebuffer :: (binding_target: GL_Framebuffer_Binding_Target) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_bind_default_framebuffer(recording,binding_target);}
            recording=recording.previous;
        }
    }

    gl_bind_framebuffer_to_binding_target(binding_target, 0);
}



gl_bind_renderbuffer :: (renderbuffer: GL_Renderbuffer_Handle) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_bind_renderbuffer(recording,renderbuffer);}
            recording=recording.previous;
        }
    }

    glBindRenderbuffer(GL_RENDERBUFFER, cast(GLuint) renderbuffer);
    glGetIntegerv(GL_RENDERBUFFER_BINDING, cast(*GLint) *gl_state.renderbuffer);
    gl_state.renderbuffer_generation=0;
    for object:gl_state.shared_objects.renderbuffers if object.renderbuffer==gl_state.renderbuffer gl_state.renderbuffer_generation=object.generation;
    capture_renderbuffer_object();
}

gl_allocate_storage_for_bound_renderbuffer :: (
    internal_format: GLenum,
    width: GLsizei,
    height: GLsizei,
) {
    glRenderbufferStorage(GL_RENDERBUFFER, internal_format, width, height);
    capture_renderbuffer_object(true);
}

gl_attach_renderbuffer_to_framebuffer_bound_to_binding_target :: (
    framebuffer_binding_target: GL_Framebuffer_Binding_Target,
    attachment: GL_Framebuffer_Attachment,
    renderbuffer: GL_Renderbuffer_Handle,
) {
    glFramebufferRenderbuffer(
        cast(GLenum) framebuffer_binding_target,
        cast(GLenum) attachment,
        GL_RENDERBUFFER,
        cast(GLuint) renderbuffer,
    );
    capture_changed_framebuffer_attachment(framebuffer_binding_target);
}

gl_attach_2d_texture_image_to_framebuffer_bound_to_binding_target :: (
    framebuffer_binding_target: GL_Framebuffer_Binding_Target,
    attachment: GL_Framebuffer_Attachment,
    texture_image_target: GL_Framebuffer_Texture_Image_Target,
    texture: GL_Texture_Handle($Kind),
    mipmap_level: GLint,
) {
    #assert Kind == .TEXTURE_2D || Kind == .TEXTURE_RECTANGLE || Kind == .TEXTURE_CUBE_MAP || Kind == .TEXTURE_2D_MULTISAMPLE;
    if Kind == .TEXTURE_CUBE_MAP {
        if cast(u32) texture_image_target < GL_TEXTURE_CUBE_MAP_POSITIVE_X || cast(u32) texture_image_target > GL_TEXTURE_CUBE_MAP_NEGATIVE_Z return;
    } else if cast(u32) texture_image_target != cast(u32) Kind return;
    glFramebufferTexture2D(
        cast(GLenum) framebuffer_binding_target,
        cast(GLenum) attachment,
        cast(GLenum) texture_image_target,
        cast(GLuint) texture.value,
        mipmap_level,
    );
    capture_changed_framebuffer_attachment(framebuffer_binding_target);
}

gl_get_status_of_framebuffer_bound_to_binding_target :: (
    binding_target: GL_Framebuffer_Binding_Target,
) -> GLenum {
    return glCheckFramebufferStatus(cast(GLenum) binding_target);
}

gl_is_bound_framebuffer_complete :: (binding_target: GL_Framebuffer_Binding_Target) -> bool {
    return gl_get_status_of_framebuffer_bound_to_binding_target(binding_target) == GL_FRAMEBUFFER_COMPLETE;
}



gl_set_draw_buffer_for_bound_draw_framebuffer :: (draw_buffer: GL_Draw_Buffer) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_draw_buffer_for_bound_draw_framebuffer(recording,draw_buffer);}
            recording=recording.previous;
        }
    }

    glDrawBuffer(cast(GLenum) draw_buffer);
    capture_draw_buffer_selections();
}

gl_disable_color_output_for_bound_draw_framebuffer :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_disable_color_output_for_bound_draw_framebuffer(recording);}
            recording=recording.previous;
        }
    }

    gl_set_draw_buffer_for_bound_draw_framebuffer(.NONE);
}



gl_set_read_buffer_for_bound_read_framebuffer :: (read_buffer: GL_Read_Buffer) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_set_read_buffer_for_bound_read_framebuffer(recording,read_buffer);}
            recording=recording.previous;
        }
    }

    glReadBuffer(cast(GLenum) read_buffer);
    capture_read_buffer_selection();
}

gl_disable_color_reads_for_bound_read_framebuffer :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL {record_before_gl_disable_color_reads_for_bound_read_framebuffer(recording);}
            recording=recording.previous;
        }
    }

    gl_set_read_buffer_for_bound_read_framebuffer(.NONE);
}

gl_read_pixels_from_bound_read_framebuffer :: (
    x: GLint,
    y: GLint,
    width: GLsizei,
    height: GLsizei,
    pixel_format: GLenum,
    pixel_data_type: GLenum,
    destination: *void,
) {
    glReadPixels(
        x, y, width, height,
        pixel_format, pixel_data_type, destination,
    );
}

gl_set_pixel_readback_row_alignment :: (alignment: GLint) {
    gl_set_integer_pixel_storage_parameter(GL_PACK_ALIGNMENT, alignment);
}

// Copies pixels only; framebuffer bindings and other tracked state stay intact.
gl_blit_bound_framebuffers :: (
    source:GL_Viewport_Rectangle, destination:GL_Viewport_Rectangle,
    mask:GLbitfield, filter:GL_Texture_Magnification_Filter,
) {
    glBlitFramebuffer(source.x,source.y,source.x+cast(GLint)source.width,source.y+cast(GLint)source.height,
        destination.x,destination.y,destination.x+cast(GLint)destination.width,destination.y+cast(GLint)destination.height,
        mask,cast(GLenum)filter);
}

gl_get_integer_parameter_for_bound_framebuffer_attachment :: (
    target:GL_Framebuffer_Binding_Target, attachment:GLenum, parameter:GLenum, value:*GLint,
) {
    glGetFramebufferAttachmentParameteriv(cast(GLenum)target,attachment,parameter,value);
}
