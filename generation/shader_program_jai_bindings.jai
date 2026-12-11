// Typed Jai bindings for the Jai -> GLSL + .program -> OpenGL renderer flow.
// Before writing .program, extract native vertex types, uniform types and field
// paths from Jai GPU rendering pipeline stage interfaces. virtual_gpu_rendering
// builds and serializes the descriptor's jai_bindings field.
// After reading .program, the renderer generator uses the helpers here to emit
// typed uniform setters and adapters from native vertex structs to attribute
// arrays. Renderer generation reads the saved descriptor and GLSL; it does not
// generate a renderer directly from the original Jai shader procedures.
VGR :: #import "tbx/virtual_gpu_rendering";
Shader_Parser :: #import "tbx/parser";
#import "tbx/virtual_gpu_rendering/shaders/lit_material";
#import "tbx/virtual_gpu_rendering/shaders/blinn_phong";
#import "tbx/virtual_gpu_rendering/shaders/pbr";
#import "tbx/virtual_gpu_rendering/shaders/pbr_lightmapped";
#import "tbx/virtual_gpu_rendering/shaders/pbr_shadows";
#import "tbx/virtual_gpu_rendering/shaders/mesh_vertex_color";
#import "tbx/virtual_gpu_rendering/shaders/vertex_color";
#import "tbx/virtual_gpu_rendering/shaders/glsl_builtins";


generated_uniform_identifier :: (uniform: GL_Vertex_Uniform_Configuration) -> string {
    if uniform.identifier.count > 0 return uniform.identifier;
    return uniform.var_name_in_shader;
}

shader_metadata_from_typed_gpu_rendering_pipeline_stages :: (
    name: string, vertex: VGR.GLSL_GPU_Rendering_Pipeline_Stage_Result, fragment: VGR.GLSL_GPU_Rendering_Pipeline_Stage_Result,
    vertex_source_expression: string, fragment_source_expression: string,
    vertex_type: Type = void, program : Shader_Program_Metadata = .{}
) -> Shader_Metadata {
    native: *Type_Info;
    if vertex_type != void native=cast(*Type_Info)vertex_type;
    shader:=shader_metadata_from_gpu_rendering_pipeline_stage_type_info(name,vertex,fragment,vertex_source_expression,fragment_source_expression,native,program);
    return shader;
}

shader_metadata_from_gpu_rendering_pipeline_stage_type_info :: (
    name: string, vertex: VGR.GLSL_GPU_Rendering_Pipeline_Stage_Result, fragment: VGR.GLSL_GPU_Rendering_Pipeline_Stage_Result,
    vertex_source_expression: string, fragment_source_expression: string,
    vertex_info: *Type_Info, program : Shader_Program_Metadata = .{}
) -> Shader_Metadata {
    assert(vertex.success && fragment.success,"Invalid GPU rendering pipeline stages for renderer %: % / %",name,vertex.error,fragment.error);
    assert(vertex.gpu_rendering_pipeline_stage_interface.gpu_rendering_pipeline_stage == .VERTEX && fragment.gpu_rendering_pipeline_stage_interface.gpu_rendering_pipeline_stage == .FRAGMENT,
        "Renderer % requires vertex and fragment GPU rendering pipeline stages in that order",name);
    shader: Shader_Metadata;
    shader.name = name;
    shader.uniform_blocks = program.uniform_blocks;
    shader.vertex_shader_supplies_geometry = program.vertex_shader_supplies_geometry;
    shader.vertex_count = program.vertex_count;
    shader.num_elements_in_each_buffer = program.num_elements_in_each_buffer;
    shader.per_object_transforms = program.per_object_transforms;
    shader.immediate_mode_support = program.immediate_mode_support;
    shader.num_elements_in_each_immediate_buffer = program.num_elements_in_each_immediate_buffer;
    shader.primitive_mode = program.primitive_mode;
    if vertex_info != null shader.native_vertex_type_name = (cast(*Type_Info_Struct) vertex_info).name;
    shader.vertex_source_expression = vertex_source_expression;
    shader.fragment_source_expression = fragment_source_expression;
    if vertex.gpu_rendering_pipeline_stage_interface.attributes.count > 0 {
        info := cast(*Type_Info_Struct) vertex_info;
        assert(info.type == .STRUCT,"Renderer % needs a native vertex struct",name);
        for attribute: vertex.gpu_rendering_pipeline_stage_interface.attributes {
            if program.per_object_transforms && attribute.shader_name == "local_to_world_index" continue;
            gl_type, ok := VGR.glsl_type_name(attribute.value_type);
            assert(ok && gl_type != "mat4" && attribute.value_type.kind == .NAMED,
                "Unsupported native vertex attribute %.%",name,attribute.field);
            native_type := glsl_type_to_jai_type(gl_type);
            if gl_type == "uvec4" native_type = Vector4ui;
            assert(native_type != void,"Unknown attribute type %",gl_type);
            member_type, offset, found := native_gpu_rendering_pipeline_stage_attribute_member_info(vertex_info,attribute.field);
            assert(found,"Vertex field %.% is missing",name,attribute.field);
            assert(member_type == cast(*Type_Info) native_type,
                "Vertex field %.% disagrees with the shader's %",name,attribute.field,gl_type);
            config := glsl_variable_to_vertex_attribute_configuration(.{type_name=gl_type,name=attribute.shader_name});
            config.native_field_path = attribute.field;
            config.type_in_jai = native_type;
            array_add(*shader.attribute_configs,config);
        }
    } else assert(vertex_info == null,"Builtin-only GPU rendering pipeline stage must not have a vertex buffer");
    bindings := VGR.shader_program_from_gpu_rendering_pipeline_stages(name,.{success=true,vertex=vertex,fragment=fragment},vertex_info,program);
    ok,error := apply_shader_program_jai_bindings(*shader,bindings.jai_bindings);
    assert(ok,"%",error);
    return shader;
}

