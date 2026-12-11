GL_Shader_Object_State :: struct {
    shader: GL_Shader_Handle;
    stage: GLenum;
    delete_requested, compiled: bool;
    source, information_log: string;
    source_length, information_log_length: s32;
}

GL_Active_Attribute_State :: struct {
    name: string;
    kind: GLenum;
    array_length: s32;
    location: GL_Vertex_Attribute_Location;
}

GL_Active_Uniform_State :: struct {
    name: string;
    kind: GLenum;
    array_length, components: s32;
    // Runtime reflection indices, not locations accepted by the typed setters.
    locations: [..]s32;
    block_index: GL_Uniform_Block_Index;
    offset, array_stride, matrix_stride: s32;
    row_major: bool;
    values_available: bool;
    // Exactly one representation applies according to kind. Matrices use
    // native glGetUniform column-major order; block bytes belong to their UBO.
    floating: [..]float32;
    signed: [..]s32;
    unsigned: [..]u32;
    sampler_units: [..]GL_Texture_Unit;
}

GL_Uniform_Block_State :: struct {
    name: string;
    binding_point: GL_Buffer_Binding_Point;
    byte_size: s32;
    active_uniform_indices: [..]u32;
    referenced_by_vertex_shader, referenced_by_geometry_shader, referenced_by_fragment_shader: bool;
}

GL_Transform_Feedback_Varying_State :: struct {
    name: string;
    kind: GLenum;
    array_length: s32;
}

GL_Program_Name_Binding :: struct {
    name: string;
    location: u32;
    color_index: u32;
}

GL_Program_Object_State :: struct {
    uniform_storage:*GL_Uniform_Storage;
    program: GL_Shader_Program_Handle;
    generation: u64;
    delete_requested, linked, validated, reflection_available: bool;
    information_log: string;
    attached_shaders: [..]GL_Shader_Handle;
    attributes: [..]GL_Active_Attribute_State;
    uniforms: [..]GL_Active_Uniform_State;
    uniform_blocks: [..]GL_Uniform_Block_State;
    feedback_varyings: [..]GL_Transform_Feedback_Varying_State;
    feedback_buffer_mode: GLenum;
    geometry_vertices_out: s32;
    geometry_input_type, geometry_output_type: GLenum;
    // Pre-link requests cannot be enumerated on an imported GL 3.3 program.
    binding_requests_known: bool;
    requested_attributes: [..]GL_Program_Name_Binding;
    requested_fragment_outputs: [..]GL_Program_Name_Binding;
    requested_feedback_varyings: [..]string;
    requested_feedback_buffer_mode: GLenum;
}

gl_bind_vertex_attribute_name :: (program:GL_Shader_Program_Handle,index:GL_Vertex_Attribute_Location,name:string) {
    push_allocator(gl_state.shared_objects.allocator);
    object:=gl_find_program_object_state(program);
    if !object || index<0 || cast(s32)index>=gl_state.limits.max_vertex_attribs || starts_with(name,"gl_") return;
    glBindAttribLocation(cast(GLuint)program,cast(GLuint)index,temp_c_string(name));
    record_program_name_binding(*object.requested_attributes,name,cast(u32)index,0);
}

gl_bind_fragment_output_name :: (program:GL_Shader_Program_Handle,color:u32,name:string,color_index:u32=0) {
    push_allocator(gl_state.shared_objects.allocator);
    object:=gl_find_program_object_state(program);
    if !object || color>=cast(u32)gl_state.limits.max_draw_buffers || color_index>1 || starts_with(name,"gl_") return;
    if color_index==1 && color>=cast(u32)gl_state.limits.max_dual_source_draw_buffers return;
    glBindFragDataLocationIndexed(cast(GLuint)program,color,color_index,temp_c_string(name));
    record_program_name_binding(*object.requested_fragment_outputs,name,color,color_index);
}

