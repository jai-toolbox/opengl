GL_Resource_Binding_Original :: struct(Handle:Type) { handle:Handle; generation:u64; }
GL_Buffer_Binding_Change :: struct { binding_target:GLenum; original:GL_Resource_Binding_Original(GL_Buffer_Handle); }
GL_Indexed_Buffer_Binding_Change :: struct { original:GL_Indexed_Buffer_Binding_Metadata; }
GL_Texture_Binding_Change :: struct(Kind:GL_Texture_Binding_Target) {
    texture_unit:GL_Texture_Unit;
    original:GL_Resource_Binding_Original(GL_Texture_Handle(Kind));
}
GL_Texture_Binding_Changes :: struct {
    texture_1d:[..]GL_Texture_Binding_Change(.TEXTURE_1D);
    texture_2d:[..]GL_Texture_Binding_Change(.TEXTURE_2D);
    texture_3d:[..]GL_Texture_Binding_Change(.TEXTURE_3D);
    texture_1d_array:[..]GL_Texture_Binding_Change(.TEXTURE_1D_ARRAY);
    texture_2d_array:[..]GL_Texture_Binding_Change(.TEXTURE_2D_ARRAY);
    texture_rectangle:[..]GL_Texture_Binding_Change(.TEXTURE_RECTANGLE);
    texture_cube_map:[..]GL_Texture_Binding_Change(.TEXTURE_CUBE_MAP);
    texture_buffer:[..]GL_Texture_Binding_Change(.TEXTURE_BUFFER);
    texture_2d_multisample:[..]GL_Texture_Binding_Change(.TEXTURE_2D_MULTISAMPLE);
    texture_2d_multisample_array:[..]GL_Texture_Binding_Change(.TEXTURE_2D_MULTISAMPLE_ARRAY);
    texture_cube_map_array:[..]GL_Texture_Binding_Change(.TEXTURE_CUBE_MAP_ARRAY);
}
GL_Sampler_Binding_Change :: struct { texture_unit:GL_Texture_Unit; original:GL_Sampler_Binding_State; }
GL_Vertex_Attribute_Changes :: struct {
    index:GL_Vertex_Attribute_Location;
    enabled:GL_Recorded_State_Value(bool);
    divisor:GL_Recorded_State_Value(u32);
    format:GL_Recorded_State_Value(GL_Vertex_Attribute_State);
}
GL_Vertex_Array_Changes :: struct {
    original:GL_Resource_Binding_Original(GL_Vertex_Array_Handle);
    element_array_buffer:GL_Recorded_State_Value(GL_Resource_Binding_Original(GL_Buffer_Handle));
    attributes:[..]GL_Vertex_Attribute_Changes;
}
GL_Framebuffer_Output_Changes :: struct {
    original:GL_Resource_Binding_Original(GL_Framebuffer_Handle);
    draw_buffers_recorded:bool;
    draw_buffers:[]GL_Draw_Buffer;
    read_buffer:GL_Recorded_State_Value(GL_Read_Buffer);
}

#scope_module

program_binding :: (handle:GL_Shader_Program_Handle) -> GL_Resource_Binding_Original(GL_Shader_Program_Handle) {
    entry:=gl_find_program_object_state(handle);return .{handle=handle,generation=ifx entry then entry.generation else 0};
}
vertex_array_binding :: (handle:GL_Vertex_Array_Handle) -> GL_Resource_Binding_Original(GL_Vertex_Array_Handle) {
    for entry:gl_state.vertex_array_bindings if entry.vertex_array==handle return .{handle=handle,generation=entry.generation};
    return .{handle=handle};
}
framebuffer_binding :: (handle:GL_Framebuffer_Handle) -> GL_Resource_Binding_Original(GL_Framebuffer_Handle) {
    entry:=gl_find_framebuffer_object_state(handle);return .{handle=handle,generation=ifx entry then entry.generation else 0};
}
buffer_binding :: (target:GLenum) -> GL_Resource_Binding_Original(GL_Buffer_Handle) {
    for entry:gl_state.buffer_bindings if entry.binding_target==target return .{handle=entry.buffer,generation=entry.object_generation};
    return .{};
}

