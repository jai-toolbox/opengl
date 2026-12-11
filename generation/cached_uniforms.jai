// Renderer-owned CPU values. A cache owns its value; it never borrows a caller's
// array or stores pointers back into a renderer. Fixed arrays contain one cache
// per element, so relocation and independent element edits preserve ownership.
// Edit values through set_uniform so the uploaded flag stays synchronized.
// Only flush marks a value uploaded, after the storage-aware upload succeeds.
// Rebinding after a program link preserves values and invalidates every flag.
Cached_Uniform :: struct(T:Type) {
    #assert type_info(T).type!=.ARRAY;
    binding:GL_Uniform_Binding(T);
    value:T;
    value_already_uploaded:bool;
}

init_cached_uniform :: ($T:Type, program:GL_Shader_Program_Handle, name:string)->Cached_Uniform(T) {
    result:Cached_Uniform(T);
    result.binding=gl_get_uniform_binding(T,program,name);
    // Ordinary uniform initializers belong to the program. Managed blocks are
    // initially zero-filled; shader defaults set by application init follow.
    if result.binding.reference.storage==.REGULAR
        result.value=gl_get_uniform_value(program,gl_native_uniform_location(result.binding));
    return result;
}

// Stage one owned value; only a successful flush marks it uploaded.
set_cached_uniform :: (program:GL_Shader_Program_Handle, uniform:*Cached_Uniform($T), value:T)->bool {
    if program==0 || uniform.binding.reference.program!=program {
        log_error("Uniform cache belongs to another renderer program.");return false;
    }
    if uniform.value != value {
        uniform.value=value;
        uniform.value_already_uploaded=false;
    }
    return true;
}

flush_cached_uniform :: (program:GL_Shader_Program_Handle, uniform:*Cached_Uniform($T))->bool {
    // Even an unchanged value must not hide a deleted buffer or stale link.
    if !gl_uniform_binding_is_current(program,uniform.binding) {
        uniform.value_already_uploaded=false;
        log_error("Uniform cache belongs to another program, link or resource lifetime.");return false;
    }
    if uniform.value_already_uploaded return true;
    if !gl_set_uniform_binding(program,uniform.binding,uniform.value) return false;
    uniform.value_already_uploaded=true;
    return true;
}

// Borrow source values for another program without creating a second owned
// matrix store. Its destination caches keep their own values; mark them pending
// because the temporary GPU values no longer necessarily match those values.
// Source upload flags describe the source program and must remain untouched.
flush_borrowed_local_to_world_matrices :: (program:GL_Shader_Program_Handle,
    destination:*[$N]Cached_Uniform(Matrix4), source:[]Cached_Uniform(Matrix4))->bool {
    if source.count < 0 || source.count > N return false;
    for i:0..source.count-1
        if !gl_uniform_binding_is_current(program,destination.*[i].binding) return false;
    for i:0..source.count-1 destination.*[i].value_already_uploaded=false;
    for matrix,i:source {
        value:=ifx i==0 then Matrix4_Identity else matrix.value;
        if !gl_set_uniform_binding(program,destination.*[i].binding,value) return false;
    }
    return true;
}

rebind_cached_uniform :: (uniform:*Cached_Uniform($T),program:GL_Shader_Program_Handle,name:string) {
    if uniform.binding.reference.program==0 {uniform.*=init_cached_uniform(T,program,name);return;}
    uniform.binding=gl_get_uniform_binding(T,program,name);
    uniform.value_already_uploaded=false;
}

rebind_cached_uniform_array_element :: (uniform:*Cached_Uniform($T),program:GL_Shader_Program_Handle,name:string,index:s32) {
    binding:=gl_get_uniform_array_element_binding(T,program,name,index);
    if uniform.binding.reference.program==0 && binding.reference.storage==.REGULAR
        uniform.value=gl_get_uniform_value(program,gl_native_uniform_location(binding));
    uniform.binding=binding;
    uniform.value_already_uploaded=false;
}

