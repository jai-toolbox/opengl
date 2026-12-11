// Storage destinations are mutually exclusive. Program/link/share-group
// validation is common to both alternatives and remains outside the union.
GL_Uniform_Binding :: struct(Value:Type) {
    reference: GL_Uniform_Binding_Reference;
}
GL_Uniform_Binding_Storage :: enum { MISSING; REGULAR; BLOCK; }
GL_Uniform_Buffer_Field :: struct {
    buffer:GL_Buffer_Handle;
    buffer_generation:u64;
    offset, array_stride, matrix_stride:s32;
    row_major:bool;
    byte_size:s64;
}
GL_Uniform_Binding_Destination :: union storage:GL_Uniform_Binding_Storage {
    .MISSING ,, missing:bool;
    .REGULAR ,, location:s32 = -1;
    .BLOCK ,, field:GL_Uniform_Buffer_Field;
}
GL_Uniform_Binding_Reference :: struct {
    using destination:GL_Uniform_Binding_Destination;
    element_count:s32;
    // Zero means this reference has not been associated with a shader program yet.
    // Generated sampler setup uses this to detect first initialization; rebinding
    // stores the actual program handle so later refreshes preserve sampler units.
    program:GL_Shader_Program_Handle;
    share_group, program_generation, link_revision:u64;
}
GL_Uniform_Binding_Metadata :: struct {
    name:string;
    using reference:GL_Uniform_Binding_Reference;
}

// A genuine native location is available only for ordinary uniforms. A block
// byte offset never masquerades as a glUniform location.
gl_native_uniform_location :: (binding:GL_Uniform_Binding($T))->GL_Uniform_Location(T) {
    if binding.reference.storage!=.REGULAR return .{};
    return .{binding.reference.location};
}

gl_get_uniform_binding :: ($Value:Type,program:GL_Shader_Program_Handle,name:string)->GL_Uniform_Binding(Value) {
    metadata:=uniform_binding_metadata(program,name);
    if !metadata return .{};
    return .{reference=metadata.reference};
}
// Arrays of caches need the missing native-location sentinel even for elements
// optimized out by the driver. The remaining reference is the MISSING default.
unqueried_uniform_binding_array :: ($Array:Type)->Array {
    bindings:Array;
    for *binding:bindings {
        #if type_info(type_of(binding.*)).type==.ARRAY binding.*=unqueried_uniform_binding_array(type_of(binding.*));
        else binding.reference.storage=.MISSING;
    }
    return bindings;
}

gl_uniform_binding_is_valid :: (binding:GL_Uniform_Binding($Value))->bool {
    return binding.reference.storage!=.MISSING;
}

// The payload type does not prove ownership or liveness. Bindings are scoped
// to one program link and share group; no raw location is reused across links.
gl_uniform_binding_is_current :: (program:GL_Shader_Program_Handle,binding:GL_Uniform_Binding($T))->bool {
    if !gl_state || !gl_state.shared_objects return false;
    metadata:=binding.reference;
    if gl_state.shared_objects.identity!=metadata.share_group || metadata.program!=program return false;
    object:=gl_find_program_object_state(program);
    if !object || !object.linked || metadata.program_generation!=object.generation ||
       !object.uniform_storage || metadata.link_revision!=object.uniform_storage.link_revision return false;
    if metadata.storage==.BLOCK {
        if buffer_object_generation(metadata.field.buffer)!=metadata.field.buffer_generation return false;
        for buffer:gl_state.shared_objects.buffers if buffer.buffer==metadata.field.buffer {
            if buffer.mapped || buffer.size<metadata.field.byte_size return false;
            break;
        }
    }
    return true;
}