state_binding_is_live :: (value:GL_Resource_Binding_Original(GL_Buffer_Handle)) -> bool {
    return value.handle==0 || (value.generation!=0 && buffer_object_generation(value.handle)==value.generation && glIsBuffer(cast(GLuint)value.handle));
}
state_binding_is_live :: (value:GL_Resource_Binding_Original(GL_Sampler_Handle)) -> bool {
    return value.handle==0 || (value.generation!=0 && sampler_object_generation(value.handle)==value.generation && glIsSampler(cast(GLuint)value.handle));
}
state_binding_is_live :: (value:GL_Resource_Binding_Original(GL_Shader_Program_Handle)) -> bool {
    if value.handle==0 return true;
    entry:=gl_find_program_object_state(value.handle);
    return entry && entry.generation==value.generation && !entry.delete_requested && entry.linked && glIsProgram(cast(GLuint)value.handle);
}
state_binding_is_live :: (value:GL_Resource_Binding_Original(GL_Vertex_Array_Handle)) -> bool {
    if value.handle==0 return true;
    return vertex_array_binding(value.handle).generation==value.generation && value.generation!=0 && glIsVertexArray(cast(GLuint)value.handle);
}
state_binding_is_live :: (value:GL_Resource_Binding_Original(GL_Framebuffer_Handle)) -> bool {
    if value.handle==0 return true;
    return framebuffer_binding(value.handle).generation==value.generation && value.generation!=0 && glIsFramebuffer(cast(GLuint)value.handle);
}
state_binding_is_live :: (value:GL_Resource_Binding_Original(GL_Renderbuffer_Handle)) -> bool {
    if value.handle==0 return true;
    for object:gl_state.shared_objects.renderbuffers if object.renderbuffer==value.handle return object.generation==value.generation && glIsRenderbuffer(cast(GLuint)value.handle);
    return false;
}
recorded_texture_is_live :: (handle:GL_Texture_Handle($Kind),generation:u64) -> bool {
    return handle.value==0 || (generation!=0 && gl_texture_object_generation(handle)==generation && gl_texture_object_exists(handle));
}

binding_restore_failed :: (kind:string) {
    log_error("Could not restore % setting: its resource was deleted, reused, or is no longer restorable; no resource was recreated.",kind);
}

record_buffer_binding :: (changes:*GL_State_Changes,target:GLenum) {
    changes.bindings_recorded=true;
    for entry:changes.buffer_bindings if entry.binding_target==target return;
    push_allocator(temp);array_add(*changes.buffer_bindings,.{binding_target=target,original=buffer_binding(target)});
}
record_indexed_buffer_binding :: (changes:*GL_State_Changes,target:GLenum,point:GL_Buffer_Binding_Point) {
    record_buffer_binding(changes,target);
    for entry:changes.indexed_buffer_bindings if entry.original.binding_target==target && entry.original.binding_point==point return;
    for entry:gl_state.indexed_buffer_bindings if entry.binding_target==target && entry.binding_point==point {
        push_allocator(temp);array_add(*changes.indexed_buffer_bindings,.{original=entry});return;
    }
}
record_vertex_array :: (changes:*GL_State_Changes) -> *GL_Vertex_Array_Changes {
    changes.bindings_recorded=true;original:=vertex_array_binding(gl_state.vertex_array);
    for *entry:changes.vertex_array_bindings if entry.original.handle==original.handle && entry.original.generation==original.generation return entry;
    push_allocator(temp);array_add(*changes.vertex_array_bindings,.{original=original});
    return *changes.vertex_array_bindings[changes.vertex_array_bindings.count-1];
}
current_vertex_attribute :: (index:GL_Vertex_Attribute_Location) -> *GL_Vertex_Attribute_State {
    for *entry:gl_state.vertex_array_bindings if entry.vertex_array==gl_state.vertex_array return *entry.attributes[cast(s32)index];
    return null;
}
record_vertex_attribute :: (changes:*GL_State_Changes,index:GL_Vertex_Attribute_Location) -> *GL_Vertex_Attribute_Changes {
    vao:=record_vertex_array(changes);
    for *entry:vao.attributes if entry.index==index return entry;
    push_allocator(temp);array_add(*vao.attributes,.{index=index});return *vao.attributes[vao.attributes.count-1];
}
record_framebuffer_outputs :: (changes:*GL_State_Changes,handle:GL_Framebuffer_Handle) -> *GL_Framebuffer_Output_Changes {
    changes.bindings_recorded=true;original:=framebuffer_binding(handle);
    for *entry:changes.framebuffer_objects if entry.original.handle==handle && entry.original.generation==original.generation return entry;
    push_allocator(temp);array_add(*changes.framebuffer_objects,.{original=original});return *changes.framebuffer_objects[changes.framebuffer_objects.count-1];
}
record_framebuffer_draw_outputs :: (changes:*GL_State_Changes) {
    entry:=record_framebuffer_outputs(changes,gl_state.draw_framebuffer);
    if entry.draw_buffers_recorded return;
    entry.draw_buffers=array_copy(gl_find_framebuffer_object_state(gl_state.draw_framebuffer).draw_buffers,,allocator=temp);entry.draw_buffers_recorded=true;
}