// Follow physical using-field paths in native types, reporting their type and
// accumulated byte offset for callers that inspect the original vertex layout.
native_gpu_rendering_pipeline_stage_attribute_member :: (vertex_type: Type, path: string) -> (*Type_Info, s64, bool) {
    info, offset, found := native_gpu_rendering_pipeline_stage_attribute_member_info(cast(*Type_Info) vertex_type, path);
    return info, offset, found;
}

native_gpu_rendering_pipeline_stage_attribute_member_info :: (vertex_info: *Type_Info, path: string) -> (*Type_Info, s64, bool) {
    current := vertex_info;
    offset: s64;
    start: int;
    while start < path.count {
        end := start;
        while end < path.count && path[end] != #char "." end += 1;
        if current.type != .STRUCT return null,0,false;
        structure := cast(*Type_Info_Struct) current;
        found := false;
        for member: structure.members {
            if member.name != slice(path,start,end-start) continue;
            current = member.type;
            offset += member.offset_in_bytes;
            found = true;
            break;
        }
        if !found return null,0,false;
        start = end+1;
    }
    return current,offset,true;
}

shader_renderer_metadata_valid :: (shader : Shader_Metadata) -> (bool, string) {
    for uniform:shader.uniform_configs if uniform.type_in_jai==void
        return false,tprint("Unsupported uniform type '%' for '%'",uniform.glsl_type_name,uniform.var_name_in_shader);
    if shader.vertex_shader_supplies_geometry {
        if shader.attribute_configs.count > 0 || shader.per_object_transforms
            return false, "vertex_shader_supplies_geometry requires a vertex shader with no vertex attributes";
        if shader.immediate_mode_support
            return false, "Shader-supplied geometry cannot use immediate-mode attribute buffers";
        if shader.vertex_count == 0 || shader.vertex_count > 0x7fffffff
            return false, "Shader-supplied geometry requires vertex_count between 1 and 2147483647";
    } else if shader.vertex_count != 0 {
        return false, "vertex_count requires vertex_shader_supplies_geometry";
    }
    if shader.native_vertex_type_name.count > 0 && shader.attribute_configs.count == 0
        return false, "A native vertex buffer requires vertex attributes";
    return true, "";
}