gl_set_transform_feedback_varying_names :: (program:GL_Shader_Program_Handle,names:[]string,interleaved:bool) {
    push_allocator(gl_state.shared_objects.allocator);
    object:=gl_find_program_object_state(program);if !object return;
    if !interleaved && names.count>gl_state.limits.max_transform_feedback_separate_attribs return;
    mode:=cast(GLenum)(ifx interleaved then GL_INTERLEAVED_ATTRIBS else GL_SEPARATE_ATTRIBS);
    {
        push_allocator(temp);pointers:=NewArray(names.count,*GLchar);
        for name,index:names pointers[index]=cast(*GLchar)temp_c_string(name);
        glTransformFeedbackVaryings(cast(GLuint)program,cast(GLsizei)names.count,pointers.data,mode);
    }
    for name:object.requested_feedback_varyings free(name.data);
    array_reset(*object.requested_feedback_varyings);
    for name:names array_add(*object.requested_feedback_varyings,copy_string(name));
    object.requested_feedback_buffer_mode=mode;
}

gl_find_program_object_state :: (program: GL_Shader_Program_Handle) -> *GL_Program_Object_State {
    for *object:gl_state.shared_objects.programs if object.program==program return object;
    return null;
}

gl_validate_shader_program :: (program: GL_Shader_Program_Handle) {
    glValidateProgram(cast(GLuint)program);
    capture_program_object(program,true);
}

gl_detach_shader_from_program :: (program:GL_Shader_Program_Handle, shader:GL_Shader_Handle) {
    glDetachShader(cast(GLuint)program,cast(GLuint)shader);
    capture_program_object(program,true);
    capture_shader_object(shader);
}

#scope_module

capture_shader_object :: (shader:GL_Shader_Handle) {
    push_allocator(gl_state.shared_objects.allocator);
    if shader==0 return;
    entry:*GL_Shader_Object_State;
    for *object:gl_state.shared_objects.shaders if object.shader==shader {entry=object;break;}
    if !glIsShader(cast(GLuint)shader) {
        for *object,index:gl_state.shared_objects.shaders if object.shader==shader {
            if object.source.data free(object.source.data);if object.information_log.data free(object.information_log.data);
            array_ordered_remove_by_index(*gl_state.shared_objects.shaders,index);break;
        }
        return;
    }
    if !entry {array_add(*gl_state.shared_objects.shaders,.{shader=shader});entry=*gl_state.shared_objects.shaders[gl_state.shared_objects.shaders.count-1];}
    value:GLint;
    glGetShaderiv(cast(GLuint)shader,GL_SHADER_TYPE,cast(*GLint)*entry.stage);
    glGetShaderiv(cast(GLuint)shader,GL_DELETE_STATUS,*value);entry.delete_requested=value!=0;
    glGetShaderiv(cast(GLuint)shader,GL_COMPILE_STATUS,*value);entry.compiled=value!=0;
    if entry.source.data free(entry.source.data);if entry.information_log.data free(entry.information_log.data);
    glGetShaderiv(cast(GLuint)shader,GL_SHADER_SOURCE_LENGTH,*value);
    entry.source_length=value;
    bytes:=NewArray(max(value,1),u8);written:GLsizei;
    glGetShaderSource(cast(GLuint)shader,cast(GLsizei)bytes.count,*written,cast(*GLchar)bytes.data);
    entry.source=.{data=bytes.data,count=cast(int)written};
    glGetShaderiv(cast(GLuint)shader,GL_INFO_LOG_LENGTH,*value);
    entry.information_log_length=value;
    bytes=NewArray(max(value,1),u8);
    glGetShaderInfoLog(cast(GLuint)shader,cast(GLsizei)bytes.count,*written,cast(*GLchar)bytes.data);
    entry.information_log=.{data=bytes.data,count=cast(int)written};
}