texture_binding_changes :: ($Kind:GL_Texture_Binding_Target,changes:*GL_State_Changes) -> *[..]GL_Texture_Binding_Change(Kind) {
    #if Kind==.TEXTURE_1D return *changes.texture_bindings.texture_1d;
    else #if Kind==.TEXTURE_2D return *changes.texture_bindings.texture_2d;
    else #if Kind==.TEXTURE_3D return *changes.texture_bindings.texture_3d;
    else #if Kind==.TEXTURE_1D_ARRAY return *changes.texture_bindings.texture_1d_array;
    else #if Kind==.TEXTURE_2D_ARRAY return *changes.texture_bindings.texture_2d_array;
    else #if Kind==.TEXTURE_RECTANGLE return *changes.texture_bindings.texture_rectangle;
    else #if Kind==.TEXTURE_CUBE_MAP return *changes.texture_bindings.texture_cube_map;
    else #if Kind==.TEXTURE_BUFFER return *changes.texture_bindings.texture_buffer;
    else #if Kind==.TEXTURE_2D_MULTISAMPLE return *changes.texture_bindings.texture_2d_multisample;
    else #if Kind==.TEXTURE_2D_MULTISAMPLE_ARRAY return *changes.texture_bindings.texture_2d_multisample_array;
    else #if Kind==.TEXTURE_CUBE_MAP_ARRAY return *changes.texture_bindings.texture_cube_map_array;
    else return null;
}
record_texture_binding :: (changes:*GL_State_Changes,$Kind:GL_Texture_Binding_Target,unit:GL_Texture_Unit) {
    changes.bindings_recorded=true;entries:=texture_binding_changes(Kind,changes);
    for entry:entries.* if entry.texture_unit==unit return;
    for binding:gl_texture_binding_registry(Kind,gl_state).* if binding.texture_unit==unit {
        push_allocator(temp);array_add(entries,.{texture_unit=unit,original=.{handle=binding.texture,generation=binding.object_generation}});return;
    }
}

restore_texture_binding_changes :: (entries:[]GL_Texture_Binding_Change($Kind),ok:*bool) {
    for entry:entries {
        if !recorded_texture_is_live(entry.original.handle,entry.original.generation) {ok.*=false;binding_restore_failed("texture binding");continue;}
        gl_set_active_texture_unit(entry.texture_unit);
        if !gl_bind_texture_to_binding_target_of_active_texture_unit(Kind,entry.original.handle) {ok.*=false;binding_restore_failed("texture binding");}
    }
}