renderer_shader_source_expression :: (shader : Shader_Metadata, vertex : bool) -> string {
    source := ifx vertex then shader.vertex_source_expression else shader.fragment_source_expression;
    if source.count > 0 return source;
    path := ifx vertex then shader.vertex_shader_path else shader.fragment_shader_path;
    return generated_renderer_compile_time_shader_read_expression(path);
}

generate_shader_supplied_geometry_renderer_struct :: (shader : Shader_Metadata) -> string {
    return tprint("% :: struct {\n    shader_program_gl_handle : GL_Shader_Program_Handle;\n    vertex_attribute_array_gl_handle : GL_Vertex_Array_Handle;\n%}\n\n",
        get_renderer_struct_name(shader), generate_code_for_cached_uniform_location_attributes(shader));
}

generate_shader_supplied_geometry_renderer_init :: (shader : Shader_Metadata) -> string {
    return tprint(#string END
init :: (using renderer : *%1) -> bool {
    success : bool;
    shader_program_gl_handle, success = create_shader_program(%2, %3);
    if !success return false;
    // OpenGL core profile requires a bound VAO even when the vertex shader uses
    // gl_VertexID and supplies every vertex itself. This VAO has no buffers.
    vertex_attribute_array_gl_handle = gl_create_vertex_array();
%4
    return true;
}

END, get_renderer_struct_name(shader), renderer_shader_source_expression(shader, true),
        renderer_shader_source_expression(shader, false), "    cache_uniform_bindings(renderer);\n");
}

generate_shader_supplied_geometry_render :: (shader : Shader_Metadata) -> string {
    return tprint(#string END
render :: (renderer : *%1, vertex_count : GLsizei = %3) {
    assert(vertex_count >= 0);
    gl_bind_shader_program(renderer.shader_program_gl_handle);
    gl_bind_vertex_array(renderer.vertex_attribute_array_gl_handle);
    if !flush_uniforms(renderer) {gl_unbind_vertex_array();gl_unbind_shader_program();return;}
%4    gl_draw_vertices_from_bound_vertex_array(.%2, 0, vertex_count);
%5    gl_unbind_vertex_array();
    gl_unbind_shader_program();
}

END, get_renderer_struct_name(shader), advance(gl_primitive_mode_to_string(shader.primitive_mode), 3), shader.vertex_count, generate_filtered_texture_draw_bindings(shader),generate_filtered_texture_draw_restore(shader));
}

generate_code_for_object_index_operations :: (shader : Shader_Metadata) -> string {
    name := get_renderer_struct_name(shader);
    result := tprint(#string END
// Indices are relative to this buffered object's first vertex.
update_object_indices :: (renderer : *%1, object_index : u32, indices : [] u32) -> bool {
    return update_object_indices(*renderer.psr, object_index, indices);
}

update_object_indices :: (renderer : *%1, renderable : $T/interface %2, indices : [] u32) -> bool {
    return update_object_indices(renderer, renderable.object_index, indices);
}

queue_render :: (renderer : *%1, object_index : u32) {
    queue_render(*renderer.psr, object_index);
}

END, name, get_renderable_struct_name(shader));
    if !shader.per_object_transforms result = tprint("%\nunbuffer_object :: (renderer : *%, object_index : u32) {\n    unbuffer_object(*renderer.psr, object_index);\n}\n\n", result, name);
    else if shader.native_vertex_type_name.count > 0 result = tprint(#string END
%1
// Release the geometry and matrix slot returned by buffer_object(vertices, indices).
unbuffer_object :: (renderer: *%2, object_index: u32, local_to_world_index: u32) {
    unbuffer_object(*renderer.psr, object_index);
    if free_index(*renderer.local_to_world_matrix_indices, local_to_world_index) set_cached_uniform(renderer.shader_program_gl_handle, *renderer.uniform_bindings.local_to_world_matrices[local_to_world_index], Matrix4_Identity);
}

END, result, name);
    return result;
}