deinit_program_reflection :: (entry:*GL_Program_Object_State) {
    for *attribute:entry.attributes if attribute.name.data free(attribute.name.data);
    array_reset(*entry.attributes);
    for *uniform:entry.uniforms {
        if uniform.name.data free(uniform.name.data);
        array_free(uniform.locations);array_free(uniform.floating);array_free(uniform.signed);array_free(uniform.unsigned);array_free(uniform.sampler_units);
    }
    array_reset(*entry.uniforms);
    for *block:entry.uniform_blocks {if block.name.data free(block.name.data);array_free(block.active_uniform_indices);}
    array_reset(*entry.uniform_blocks);
    for varying:entry.feedback_varyings if varying.name.data free(varying.name.data);
    array_reset(*entry.feedback_varyings);
    entry.geometry_vertices_out=0;entry.geometry_input_type=0;entry.geometry_output_type=0;
}

deinit_program_object :: (entry:*GL_Program_Object_State,delete_managed_buffers:bool=true) {
    if entry.uniform_storage {gl_deinit_uniform_storage(entry.uniform_storage,delete_managed_buffers);free(entry.uniform_storage);entry.uniform_storage=null;}
    deinit_program_reflection(entry);
    if entry.information_log.data free(entry.information_log.data);
    array_free(entry.attached_shaders);
    for binding:entry.requested_attributes free(binding.name.data);
    for binding:entry.requested_fragment_outputs free(binding.name.data);
    for name:entry.requested_feedback_varyings free(name.data);
    array_free(entry.requested_attributes);array_free(entry.requested_fragment_outputs);array_free(entry.requested_feedback_varyings);
}

record_program_name_binding :: (bindings:*[..]GL_Program_Name_Binding,name:string,location:u32,color_index:u32) {
    for *binding:bindings.* if binding.name==name {binding.location=location;binding.color_index=color_index;return;}
    array_add(bindings,.{name=copy_string(name),location=location,color_index=color_index});
}

