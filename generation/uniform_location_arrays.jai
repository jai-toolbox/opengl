// One fixed cache per outer array. Its shape comes from declared array lengths
// and shader member paths, independent of which leaves the GL linker keeps.
Uniform_Location_Field :: struct {
    is_sampler: bool;
    location_type: string;
    name: string;
    dimensions: [..] u32;
    members: [..] Uniform_Location_Field;
}

Uniform_Array_Cache :: struct {
    declaration: Shader_Program_Uniform_Array;
    identifier: string;
    field_path: string; // Path from the renderer to the array.
    root: Uniform_Location_Field;
    prototype: [..] int; // Uniform configs for element zero, in upload order.
    leaf_count: int;
}

uniform_cache_member :: (field: *Uniform_Location_Field, name: string) -> *Uniform_Location_Field {
    for *member: field.members if member.name == name return member;
    member := array_add(*field.members);
    member.name = name;
    return member;
}

// Consume concrete GLSL subscripts and member names, preserving each dimension.
// The first subscript selects the element. The remaining path is shared by the
// fixed cache and the indexed setter.
add_uniform_cache_leaf :: (root: *Uniform_Array_Cache, uniform: *GL_Vertex_Uniform_Configuration,
                           arrays: *Table(string, Shader_Program_Uniform_Array)) -> bool {
    path := uniform.var_name_in_shader;
    cursor := root.declaration.shader_name.count;
    field := *root.root;
    dimension := 0;
    relative: String_Builder;
    init_string_builder(*relative);
    while cursor < path.count {
        if path[cursor] == #char "[" {
            found, a := table_find(arrays, slice(path, 0, cursor));
            if !found return false;
            first_index := cursor == root.declaration.shader_name.count;
            start := cursor + 1;
            cursor = start;
            while cursor < path.count && path[cursor] != #char "]" cursor += 1;
            if cursor == path.count return false;
            index, ok := shader_program_parse_u32(slice(path, start, cursor-start));
            if !ok || index >= a.count return false;
            if dimension == field.dimensions.count array_add(*field.dimensions, a.count);
            if field.dimensions[dimension] != a.count return false;
            if first_index uniform.array_element = index;
            else print_to_builder(*relative, "[%]", index);
            cursor += 1;
            dimension += 1;
        } else {
            if path[cursor] != #char "." return false;
            start := cursor + 1;
            cursor = start;
            while cursor < path.count && path[cursor] != #char "." && path[cursor] != #char "[" cursor += 1;
            member := slice(path, start, cursor-start);
            if !VGR.pipeline_generation_identifier_valid(member) return false;
            field = uniform_cache_member(field, member);
            print_to_builder(*relative, ".%", field.name);
            dimension = 0;
        }
    }
    field.is_sampler = uniform_has_sampler_type(uniform);
    field.location_type = uniform_location_type_name(uniform);
    uniform.element_location_path = builder_to_string(*relative);
    return true;
}