// Adapt native vertex structs to the existing retained renderer's attribute arrays.
// This runs only when buffering geometry; index updates do not touch these arrays.
generate_native_vertex_buffer_object :: (shader : Shader_Metadata) -> string {
    if shader.native_vertex_type_name.count == 0 return "";
    builder : String_Builder;
    init_string_builder(*builder);
    print_to_builder(*builder, "buffer_object :: (renderer : *%, vertices : [] %, indices : [] u32) -> (%) {\n",
        get_renderer_struct_name(shader), shader.native_vertex_type_name, generate_code_for_return_type_of_buffer_object(shader));
    for attribute : shader.attribute_configs {
        print_to_builder(*builder, "    % := NewArray(vertices.count, %, initialized = false,, allocator = temp);\n",
            attribute.argument_name_in_buffer_object, attribute.type_in_jai);
    }
    append(*builder, "    for vertex, i: vertices {\n");
    for attribute : shader.attribute_configs {
        print_to_builder(*builder, "        %[i] = vertex.%;\n", attribute.argument_name_in_buffer_object, attribute.native_field_path);
    }
    results := ifx shader.per_object_transforms then "index, matrix_slot, buffered" else "index, buffered";
    print_to_builder(*builder, "    }\n    % := buffer_object(renderer, indices", results);
    for attribute : shader.attribute_configs print_to_builder(*builder, ", %", attribute.argument_name_in_buffer_object);
    print_to_builder(*builder, ", budgeter = null);\n    return %;\n}\n\n", results);
    return builder_to_string(*builder);
}

number_of_filtered_texture_uniforms :: (shader: Shader_Metadata) -> int {
    count := 0;
    for uniform: shader.uniform_configs if uniform.has_filter_override count += 1;
    return count;
}

generate_filter_sampler_cleanup :: (shader: Shader_Metadata) -> string {
    if !number_of_filtered_texture_uniforms(shader) return "";
    return "    gl_delete_samplers(renderer.filter_samplers);\n";
}

// Scope overrides to this draw. Individual sampler setters can choose a unit at runtime,
// so resolve the linked sampler's current unit when applying its filter.
generate_filtered_texture_draw_bindings :: (shader: Shader_Metadata) -> string {
    out: String_Builder;
    init_string_builder(*out);
    index := 0;
    if number_of_filtered_texture_uniforms(shader) append(*out,"    filter_changes:=gl_start_state_recording();\n    defer if filter_changes.active gl_restore_state_changes(filter_changes);\n");
    for uniform: shader.uniform_configs {
        if !uniform.has_filter_override continue;
        location := renderer_uniform_location(shader, uniform);
        target := uniform.texture_binding_target;
        print_to_builder(*out, "    gl_bind_texture_filter_for_draw(renderer.shader_program_gl_handle, %, .%, .%, *renderer.filter_samplers[%]);\n",
                         tprint("gl_native_uniform_location(%.binding)",location), target, uniform.filtering, index);
        index += 1;
    }
    return builder_to_string(*out);
}

uniform_location_field_path :: (shader: Shader_Metadata, uniform: GL_Vertex_Uniform_Configuration) -> string {
    return tprint("uniform_bindings.%", uniform.var_name_in_shader);
}

renderer_uniform_location :: (shader: Shader_Metadata, uniform: GL_Vertex_Uniform_Configuration) -> string {
    return tprint("renderer.%", uniform_location_field_path(shader, uniform));
}

// Assign units after linking. Only active sampler uniforms consume a unit. A texture
// binder may run on every draw without resending these persistent program uniforms.
emit_initial_sampler_units :: (out: *String_Builder, shader: Shader_Metadata) {
    has_sampler := false;
    for u: shader.uniform_configs if u.is_sampler {
        if !has_sampler {
            append(out,"    if initialize_sampler_units {\n    next_unit:GL_Texture_Unit;\n");
            has_sampler = true;
        }
        location := renderer_uniform_location(shader, u);
        print_to_builder(out, "    if gl_uniform_binding_is_valid(%1.binding) { set_cached_uniform(shader_program_gl_handle,*%1,next_unit); next_unit += 1; }\n", location);
    }
    if has_sampler append(out,"    }\n");
}



generate_filtered_texture_draw_restore :: (shader:Shader_Metadata) -> string {
    if !number_of_filtered_texture_uniforms(shader) return "";
    return "    gl_restore_state_changes(filter_changes);\n";
}