capture_program_object :: (program:GL_Shader_Program_Handle,force:bool=false) {
    push_allocator(gl_state.shared_objects.allocator);
    if program==0 return;
    entry:=gl_find_program_object_state(program);
    if !glIsProgram(cast(GLuint)program) {
        for *object,index:gl_state.shared_objects.programs if object.program==program {
            deinit_program_object(object);array_ordered_remove_by_index(*gl_state.shared_objects.programs,index);break;
        }
        prune_deleted_shaders();
        return;
    }
    if entry && !force return;
    if !entry {array_add(*gl_state.shared_objects.programs,.{program=program,generation=next_shared_resource_generation()});entry=*gl_state.shared_objects.programs[gl_state.shared_objects.programs.count-1];}
    p:=cast(GLuint)program;
    value:GLint;
    glGetProgramiv(p,GL_DELETE_STATUS,*value);entry.delete_requested=value!=0;
    glGetProgramiv(p,GL_LINK_STATUS,*value);entry.linked=value!=0;
    glGetProgramiv(p,GL_VALIDATE_STATUS,*value);entry.validated=value!=0;
    glGetProgramiv(p,GL_INFO_LOG_LENGTH,*value);
    if entry.information_log.data free(entry.information_log.data);
    bytes:=NewArray(max(value,1),u8);written:GLsizei;
    glGetProgramInfoLog(p,cast(GLsizei)bytes.count,*written,cast(*GLchar)bytes.data);
    entry.information_log=.{data=bytes.data,count=cast(int)written};
    glGetProgramiv(p,GL_ATTACHED_SHADERS,*value);array_resize(*entry.attached_shaders,value);
    if value>0 glGetAttachedShaders(p,cast(GLsizei)value,null,cast(*GLuint)entry.attached_shaders.data);
    for shader:entry.attached_shaders capture_shader_object(shader);
    entry.reflection_available=entry.linked;
    if !entry.linked return;
    deinit_program_reflection(entry);
    count,maximum:GLint;
    glGetProgramiv(p,GL_ACTIVE_ATTRIBUTE_MAX_LENGTH,*maximum);glGetProgramiv(p,GL_ACTIVE_ATTRIBUTES,*count);
    for index:0..count-1 {
        item:GL_Active_Attribute_State;
        name:=NewArray(max(maximum,1),u8);
        glGetActiveAttrib(p,cast(GLuint)index,cast(GLsizei)name.count,*written,*item.array_length,*item.kind,cast(*GLchar)name.data);
        item.name=.{data=name.data,count=cast(int)written};
        item.location=cast(GL_Vertex_Attribute_Location)glGetAttribLocation(p,cast(*GLchar)name.data);
        array_add(*entry.attributes,item);
    }
    glGetProgramiv(p,GL_ACTIVE_UNIFORM_MAX_LENGTH,*maximum);glGetProgramiv(p,GL_ACTIVE_UNIFORMS,*count);
    for index:0..count-1 {
        item:GL_Active_Uniform_State;
        name:=NewArray(max(maximum,1),u8);
        glGetActiveUniform(p,cast(GLuint)index,cast(GLsizei)name.count,*written,*item.array_length,*item.kind,cast(*GLchar)name.data);
        item.name=.{data=name.data,count=cast(int)written};uniform_index:=cast(GLuint)index;
        glGetActiveUniformsiv(p,1,*uniform_index,GL_UNIFORM_BLOCK_INDEX,cast(*GLint)*item.block_index);
        glGetActiveUniformsiv(p,1,*uniform_index,GL_UNIFORM_OFFSET,*item.offset);
        glGetActiveUniformsiv(p,1,*uniform_index,GL_UNIFORM_ARRAY_STRIDE,*item.array_stride);
        glGetActiveUniformsiv(p,1,*uniform_index,GL_UNIFORM_MATRIX_STRIDE,*item.matrix_stride);
        glGetActiveUniformsiv(p,1,*uniform_index,GL_UNIFORM_IS_ROW_MAJOR,*value);item.row_major=value!=0;
        array_resize(*item.locations,item.array_length);
        for *location,element:item.locations {
            element_name:=uniform_element_name(item.name,element,item.array_length);
            location.*=glGetUniformLocation(p,cast(*GLchar)temp_c_string(element_name));
        }
        capture_uniform_values(program,*item);
        array_add(*entry.uniforms,item);
    }
    glGetProgramiv(p,GL_ACTIVE_UNIFORM_BLOCK_MAX_NAME_LENGTH,*maximum);glGetProgramiv(p,GL_ACTIVE_UNIFORM_BLOCKS,*count);
    for index:0..count-1 {
        item:GL_Uniform_Block_State;block_index:=cast(GLuint)index;
        name:=NewArray(max(maximum,1),u8);
        glGetActiveUniformBlockName(p,block_index,cast(GLsizei)name.count,*written,cast(*GLchar)name.data);
        item.name=.{data=name.data,count=cast(int)written};
        glGetActiveUniformBlockiv(p,block_index,GL_UNIFORM_BLOCK_BINDING,cast(*GLint)*item.binding_point);
        glGetActiveUniformBlockiv(p,block_index,GL_UNIFORM_BLOCK_DATA_SIZE,*item.byte_size);
        glGetActiveUniformBlockiv(p,block_index,GL_UNIFORM_BLOCK_ACTIVE_UNIFORMS,*value);array_resize(*item.active_uniform_indices,value);
        if value>0 glGetActiveUniformBlockiv(p,block_index,GL_UNIFORM_BLOCK_ACTIVE_UNIFORM_INDICES,cast(*GLint)item.active_uniform_indices.data);
        glGetActiveUniformBlockiv(p,block_index,GL_UNIFORM_BLOCK_REFERENCED_BY_VERTEX_SHADER,*value);item.referenced_by_vertex_shader=value!=0;
        glGetActiveUniformBlockiv(p,block_index,GL_UNIFORM_BLOCK_REFERENCED_BY_GEOMETRY_SHADER,*value);item.referenced_by_geometry_shader=value!=0;
        glGetActiveUniformBlockiv(p,block_index,GL_UNIFORM_BLOCK_REFERENCED_BY_FRAGMENT_SHADER,*value);item.referenced_by_fragment_shader=value!=0;
        array_add(*entry.uniform_blocks,item);
    }
    glGetProgramiv(p,GL_TRANSFORM_FEEDBACK_BUFFER_MODE,cast(*GLint)*entry.feedback_buffer_mode);
    glGetProgramiv(p,GL_TRANSFORM_FEEDBACK_VARYING_MAX_LENGTH,*maximum);glGetProgramiv(p,GL_TRANSFORM_FEEDBACK_VARYINGS,*count);
    for index:0..count-1 {
        item:GL_Transform_Feedback_Varying_State;
        name:=NewArray(max(maximum,1),u8);
        glGetTransformFeedbackVarying(p,cast(GLuint)index,cast(GLsizei)name.count,*written,cast(*GLsizei)*item.array_length,*item.kind,cast(*GLchar)name.data);
        item.name=.{data=name.data,count=cast(int)written};array_add(*entry.feedback_varyings,item);
    }
    for shader:entry.attached_shaders {
        stage:GLint;glGetShaderiv(cast(GLuint)shader,GL_SHADER_TYPE,*stage);
        if stage==GL_GEOMETRY_SHADER {
            glGetProgramiv(p,GL_GEOMETRY_VERTICES_OUT,*entry.geometry_vertices_out);
            glGetProgramiv(p,GL_GEOMETRY_INPUT_TYPE,cast(*GLint)*entry.geometry_input_type);
            glGetProgramiv(p,GL_GEOMETRY_OUTPUT_TYPE,cast(*GLint)*entry.geometry_output_type);
        }
    }
}