gl_set_uniform_binding :: (program:GL_Shader_Program_Handle,binding:GL_Uniform_Binding($T),value:T)->bool {
    metadata:=binding.reference;
    if metadata.storage==.MISSING && metadata.program==0 return true; // Unqueried/missing cache.
    if !gl_uniform_binding_is_current(program,binding) {
        log_error("Uniform binding belongs to another program, link or resource lifetime.");return false;
    }
    if metadata.storage==.MISSING return true; // Optimized-out uniform.
    #if type_info(T).type==.ARRAY {
        if value.count<0 || value.count>metadata.element_count {log_error("Uniform array exceeds the linked declaration.");return false;}
    }
    if metadata.storage==.REGULAR {
        gl_bind_shader_program_for_scope(program);
        gl_set_uniform_on_bound_shader_program(gl_native_uniform_location(binding),value);return true;
    }
    if metadata.storage!=.BLOCK {log_error("Unsupported uniform storage destination.");return false;}
    if buffer_object_generation(metadata.field.buffer)!=metadata.field.buffer_generation {
        log_error("Uniform block buffer was deleted or reused.");return false;
    }
    #if T==GL_Texture_Unit {
        log_error("Sampler uniform bindings must use the regular uniform block.");return false;
    }
    changes:=gl_start_state_recording();defer gl_restore_state_changes(changes);
    gl_bind_buffer_to_binding_target(GL_UNIFORM_BUFFER,metadata.field.buffer);
    #if type_info(T).type==.ARRAY {
        Element :: type_of(value.data.*);
        if value.count==0 return true;
        if metadata.field.array_stride<=0 {log_error("Uniform binding is not a reflected array.");return false;}
        push_allocator(temp);
        count:=cast(s64)value.count;
        if count<0 || count>0x7fffffff {log_error("Uniform array count is out of range.");return false;}
        bytes:=count*metadata.field.array_stride;
        if bytes>metadata.field.byte_size-metadata.field.offset {log_error("Uniform array exceeds its block allocation.");return false;}
        packed:=NewArray(bytes,u8);
        for element,index:value uniform_pack_value(packed.data+index*metadata.field.array_stride,element,*metadata.field);
        gl_update_subdata_in_buffer_bound_to_binding_target(GL_UNIFORM_BUFFER,metadata.field.offset,bytes,packed.data);
    } else {
        push_allocator(temp);packed:[64]u8;
        bytes:=uniform_pack_value(packed.data,value,*metadata.field);
        if bytes>metadata.field.byte_size-metadata.field.offset {log_error("Uniform value exceeds its block allocation.");return false;}
        gl_update_subdata_in_buffer_bound_to_binding_target(GL_UNIFORM_BUFFER,metadata.field.offset,bytes,packed.data);
    }
    return true;
}

// Draw wrappers call this for the currently bound program. Managed UBOs are
// program resources; rebinding them also works for raw/manual rendering paths.
// These ordinary binding mutations participate in ambient recording.
gl_bind_program_uniform_storage :: (program:GL_Shader_Program_Handle)->bool {
    if !gl_state return false;
    object:=gl_find_program_object_state(program);
    if !object || !object.uniform_storage return true;
    for block:object.uniform_storage.blocks {
        if !block.buffer continue;
        if buffer_object_generation(block.buffer)!=block.generation {
            log_error("Uniform block buffer was deleted; draw skipped instead of reviving its name.");return false;
        }
        point:=block.binding_point;
        for reflected:object.uniform_blocks if reflected.name==block.name {point=reflected.binding_point;break;}
        gl_bind_buffer_to_indexed_binding_point_of_binding_target(GL_UNIFORM_BUFFER,point,block.buffer);
    }
    return true;
}

gl_upload_matrix_array_to_bound_shader_program :: (name:string,values:[]Matrix4)->bool {
    binding:=gl_get_uniform_binding([]Matrix4,gl_state.bound_shader_program,name);
    return gl_set_uniform_binding(gl_state.bound_shader_program,binding,values);
}