build_uniform_array_caches :: (shader: *Shader_Metadata) -> (bool, string) {
    if !shader.uniform_arrays.count return true, "";
    arrays: Table(string, Shader_Program_Uniform_Array);
    roots: Table(string, int);
    names: Table(string, bool);
    by_path: Table(string, int);
    defer { deinit(*arrays); deinit(*roots); deinit(*names); deinit(*by_path); }
    for u, i: shader.uniform_configs {
        table_add(*by_path, u.var_name_in_shader, i);
        if find_index_from_left(u.var_name_in_shader, "[") < 0 table_set(*names, u.identifier, true);
    }
    for a: shader.uniform_arrays {
        if !a.count || a.count > shader.uniform_configs.count || table_contains(*arrays, a.shader_name)
            return false, tprint("Invalid uniform array declaration %", a.shader_name);
        table_add(*arrays, a.shader_name, a);
        if VGR.pipeline_generation_identifier_valid(a.shader_name) table_set(*names, a.shader_name, true);
    }
    for a: shader.uniform_arrays {
        if find_index_from_left(a.shader_name, "[") >= 0 continue;
        name := uniform_location_identifier(a.shader_name, *names);
        if !name.count return false, tprint("Invalid uniform array name %", a.shader_name);
        table_add(*roots, a.shader_name, shader.location_caches.count);
        cache := array_add(*shader.location_caches);
        cache.declaration = a;
        cache.identifier = name;
        cache.root.name = a.shader_name;
    }
    for *u, i: shader.uniform_configs {
        bracket := find_index_from_left(u.var_name_in_shader, "[");
        if bracket < 0 continue;
        found, index := table_find(*roots, slice(u.var_name_in_shader, 0, bracket));
        if !found return false, tprint("Missing array declaration for %", u.var_name_in_shader);
        cache := *shader.location_caches[index];
        u.array_cache = index;
        if !add_uniform_cache_leaf(cache, u, *arrays) return false, tprint("Invalid uniform array path %", u.var_name_in_shader);
        if u.array_element == 0 array_add(*cache.prototype, i);
        cache.leaf_count += 1;
    }
    for *cache: shader.location_caches {
        a := cache.declaration;
        if !cache.prototype.count || cache.leaf_count != cache.prototype.count * a.count
            return false, tprint("Incomplete bindings for uniform array %", a.shader_name);
        // Older .program files stored texture-array elements as GLuint. The GLSL
        // sampler leaf distinguishes these from ordinary unsigned integer arrays.
        if cache.root.is_sampler && (a.element_type == "GLuint" || ends_with(a.element_type, "] GLuint"))
            cache.declaration.element_type = tprint("%GL_Texture_Handle(.%)", slice(a.element_type, 0, a.element_type.count - "GLuint".count), shader.uniform_configs[cache.prototype[0]].texture_binding_target);
        for index: cache.prototype {
            prototype := *shader.uniform_configs[index];
            first_value := tprint("%[0]", a.value_expression);
            if !starts_with(prototype.value_expression, first_value) return false, tprint("Invalid binding for %", prototype.var_name_in_shader);
            member := advance(prototype.var_name_in_shader, a.shader_name.count + 3);
            value_member := advance(prototype.value_expression, first_value.count);
            for i: 0..a.count-1 {
                path := tprint("%[%]%", a.shader_name, i, member);
                found, leaf := table_find(*by_path, path);
                if !found return false, tprint("Missing uniform array binding %", path);
                u := shader.uniform_configs[leaf];
                if u.glsl_type_name != prototype.glsl_type_name ||
                   u.value_expression != tprint("%[%]%", a.value_expression, i, value_member)
                    return false, tprint("Inconsistent uniform array binding %", path);
            }
        }
    }
    return true, "";
}

// Keep GLSL member names and subscripts as the cache's actual field tree.
// A descriptor supplies full declared array extents; sparse legacy paths retain
// enough slots for every concrete index, initialized to the missing sentinel.
add_uniform_location_path :: (root: *Uniform_Location_Field, path: string, location_type: string = "", array_count: u32 = 0) -> bool {
    cursor := 0;
    field := root;
    dimension := 0;
    previous_rank := -1;
    while cursor < path.count {
        start := cursor;
        while cursor < path.count && path[cursor] != #char "." && path[cursor] != #char "[" cursor += 1;
        member := slice(path, start, cursor-start);
        if !VGR.pipeline_generation_identifier_valid(member) || field.location_type.count return false;
        field = uniform_cache_member(field, member);
        previous_rank = ifx field.location_type.count then field.dimensions.count else -1;
        dimension = 0;
        while cursor < path.count && path[cursor] == #char "[" {
            start = cursor + 1;
            cursor = start;
            while cursor < path.count && path[cursor] != #char "]" cursor += 1;
            if cursor == path.count return false;
            index, ok := shader_program_parse_u32(slice(path, start, cursor-start));
            if !ok || index == 0xffff_ffff return false;
            if dimension == field.dimensions.count array_add(*field.dimensions, index+1);
            else field.dimensions[dimension] = max(field.dimensions[dimension], index+1);
            dimension += 1;
            cursor += 1;
        }
        if cursor < path.count {
            if path[cursor] != #char "." return false;
            cursor += 1;
            if cursor == path.count return false;
        }
    }
    if array_count {
        if dimension == field.dimensions.count array_add(*field.dimensions, array_count);
        else field.dimensions[dimension] = max(field.dimensions[dimension], array_count);
        dimension += 1;
    }
    if location_type.count {
        if previous_rank >= 0 && previous_rank != dimension return false;
        if field.dimensions.count != dimension return false;
        if field.members.count || (field.location_type.count && field.location_type != location_type) return false;
        field.location_type = location_type;
    }
    return field != root;
}

uniform_location_fields :: (shader: Shader_Metadata) -> (Uniform_Location_Field, bool, string) {
    root: Uniform_Location_Field;
    for uniform: shader.uniform_configs {
        if shader.per_object_transforms && uniform.var_name_in_shader=="local_to_world_matrices" continue;
        if !add_uniform_location_path(*root, uniform.var_name_in_shader, uniform_location_type_name(uniform), array_count=uniform.fixed_count)
            return .{}, false, tprint("Invalid or conflicting uniform cache path %", uniform.var_name_in_shader);
    }
    for array: shader.uniform_arrays {
        if !add_uniform_location_path(*root, array.shader_name, array_count = array.count)
            return .{}, false, tprint("Invalid uniform cache array path %", array.shader_name);
    }
    if shader.per_object_transforms {
        if !add_uniform_location_path(*root,"local_to_world_matrices","Cached_Uniform(Matrix4)",array_count=1024) return .{},false,"Conflicting local-to-world cache";
    }
    return root, true, "";
}