prune_deleted_shaders :: () {
    index:int;
    while index<gl_state.shared_objects.shaders.count {
        entry:=gl_state.shared_objects.shaders[index];
        if entry.delete_requested && !glIsShader(cast(GLuint)entry.shader) capture_shader_object(entry.shader);
        else index+=1;
    }
}

uniform_element_name :: (name:string,index:int,count:s32) -> string {
    if count<=1 return name;
    last:int=-1;
    for byte,offset:name if byte==#char "[" && offset+2<name.count && name[offset+1]==#char "0" && name[offset+2]==#char "]" last=offset;
    if last<0 return tprint("%[%]",name,index);
    return tprint("%[%]%",string.{data=name.data,count=last},index,string.{data=name.data+last+3,count=name.count-last-3});
}

capture_uniform_write :: (location:s32) {
    if location<0 return;
    program:=gl_find_program_object_state(gl_state.bound_shader_program);
    if !program || !program.reflection_available return;
    for *uniform:program.uniforms for item:uniform.locations if item==location {
        capture_uniform_values(program.program,uniform);return;
    }
}

capture_uniform_values :: (program:GL_Shader_Program_Handle,uniform:*GL_Active_Uniform_State) {
    push_allocator(gl_state.shared_objects.allocator);
    components,storage:=uniform_value_layout(uniform.kind);
    uniform.components=components;
    uniform.values_available=uniform.block_index==GL_INVALID_INDEX && components>0;
    if !uniform.values_available return;
    count:=cast(int)uniform.array_length*components;
    if storage==0 array_resize(*uniform.floating,count);
    else if storage==1 array_resize(*uniform.signed,count);
    else if storage==2 array_resize(*uniform.unsigned,count);
    else array_resize(*uniform.sampler_units,count);
    for location,index:uniform.locations if location>=0 {
        offset:=index*components;
        if storage==0 glGetUniformfv(cast(GLuint)program,location,*uniform.floating[offset]);
        else if storage==1 glGetUniformiv(cast(GLuint)program,location,*uniform.signed[offset]);
        else if storage==2 glGetUniformuiv(cast(GLuint)program,location,*uniform.unsigned[offset]);
        else glGetUniformiv(cast(GLuint)program,location,cast(*GLint)*uniform.sampler_units[offset]);
    }
}

