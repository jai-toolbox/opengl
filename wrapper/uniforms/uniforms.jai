// OpenGL object names and indices have separate namespaces. A location is scoped
// to one link of a program. Its type does not track that lifetime.
// Value is the compile-time payload type; only the numeric location is stored.
GL_Uniform_Location :: struct(Value: Type) {
    value: s32 = -1;
}

GL_Uniform_Block_Index :: #type,distinct u32;

gl_get_uniform_block_index_in_shader_program :: (
    shader_program: GL_Shader_Program_Handle,
    uniform_block_name: *GLchar,
) -> GL_Uniform_Block_Index {
    return cast(GL_Uniform_Block_Index) glGetUniformBlockIndex(cast(GLuint) shader_program, uniform_block_name);
}

gl_bind_uniform_block_in_shader_program :: (
    shader_program: GL_Shader_Program_Handle,
    uniform_block_index: GL_Uniform_Block_Index,
    binding_point: GL_Buffer_Binding_Point,
) {
    glUniformBlockBinding(
        cast(GLuint) shader_program,
        cast(GLuint) uniform_block_index,
        cast(GLuint) binding_point,
    );
    entry:=gl_find_program_object_state(shader_program);
    if entry && cast(u32)uniform_block_index<entry.uniform_blocks.count {
        glGetActiveUniformBlockiv(cast(GLuint)shader_program,cast(u32)uniform_block_index,GL_UNIFORM_BLOCK_BINDING,
                                 cast(*GLint)*entry.uniform_blocks[cast(u32)uniform_block_index].binding_point);
    }
}

// Generated fixed-size caches start with the same -1 sentinel as a missing GL uniform.
unqueried_uniform_location_array :: ($Array: Type) -> Array {
    locations: Array;
    for *location: locations {
        #if type_info(type_of(location.*)).type == .ARRAY
            location.* = unqueried_uniform_location_array(type_of(location.*));
        else location.value = -1;
    }
    return locations;
}

gl_get_uniform_location_in_shader_program :: (
    shader_program: GL_Shader_Program_Handle,
    uniform_name: *GLchar,
) -> s32 {
    return glGetUniformLocation(cast(GLuint) shader_program, uniform_name);
}

// The numeric sentinel check applies to every payload type. Program ownership
// and the lifetime of a particular program link are caller responsibilities.
gl_uniform_location_is_valid :: (location: GL_Uniform_Location($Value)) -> bool {
    return location.value >= 0;
}

gl_get_texture_unit_for_sampler_uniform :: (shader_program_handle: GL_Shader_Program_Handle, sampler_uniform_location: GL_Uniform_Location(GL_Texture_Unit)) -> GL_Texture_Unit {
    texture_unit: GL_Texture_Unit;
    glGetUniformiv(cast(GLuint) shader_program_handle, sampler_uniform_location.value, cast(*GLint) *texture_unit);
    return texture_unit;
}


// T comes from the location. Matrices use Jai's row-major storage; GL
// transposes them during upload. Arrays supply their own count and contiguous
// data. Program/link ownership remains a caller concern.
gl_set_uniform_on_bound_shader_program :: (location: GL_Uniform_Location($T), value: T) {
    #if T == float32 { glUniform1f(location.value, value); } 
    else #if T == s32 { glUniform1i(location.value, value); } 
    else #if T == u32 { glUniform1ui(location.value, value); }
    else #if T == bool { glUniform1i(location.value, cast(s32) value); }
    else #if T == GL_Texture_Unit { glUniform1i(location.value, cast(s32) value); }
    else #if T == Vector2 { glUniform2f(location.value, value.x, value.y); }
    else #if T == Vector3 { glUniform3f(location.value, value.x, value.y, value.z); }
    else #if T == Vector4 { glUniform4f(location.value, value.x, value.y, value.z, value.w); }
    else #if T == Matrix3 { glUniformMatrix3fv(location.value, 1, GL_TRUE, *value.coef[0][0]); }
    else #if T == Matrix4 { glUniformMatrix4fv(location.value, 1, GL_TRUE, *value.coef[0][0]); }
    else #if type_info(T).type == .ARRAY {
        Element :: type_of(value.data.*);
        assert(value.count >= 0 && value.count <= 0x7fff_ffff, "Uniform array count is outside the OpenGL range");
        if value.count == 0 return;
        count := cast(GLsizei) value.count;
        #if Element == float32 { glUniform1fv(location.value, count, value.data); }
        else #if Element == s32 { glUniform1iv(location.value, count, value.data); }
        else #if Element == u32 { glUniform1uiv(location.value, count, value.data); }
        else #if Element == GL_Texture_Unit { glUniform1iv(location.value, count, cast(*s32) value.data); }
        else #if Element == bool {
            // Jai booleans occupy one byte; glUniform1iv requires four-byte ints.
            push_allocator(temp);
            integers: [..] s32;
            array_resize(*integers, value.count);
            for element, i: value integers[i] = cast(s32) element;
            glUniform1iv(location.value, count, integers.data);
        }
        else #if Element == Vector2 {
            #assert size_of(Element) == 2 * size_of(float32);
            glUniform2fv(location.value, count, cast(*float32) value.data);
        }
        else #if Element == Vector3 {
            #assert size_of(Element) == 3 * size_of(float32);
            glUniform3fv(location.value, count, cast(*float32) value.data);
        }
        else #if Element == Vector4 {
            #assert size_of(Element) == 4 * size_of(float32);
            glUniform4fv(location.value, count, cast(*float32) value.data);
        }
        else #if Element == Matrix3 {
            #assert size_of(Element) == 9 * size_of(float32);
            glUniformMatrix3fv(location.value, count, GL_TRUE, cast(*float32) value.data);
        }
        else #if Element == Matrix4 {
            #assert size_of(Element) == 16 * size_of(float32);
            glUniformMatrix4fv(location.value, count, GL_TRUE, cast(*float32) value.data);
        } else {
            #assert false, "Unsupported uniform array element type";
        }
    }
    else { #assert false, "Unsupported uniform payload type"; }
    capture_uniform_write(location.value);
}

// Query a program-owned uniform value, independently of the current program.
// This preserves GLSL initializers when a renderer first creates its CPU cache.
gl_get_uniform_value :: (shader_program:GL_Shader_Program_Handle, location:GL_Uniform_Location($T))->T {
    result:T;
    if !gl_uniform_location_is_valid(location) return result;
    #if T==bool {number:s32;glGetUniformiv(cast(GLuint)shader_program,location.value,*number);return number!=0;}
    else #if T==s32 {glGetUniformiv(cast(GLuint)shader_program,location.value,*result);}
    else #if T==u32 {glGetUniformuiv(cast(GLuint)shader_program,location.value,*result);}
    else #if T==GL_Texture_Unit {glGetUniformiv(cast(GLuint)shader_program,location.value,cast(*s32)*result);}
    else #if T==float32 || T==Vector2 || T==Vector3 || T==Vector4 {glGetUniformfv(cast(GLuint)shader_program,location.value,cast(*float32)*result);}
    else #if T==Matrix3 || T==Matrix4 {
        glGetUniformfv(cast(GLuint)shader_program,location.value,cast(*float32)*result);
        result=transpose(result);
    } else {#assert false,"Uniform queries require a scalar, vector, matrix or sampler unit.";}
    return result;
}