// Called after linking; every block's native reflected layout is authoritative.
gl_install_uniform_storage :: (program:GL_Shader_Program_Handle,storage:*GL_Uniform_Storage)->bool {
    object:=gl_find_program_object_state(program);if !object || !storage.success return false;
    changes:=gl_start_state_recording();defer gl_restore_state_changes(changes);
    storage.link_revision+=1;
    table_reset(*storage.binding_cache);
    { push_allocator(storage.allocator);
      for metadata:storage.bindings {free(metadata.name.data);free(metadata);}
      array_reset(*storage.bindings);
    }
    for *block:storage.blocks {
        index:=gl_get_uniform_block_index_in_shader_program(program,temp_c_string(block.name));
        if cast(u32)index==0xffffffff continue; // Entire block was optimized out.
        size:s32;glGetActiveUniformBlockiv(cast(GLuint)program,cast(u32)index,GL_UNIFORM_BLOCK_DATA_SIZE,*size);
        if size<0 || size>storage.limits.block_bytes || size>gl_state.limits.max_uniform_block_size {
            log_error("Reflected uniform block % exceeds the selected allocation budget.",block.name);return false;
        }
        gl_bind_uniform_block_in_shader_program(program,index,block.binding_point);
        if !block.buffer {
            block.buffer=gl_create_buffer();block.generation=buffer_object_generation(block.buffer);
            gl_bind_buffer_to_binding_target(GL_UNIFORM_BUFFER,block.buffer);
            zeros:=NewArray(size,u8,,allocator=temp);
            gl_allocate_storage_for_buffer_bound_to_binding_target(GL_UNIFORM_BUFFER,size,zeros.data,GL_DYNAMIC_DRAW);
        }
        block.byte_size=size;
    }
    object=gl_find_program_object_state(program);object.uniform_storage=storage;
    return true;
}

gl_deinit_uniform_storage :: (storage:*GL_Uniform_Storage,delete_buffers:bool=true) {
    if !storage return;
    push_allocator(storage.allocator);
    for block:storage.blocks {if delete_buffers && block.buffer!=0 && buffer_object_generation(block.buffer)==block.generation gl_delete_buffer(block.buffer);if block.name.data free(block.name.data);}
    for source:storage.sources if source.data free(source.data);
    for field:storage.fields {if field.name.data free(field.name.data);if field.declaration.data free(field.declaration.data);}
    for metadata:storage.bindings {if metadata.name.data free(metadata.name.data);free(metadata);}
    deinit(*storage.binding_cache);array_free(storage.bindings);array_free(storage.fields);array_free(storage.blocks);
    if storage.error.data free(storage.error.data);
    storage.*=.{};
}

// A basic array has one reflected UBO field. glGetActiveUniformsiv reports its
// base offset even when queried with a nonzero subscript; derive that element's
// offset using the reflected stride. Ordinary locations are queried by name.
gl_get_uniform_array_element_binding :: ($T:Type,program:GL_Shader_Program_Handle,name:string,index:s32)->GL_Uniform_Binding(T) {
    base:=gl_get_uniform_binding([]T,program,name);
    if base.reference.storage!=.BLOCK return gl_get_uniform_binding(T,program,tprint("%[%]",name,index));
    if index<0 || index>=base.reference.element_count || base.reference.field.array_stride<=0 {
        log_error("Uniform array element is outside its linked declaration.");return .{};
    }
    result:GL_Uniform_Binding(T)=.{reference=base.reference};
    result.reference.element_count=1;
    result.reference.field.offset+=index*base.reference.field.array_stride;
    return result;
}

