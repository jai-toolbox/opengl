// we do this so that everything is not just a GLuint.
// this fixes problems like accidentally passing the wrong handle
// this happens at compile time which we prefer over the runtime checks.
GL_Shader_Program_Handle :: #type,distinct u32;

GL_Shader_Handle :: #type,distinct u32;

gl_create_shader_program :: () -> GL_Shader_Program_Handle {
    program:=cast(GL_Shader_Program_Handle)glCreateProgram();capture_program_object(program);
    object:=gl_find_program_object_state(program);if object object.binding_requests_known=true;
    return program;
}

gl_delete_shader_program :: (program: GL_Shader_Program_Handle) {
    glDeleteProgram(cast(GLuint)program);capture_program_object(program,true);
}

gl_create_shader :: (stage: GLenum) -> GL_Shader_Handle {
    shader:=cast(GL_Shader_Handle)glCreateShader(stage);capture_shader_object(shader);return shader;
}

gl_delete_shader :: (shader: GL_Shader_Handle) { glDeleteShader(cast(GLuint)shader);capture_shader_object(shader); }

gl_get_program_integer_parameter :: (
    shader_program: GL_Shader_Program_Handle,
    parameter_name: GLenum,
    value: *GLint,
) {
    glGetProgramiv(cast(GLuint) shader_program, parameter_name, value);
}

gl_get_shader_integer_parameter :: (shader:GL_Shader_Handle,parameter:GLenum,value:*GLint) {
    glGetShaderiv(cast(GLuint)shader,parameter,value);
}
gl_get_shader_information_log :: (shader:GL_Shader_Handle,capacity:GLsizei,length:*GLsizei,bytes:*GLchar) {
    glGetShaderInfoLog(cast(GLuint)shader,capacity,length,bytes);
}
gl_get_shader_program_information_log :: (program:GL_Shader_Program_Handle,capacity:GLsizei,length:*GLsizei,bytes:*GLchar) {
    glGetProgramInfoLog(cast(GLuint)program,capacity,length,bytes);
}

gl_bind_shader_program :: (program: GL_Shader_Program_Handle) {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL || recording.capture_kind==.SHADER_PROGRAM {record_before_gl_bind_shader_program(recording,program);}
            recording=recording.previous;
        }
    }

    previous:=gl_state.bound_shader_program;
    glUseProgram(cast(GLuint) program);
    glGetIntegerv(GL_CURRENT_PROGRAM, cast(*GLint) *gl_state.bound_shader_program);
    capture_program_object(gl_state.bound_shader_program);
    entry:=gl_find_program_object_state(previous);
    if entry && entry.delete_requested capture_program_object(previous,true);
}

gl_unbind_shader_program :: () {
    if gl_state && gl_state.active_state_recording && gl_state.state_recording_suppression==0 {
        recording:=gl_state.active_state_recording;
        while recording {
            if recording.capture_kind==.ALL || recording.capture_kind==.SHADER_PROGRAM {record_before_gl_unbind_shader_program(recording);}
            recording=recording.previous;
        }
    }

    gl_bind_shader_program(0);
}



gl_attach_shader_to_program :: (program: GL_Shader_Program_Handle, shader: GL_Shader_Handle) {
    glAttachShader(cast(GLuint)program,cast(GLuint)shader);capture_program_object(program,true);
}

gl_link_shader_program :: (program: GL_Shader_Program_Handle) {
    glLinkProgram(cast(GLuint)program);capture_program_object(program,true);
    object:=gl_find_program_object_state(program);
    if object && object.linked && object.uniform_storage gl_install_uniform_storage(program,object.uniform_storage);
}

gl_compile_shader :: (shader: GL_Shader_Handle) { glCompileShader(cast(GLuint)shader);capture_shader_object(shader); }

gl_set_shader_source :: (shader: GL_Shader_Handle, count: GLsizei, strings: **GLchar, lengths: *GLint) {
    glShaderSource(cast(GLuint) shader, count, strings, lengths);
    capture_shader_object(shader);
}