build_uniform_location_caches :: (shader: *Shader_Metadata) -> (bool, string) {
    ok, error := build_uniform_array_caches(shader);
    if !ok return false, error;
    for *cache: shader.location_caches cache.field_path = tprint("uniform_bindings.%", cache.declaration.shader_name);
    fields, valid, fields_error := uniform_location_fields(shader.*);
    if !valid return false, fields_error;
    shader.grouped_locations = fields;
    return true, "";
}

emit_uniform_cache_field :: (out: *String_Builder, field: Uniform_Location_Field, depth: int) {
    for 1..depth append(out, "    ");
    print_to_builder(out, "%: ", field.name);
    for size: field.dimensions print_to_builder(out, "[%] ", size);
    if field.members.count {
        append(out, "struct {\n");
        for member: field.members emit_uniform_cache_field(out, member, depth + 1);
        for 1..depth append(out, "    ");
        append(out, "};\n");
    } else print_to_builder(out,"%;\n",field.location_type);
}

// Walk the declared hierarchy. Shader names retain their real member paths;
// only subscripts vary, so lookups never assume native-location arithmetic.
// Flush through pointers into fixed arrays; indices are needed only by rebinds
// that construct actual GLSL names. Nested pointer names are depth-qualified.
emit_cached_uniform_flush_visit :: (out:*String_Builder,field:Uniform_Location_Field,given_host:string,depth:int) {
    host:=tprint("%.%",given_host,field.name);
    is_pointer:=false;
    for size:field.dimensions {
        element:=tprint("cached_element_%",depth);
        for 1..depth append(out,"    ");
        source:=ifx is_pointer then tprint("%.*",host) else host;
        print_to_builder(out,"    for *%: % {\n",element,source);
        host=element;is_pointer=true;depth+=1;
    }
    if field.members.count {
        for member:field.members emit_cached_uniform_flush_visit(out,member,host,depth);
    } else {
        for 1..depth append(out,"    ");
        pointer:=ifx is_pointer then host else tprint("*%",host);
        print_to_builder(out,"    if !flush_cached_uniform(renderer.shader_program_gl_handle,%) return false;\n",pointer);
    }
    for size:field.dimensions {depth-=1;for 1..depth append(out,"    ");append(out,"    }\n");}
}

uniform_binding_loop_index :: (depth:int)->string {
    names :: string.["i","j","k","l","m","n"];
    if depth<names.count return names[depth];
    return tprint("i%",depth);
}

emit_cached_uniform_visit :: (out:*String_Builder,field:Uniform_Location_Field,given_host:string,
                              given_path:string,given_arguments:string,given_depth:int,flush:bool) {
    if flush {emit_cached_uniform_flush_visit(out,field,given_host,given_depth);return;}
    host:=given_host;path:=given_path;arguments:=given_arguments;depth:=given_depth;
    host=tprint("%.%",host,field.name);
    if path.count path=tprint("%.%",path,field.name);
    else path=field.name;
    array_path:=path;array_arguments:=arguments;array_depth:=depth;
    for size:field.dimensions {
        index:=uniform_binding_loop_index(depth);
        for 1..depth append(out,"    ");
        print_to_builder(out,"    for %:0..%-1 {\n",index,size);
        host=tprint("%[%]",host,index);path=tprint("%[%]",path,"%");
        arguments=tprint("%, %",arguments,index);depth+=1;
    }
    if field.members.count {
        for member:field.members emit_cached_uniform_visit(out,member,host,path,arguments,depth,flush);
    } else {
        for 1..depth append(out,"    ");
        if flush print_to_builder(out,"    if !flush_cached_uniform(renderer.shader_program_gl_handle,*%) return false;\n",host);
        else {
            name:=ifx arguments.count then tprint("tprint(\"%\"%)",path,arguments) else tprint("\"%\"",path);
            if field.dimensions.count==1 {
                name=ifx array_arguments.count then tprint("tprint(\"%\"%)",array_path,array_arguments) else tprint("\"%\"",array_path);
                print_to_builder(out,"    rebind_cached_uniform_array_element(*%,shader_program_gl_handle,%,cast(s32)%);\n",host,name,uniform_binding_loop_index(array_depth));
            } else print_to_builder(out,"    rebind_cached_uniform(*%,shader_program_gl_handle,%);\n",host,name);
        }
    }
    for size:field.dimensions {
        depth-=1;for 1..depth append(out,"    ");append(out,"    }\n");
    }
}