#scope_module
uniform_binding_metadata :: (program:GL_Shader_Program_Handle,name:string)->*GL_Uniform_Binding_Metadata {
    object:=gl_find_program_object_state(program);if !object return null;
    storage:=object.uniform_storage;
    if !storage {
        push_allocator(gl_state.shared_objects.allocator);
        storage=New(GL_Uniform_Storage);storage.allocator=context.allocator;storage.success=true;
        storage.link_revision=1;object.uniform_storage=storage;
    }
    cached:=table_find_pointer(*storage.binding_cache,name);if cached return cached.*;
    push_allocator(storage.allocator);
    metadata:=New(GL_Uniform_Binding_Metadata);metadata.name=copy_string(name);
    metadata.share_group=gl_state.shared_objects.identity;
    metadata.program=program;metadata.program_generation=object.generation;metadata.link_revision=storage.link_revision;
    location:=gl_get_uniform_location_in_shader_program(program,temp_c_string(name));
    if location>=0 {metadata.storage=.REGULAR;metadata.location=location;}
    name_pointer_for_size:=temp_c_string(name);size_index:u32;
    glGetUniformIndices(cast(GLuint)program,1,*name_pointer_for_size,*size_index);
    if size_index!=0xffffffff glGetActiveUniformsiv(cast(GLuint)program,1,*size_index,GL_UNIFORM_SIZE,*metadata.element_count);
    if location<0 {
        name_pointer:=temp_c_string(name);index:u32;
        glGetUniformIndices(cast(GLuint)program,1,*name_pointer,*index);
        if index==0xffffffff {
            name_pointer=temp_c_string(tprint("%[0]",name));
            glGetUniformIndices(cast(GLuint)program,1,*name_pointer,*index);
        }
        if index!=0xffffffff {
            glGetActiveUniformsiv(cast(GLuint)program,1,*index,GL_UNIFORM_SIZE,*metadata.element_count);
            block_index:s32;glGetActiveUniformsiv(cast(GLuint)program,1,*index,GL_UNIFORM_BLOCK_INDEX,*block_index);
            if block_index>=0 {
                entry:=gl_find_program_object_state(program);
                if block_index<entry.uniform_blocks.count {
                    native:=entry.uniform_blocks[block_index];
                    for block:storage.blocks if block.name==native.name {
                        metadata.storage=.BLOCK;metadata.field.buffer=block.buffer;metadata.field.buffer_generation=block.generation;metadata.field.byte_size=block.byte_size;
                        glGetActiveUniformsiv(cast(GLuint)program,1,*index,GL_UNIFORM_OFFSET,*metadata.field.offset);
                        glGetActiveUniformsiv(cast(GLuint)program,1,*index,GL_UNIFORM_ARRAY_STRIDE,*metadata.field.array_stride);
                        glGetActiveUniformsiv(cast(GLuint)program,1,*index,GL_UNIFORM_MATRIX_STRIDE,*metadata.field.matrix_stride);
                        row_major:s32;glGetActiveUniformsiv(cast(GLuint)program,1,*index,GL_UNIFORM_IS_ROW_MAJOR,*row_major);metadata.field.row_major=row_major!=0;
                    }
                }
            }
        }
    }
    // Reflection may shorten a regular array to its last active element.
    // The source declaration is the capacity contract for whole-array uploads.
    for field:storage.fields if field.name==name && field.array_count>0 metadata.element_count=cast(s32)field.array_count;
    array_add(*storage.bindings,metadata);table_add(*storage.binding_cache,metadata.name,metadata);return metadata;
}

uniform_pack_value :: (destination:*u8,value:$T,metadata:*GL_Uniform_Buffer_Field)->s64 {
    #if T==bool {number:=cast(s32)value;memcpy(destination,*number,4);return 4;}
    else #if T==GL_Texture_Unit {return 0;}
    else #if T==Matrix3 || T==Matrix4 {
        N := ifx T==Matrix3 then 3 else 4;
        for major:0..N-1 for minor:0..N-1 {
            scalar:=ifx metadata.row_major then value.coef[major][minor] else value.coef[minor][major];
            memcpy(destination+major*metadata.matrix_stride+minor*4,*scalar,4);
        }
        return N*metadata.matrix_stride;
    } else #if T==float32 || T==s32 || T==u32 || T==Vector2 || T==Vector3 || T==Vector4 {
        memcpy(destination,*value,size_of(T));return size_of(T);
    } else {
        #assert false,"Unsupported uniform-block value type; sampler uniforms cannot use block storage.";
    }
}