restore_recorded_bindings :: (changes:*GL_State_Changes) -> bool {
    if !changes.bindings_recorded return true;
    ok:=true;
    incoming_vao:=vertex_array_binding(gl_state.vertex_array);
    incoming_draw:=framebuffer_binding(gl_state.draw_framebuffer);incoming_read:=framebuffer_binding(gl_state.read_framebuffer);
    incoming_unit:=gl_state.active_texture_unit;
    // Indexed binds also write the generic binding. Restore them first, then
    // the independently captured generic point, rather than leaving a side effect.
    for entry:changes.indexed_buffer_bindings {
        original:=entry.original;resource:=GL_Resource_Binding_Original(GL_Buffer_Handle).{handle=original.buffer,generation=original.object_generation};
        if !state_binding_is_live(resource) {ok=false;binding_restore_failed("indexed buffer binding");continue;}
        if original.buffer==0 || original.range_mode==.WHOLE_BUFFER gl_bind_buffer_to_indexed_binding_point_of_binding_target(original.binding_target,original.binding_point,original.buffer);
        else if original.range_mode==.RANGE {
            fits:=false;for object:gl_state.shared_objects.buffers if object.buffer==original.buffer fits=original.byte_offset>=0 && original.byte_count>0 && original.byte_count<=object.size && original.byte_offset<=object.size-original.byte_count;
            if !fits {ok=false;binding_restore_failed("buffer range");continue;}
            gl_bind_buffer_range_to_indexed_binding_point_of_binding_target(original.binding_target,original.binding_point,original.buffer,original.byte_offset,original.byte_count);
        } else {ok=false;binding_restore_failed("unknown initial buffer range mode");}
    }
    for entry:changes.buffer_bindings {
        if !state_binding_is_live(entry.original) {ok=false;binding_restore_failed("buffer binding");continue;}
        gl_bind_buffer_to_binding_target(entry.binding_target,entry.original.handle);
    }
    for entry:changes.vertex_array_bindings {
        if !state_binding_is_live(entry.original) {ok=false;binding_restore_failed("vertex array settings");continue;}
        gl_bind_vertex_array(entry.original.handle);
        if entry.element_array_buffer.recorded {
            value:=entry.element_array_buffer.original;
            if state_binding_is_live(value) gl_bind_buffer_to_binding_target(GL_ELEMENT_ARRAY_BUFFER,value.handle);
            else {ok=false;binding_restore_failed("element buffer binding");}
        }
        for attribute:entry.attributes {
            if attribute.format.recorded {
                format:=attribute.format.original;buffer:=GL_Resource_Binding_Original(GL_Buffer_Handle).{handle=format.buffer,generation=format.buffer_generation};
                backup:=buffer_binding(GL_ARRAY_BUFFER);
                if state_binding_is_live(buffer) && state_binding_is_live(backup) {
                    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER,buffer.handle);
                    if format.integer_values gl_define_integer_vertex_attribute_pointer(attribute.index,format.size,format.component_type,cast(GLsizei)format.stride,format.pointer);
                    else gl_define_vertex_attribute_pointer(attribute.index,format.size,format.component_type,format.normalized,cast(GLsizei)format.stride,format.pointer);
                    gl_bind_buffer_to_binding_target(GL_ARRAY_BUFFER,backup.handle);
                } else {ok=false;binding_restore_failed("vertex attribute buffer");}
            }
            if attribute.enabled.recorded {if attribute.enabled.original gl_enable_vertex_attribute_array(attribute.index);else gl_disable_vertex_attribute_array(attribute.index);}
            if attribute.divisor.recorded gl_set_vertex_attribute_divisor(attribute.index,attribute.divisor.original);
        }
    }
    wanted_vao:=incoming_vao;
    if changes.vertex_array.recorded {
        if state_binding_is_live(changes.vertex_array.original) wanted_vao=changes.vertex_array.original;
        else {ok=false;binding_restore_failed("vertex array binding");}
    }
    if gl_state.vertex_array!=wanted_vao.handle && state_binding_is_live(wanted_vao) gl_bind_vertex_array(wanted_vao.handle);
    for entry:changes.framebuffer_objects {
        if !state_binding_is_live(entry.original) {ok=false;binding_restore_failed("framebuffer selections");continue;}
        if entry.draw_buffers_recorded {
            gl_bind_framebuffer_to_binding_target(.DRAW_FRAMEBUFFER,entry.original.handle);
            single:=true;for buffer,index:entry.draw_buffers if index!=0 && buffer!=.NONE single=false;
            if single gl_set_draw_buffer_for_bound_draw_framebuffer(entry.draw_buffers[0]);
            else gl_set_draw_buffers_for_bound_draw_framebuffer(entry.draw_buffers);
        }
        if entry.read_buffer.recorded {gl_bind_framebuffer_to_binding_target(.READ_FRAMEBUFFER,entry.original.handle);gl_set_read_buffer_for_bound_read_framebuffer(entry.read_buffer.original);}
    }
    wanted_draw:=incoming_draw;wanted_read:=incoming_read;
    if changes.draw_framebuffer.recorded {if state_binding_is_live(changes.draw_framebuffer.original) wanted_draw=changes.draw_framebuffer.original;else {ok=false;binding_restore_failed("draw framebuffer binding");}}
    if changes.read_framebuffer.recorded {if state_binding_is_live(changes.read_framebuffer.original) wanted_read=changes.read_framebuffer.original;else {ok=false;binding_restore_failed("read framebuffer binding");}}
    if gl_state.draw_framebuffer!=wanted_draw.handle && state_binding_is_live(wanted_draw) gl_bind_framebuffer_to_binding_target(.DRAW_FRAMEBUFFER,wanted_draw.handle);
    if gl_state.read_framebuffer!=wanted_read.handle && state_binding_is_live(wanted_read) gl_bind_framebuffer_to_binding_target(.READ_FRAMEBUFFER,wanted_read.handle);
    restore_texture_binding_changes(changes.texture_bindings.texture_1d,*ok);
    restore_texture_binding_changes(changes.texture_bindings.texture_2d,*ok);
    restore_texture_binding_changes(changes.texture_bindings.texture_3d,*ok);
    restore_texture_binding_changes(changes.texture_bindings.texture_1d_array,*ok);
    restore_texture_binding_changes(changes.texture_bindings.texture_2d_array,*ok);
    restore_texture_binding_changes(changes.texture_bindings.texture_rectangle,*ok);
    restore_texture_binding_changes(changes.texture_bindings.texture_cube_map,*ok);
    restore_texture_binding_changes(changes.texture_bindings.texture_buffer,*ok);
    restore_texture_binding_changes(changes.texture_bindings.texture_2d_multisample,*ok);
    restore_texture_binding_changes(changes.texture_bindings.texture_2d_multisample_array,*ok);
    restore_texture_binding_changes(changes.texture_bindings.texture_cube_map_array,*ok);
    for entry:changes.sampler_bindings {
        resource:=GL_Resource_Binding_Original(GL_Sampler_Handle).{handle=entry.original.sampler,generation=entry.original.object_generation};
        if state_binding_is_live(resource) gl_bind_sampler_to_texture_unit(entry.texture_unit,resource.handle);
        else {ok=false;binding_restore_failed("sampler binding");}
    }
    if changes.renderbuffer.recorded {
        if state_binding_is_live(changes.renderbuffer.original) gl_bind_renderbuffer(changes.renderbuffer.original.handle);
        else {ok=false;binding_restore_failed("renderbuffer binding");}
    }
    if changes.bound_shader_program.recorded {
        value:=changes.bound_shader_program.original;
        if !state_binding_is_live(value) {ok=false;binding_restore_failed("shader program binding");}
        else if gl_state.bound_shader_program!=value.handle gl_bind_shader_program(value.handle);
    }
    wanted_unit:=ifx changes.active_texture_unit.recorded then changes.active_texture_unit.original else incoming_unit;
    if gl_state.active_texture_unit!=wanted_unit gl_set_active_texture_unit(wanted_unit);
    return ok;
}

recording_owns_existing_vertex_array :: (recording:*GL_State_Changes) -> bool {
    if gl_state.vertex_array==0 return false;
    return vertex_array_binding(gl_state.vertex_array).generation<=recording.local_resource_generation_at_start;
}

recording_owns_existing_framebuffer :: (recording:*GL_State_Changes,handle:GL_Framebuffer_Handle) -> bool {
    if handle==0 return true;
    return framebuffer_binding(handle).generation<=recording.local_resource_generation_at_start;
}