uniform_value_layout :: (kind:GLenum) -> (components:s32,storage:s32) {
    if kind == {
        case GL_FLOAT; return 1,0;
        case GL_FLOAT_VEC2; return 2,0;
        case GL_FLOAT_VEC3; return 3,0;
        case GL_FLOAT_VEC4; #through;
        case GL_FLOAT_MAT2; return 4,0;
        case GL_FLOAT_MAT3; return 9,0;
        case GL_FLOAT_MAT4; return 16,0;
        case GL_FLOAT_MAT2x3; #through;
        case GL_FLOAT_MAT3x2; return 6,0;
        case GL_FLOAT_MAT2x4; #through;
        case GL_FLOAT_MAT4x2; return 8,0;
        case GL_FLOAT_MAT3x4; #through;
        case GL_FLOAT_MAT4x3; return 12,0;
        case GL_INT; #through;
        case GL_BOOL; return 1,1;
        case GL_INT_VEC2; #through;
        case GL_BOOL_VEC2; return 2,1;
        case GL_INT_VEC3; #through;
        case GL_BOOL_VEC3; return 3,1;
        case GL_INT_VEC4; #through;
        case GL_BOOL_VEC4; return 4,1;
        case GL_UNSIGNED_INT; return 1,2;
        case GL_UNSIGNED_INT_VEC2; return 2,2;
        case GL_UNSIGNED_INT_VEC3; return 3,2;
        case GL_UNSIGNED_INT_VEC4; return 4,2;
        case GL_SAMPLER_1D; #through;
        case GL_SAMPLER_2D; #through;
        case GL_SAMPLER_3D; #through;
        case GL_SAMPLER_CUBE; #through;
        case GL_SAMPLER_1D_SHADOW; #through;
        case GL_SAMPLER_2D_SHADOW; #through;
        case GL_SAMPLER_1D_ARRAY; #through;
        case GL_SAMPLER_2D_ARRAY; #through;
        case GL_SAMPLER_1D_ARRAY_SHADOW; #through;
        case GL_SAMPLER_2D_ARRAY_SHADOW; #through;
        case GL_SAMPLER_2D_MULTISAMPLE; #through;
        case GL_SAMPLER_2D_MULTISAMPLE_ARRAY; #through;
        case GL_SAMPLER_CUBE_SHADOW; #through;
        case GL_SAMPLER_BUFFER; #through;
        case GL_SAMPLER_2D_RECT; #through;
        case GL_SAMPLER_2D_RECT_SHADOW; #through;
        case GL_SAMPLER_CUBE_MAP_ARRAY; #through;
        case GL_SAMPLER_CUBE_MAP_ARRAY_SHADOW; #through;
        case GL_INT_SAMPLER_1D; #through;
        case GL_INT_SAMPLER_2D; #through;
        case GL_INT_SAMPLER_3D; #through;
        case GL_INT_SAMPLER_CUBE; #through;
        case GL_INT_SAMPLER_1D_ARRAY; #through;
        case GL_INT_SAMPLER_2D_ARRAY; #through;
        case GL_INT_SAMPLER_2D_MULTISAMPLE; #through;
        case GL_INT_SAMPLER_2D_MULTISAMPLE_ARRAY; #through;
        case GL_INT_SAMPLER_BUFFER; #through;
        case GL_INT_SAMPLER_2D_RECT; #through;
        case GL_INT_SAMPLER_CUBE_MAP_ARRAY; #through;
        case GL_UNSIGNED_INT_SAMPLER_1D; #through;
        case GL_UNSIGNED_INT_SAMPLER_2D; #through;
        case GL_UNSIGNED_INT_SAMPLER_3D; #through;
        case GL_UNSIGNED_INT_SAMPLER_CUBE; #through;
        case GL_UNSIGNED_INT_SAMPLER_1D_ARRAY; #through;
        case GL_UNSIGNED_INT_SAMPLER_2D_ARRAY; #through;
        case GL_UNSIGNED_INT_SAMPLER_2D_MULTISAMPLE; #through;
        case GL_UNSIGNED_INT_SAMPLER_2D_MULTISAMPLE_ARRAY; #through;
        case GL_UNSIGNED_INT_SAMPLER_BUFFER; #through;
        case GL_UNSIGNED_INT_SAMPLER_2D_RECT; #through;
        case GL_UNSIGNED_INT_SAMPLER_CUBE_MAP_ARRAY; return 1,3;
    }
    return 0,0;
}
