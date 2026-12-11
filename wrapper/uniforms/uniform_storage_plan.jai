// Pure GLSL declaration accounting and deterministic program-lifetime storage
// selection. This does not invoke a Jai compiler or inspect C/Jai struct sizes.
GL_Uniform_Storage_Limits :: struct {
    components: [3]s64; // vertex, fragment, geometry default-block components
    block_counts: [3]s32;
    combined_components: [3]s64;
    block_bytes: s64;
    binding_points, combined_blocks: s32;
    samplers: [3]s32;
    combined_samplers: s32;
}
GL_Uniform_Storage_Field :: struct {
    name, declaration: string;
    components, byte_size, alignment, samplers: s64;
    signature: u64;
    array_count:s64;
    stages: u32;
    eligible: bool;
    block: s32 = -1;
    ranges: [3]GL_Uniform_Source_Range;
    type_ready: [3]s64;
}
GL_Uniform_Source_Range :: struct { start, end: s64; }
GL_Uniform_Storage_Block :: struct {
    name: string;
    stages: u32;
    byte_size: s64;
    insertion, type_ready: [3]s64;
    buffer: GL_Buffer_Handle;
    generation: u64;
    binding_point: GL_Buffer_Binding_Point;
}
GL_Uniform_Storage :: struct {
    success: bool;
    error: string;
    allocator: Allocator;
    sources: [3]string;
    fields: [..]GL_Uniform_Storage_Field;
    blocks: [..]GL_Uniform_Storage_Block;
    declared_components, regular_components: [3]s64;
    limits: GL_Uniform_Storage_Limits;
    link_revision:u64;
    bindings:[..]*GL_Uniform_Binding_Metadata;
    binding_cache:Table(string,*GL_Uniform_Binding_Metadata);
}

gl_current_uniform_storage_limits :: () -> GL_Uniform_Storage_Limits {
    l:=gl_state.limits;
    return .{components=.[l.max_vertex_uniform_components,l.max_fragment_uniform_components,l.max_geometry_uniform_components],
        block_counts=.[l.max_vertex_uniform_blocks,l.max_fragment_uniform_blocks,l.max_geometry_uniform_blocks],
        combined_components=.[l.max_combined_vertex_uniform_components,l.max_combined_fragment_uniform_components,l.max_combined_geometry_uniform_components],
        block_bytes=l.max_uniform_block_size,binding_points=l.max_uniform_buffer_bindings,combined_blocks=l.max_combined_uniform_blocks,
        samplers=.[l.max_vertex_texture_image_units,l.max_texture_image_units,l.max_geometry_texture_image_units],
        combined_samplers=gl_state.combined_texture_image_unit_count};
}

gl_plan_uniform_storage :: (vertex:string,fragment:string,limits:GL_Uniform_Storage_Limits,geometry:string="") -> GL_Uniform_Storage {
    plan:GL_Uniform_Storage;plan.allocator=context.allocator;plan.limits=limits;
    for source,stage:string.[vertex,fragment,geometry] {
        if !source.count continue;
        normalized,ok:=uniform_normalize_declarations(source);
        if !ok {uniform_storage_fail(*plan,"Unsupported GLSL uniform declaration; storage was not guessed.");return plan;}
        plan.sources[stage]=normalized;
        if !uniform_analyze_stage(*plan,cast(s32)stage) return plan;
    }
    for field:plan.fields for stage:0..2 if field.stages & (cast(u32)1<<stage) {
        plan.declared_components[stage]+=field.components;
    }
    plan.regular_components=plan.declared_components;
    sampler_counts:[3]s64;
    for field:plan.fields for stage:0..2 if field.stages & (cast(u32)1<<stage) sampler_counts[stage]+=field.samplers;
    combined_samplers:s64;
    for count,stage:sampler_counts {
        combined_samplers+=count;
        if count>limits.samplers[stage] {uniform_storage_fail(*plan,tprint("Stage % needs % sampler uniforms; limit %. Samplers cannot spill to a uniform block.",stage,count,limits.samplers[stage]));return plan;}
    }
    if combined_samplers>limits.combined_samplers {uniform_storage_fail(*plan,"Combined stage sampler budget exceeded; samplers cannot spill.");return plan;}
    block_counts:[3]s32;
    while true {
        over:u32;
        for count,stage:plan.regular_components if count>limits.components[stage] over|=cast(u32)1<<stage;
        if !over break;
        selected:s64=-1;chosen_block:s32=-1;
        for field,index:plan.fields {
            if !field.eligible || field.block>=0 || !(field.stages & over) || uniform_align(field.byte_size,16)>limits.block_bytes continue;
            block_index:s32=-1;
            for block,bi:plan.blocks if block.stages==field.stages && uniform_align(uniform_align(block.byte_size,field.alignment)+field.byte_size,16)<=limits.block_bytes {
                ready:=true;
                for stage:0..2 if field.stages & (cast(u32)1<<stage) {
                    if max(block.type_ready[stage],field.type_ready[stage])>min(block.insertion[stage],field.ranges[stage].start) ready=false;
                }
                if ready {block_index=cast(s32)bi;break;}
            }
            if block_index<0 {
                if plan.blocks.count>=limits.binding_points continue;
                fits:=true;combined:s32;
                for count,stage:block_counts {
                    needed:=count+cast(s32)((field.stages & (cast(u32)1<<stage))!=0);
                    if needed>limits.block_counts[stage] fits=false;
                    combined+=needed;
                }
                if !fits || combined>limits.combined_blocks continue;
            }
            // Largest declared component contribution first, then declaration
            // order. The fixed array capacity matters, never current object count.
            if selected<0 || field.components>plan.fields[selected].components {selected=index;chosen_block=block_index;}
        }
        if selected<0 {
            uniform_storage_fail(*plan,tprint("Uniform storage cannot fit: remaining stage components % / limits %, block bytes %, stage block limits %, binding points %. Opaque aggregates and initialized uniforms remain regular; no texture fallback.",plan.regular_components,limits.components,limits.block_bytes,limits.block_counts,limits.binding_points));return plan;
        }
        field:=*plan.fields[selected];
        if chosen_block<0 {
            chosen_block=cast(s32)plan.blocks.count;
            array_add(*plan.blocks,.{name=copy_string(tprint("TbxUniformBlock%",chosen_block)),stages=field.stages,binding_point=cast(GL_Buffer_Binding_Point)chosen_block,type_ready=field.type_ready,insertion=.[field.ranges[0].start,field.ranges[1].start,field.ranges[2].start]});
            for *count,stage:block_counts if field.stages & (cast(u32)1<<stage) count.*+=1;
        }
        block:=*plan.blocks[chosen_block];block.byte_size=uniform_align(block.byte_size,field.alignment)+field.byte_size;
        for stage:0..2 if field.stages & (cast(u32)1<<stage) {
            block.insertion[stage]=min(block.insertion[stage],field.ranges[stage].start);
            block.type_ready[stage]=max(block.type_ready[stage],field.type_ready[stage]);
        }
        field.block=chosen_block;
        for *count,stage:plan.regular_components if field.stages & (cast(u32)1<<stage) count.*-=field.components;
    }
    for *block:plan.blocks block.byte_size=uniform_align(block.byte_size,16);
    for count,stage:plan.regular_components {
        combined:=count;
        for block:plan.blocks if block.stages & (cast(u32)1<<stage) combined+=uniform_align(block.byte_size,16)/4;
        if combined>limits.combined_components[stage] {uniform_storage_fail(*plan,tprint("Combined uniform component budget exceeded in stage %: % > %.",stage,combined,limits.combined_components[stage]));return plan;}
    }
    for stage:0..2 {
        if !plan.sources[stage].count continue;
        builder:String_Builder;init_string_builder(*builder);cursor:s64;
        while cursor<plan.sources[stage].count {
            next:s64=-1;end:s64;
            for field:plan.fields if field.block>=0 && field.stages & (cast(u32)1<<stage) {
                range:=field.ranges[stage];
                if range.start>=cursor && (next<0 || range.start<next) {next=range.start;end=range.end;}
            }
            if next<0 {append(*builder,advance(plan.sources[stage],cursor));break;}
            append(*builder,slice(plan.sources[stage],cursor,next-cursor));
            for block,bi:plan.blocks if block.stages & (cast(u32)1<<stage) && block.insertion[stage]==next {
                print_to_builder(*builder,"\nlayout(std140, row_major) uniform % {\n",block.name);
                for field:plan.fields if field.block==bi print_to_builder(*builder,"    %;\n",field.declaration);
                append(*builder,"};\n");
            }
            cursor=end;
        }
        free(plan.sources[stage].data);plan.sources[stage]=builder_to_string(*builder);
    }
    plan.success=true;return plan;
}

#scope_module
#import "tbx/opengl/glsl_declarations";
GL_Uniform_Type_Layout :: struct {components,bytes,alignment,samplers,array_count:s64;signature:u64;known:bool;}
GL_Uniform_Struct_Layout :: struct {name:string;layout:GL_Uniform_Type_Layout;ready:s64;}

uniform_align :: (value:s64,alignment:s64)->s64 {return ((value+alignment-1)/alignment)*alignment;}
uniform_storage_fail :: (plan:*GL_Uniform_Storage,message:string) {push_allocator(plan.allocator);plan.error=copy_string(message);}
uniform_hash :: (name:string,seed:u64=1469598103934665603)->u64 {for ch:name {seed^=ch;seed*=1099511628211;}return seed;}
uniform_type_layout :: (name:string,structures:[]GL_Uniform_Struct_Layout)->GL_Uniform_Type_Layout {
    for s:structures if s.name==name return s.layout;
    out:GL_Uniform_Type_Layout;out.signature=uniform_hash(name);out.known=true;
    if find_index_from_left(name,"sampler")>=0 || find_index_from_left(name,"Sampler")>=0 {out.components=1;out.samplers=1;out.bytes=0;out.alignment=4;return out;}
    if name=="float" || name=="int" || name=="uint" || name=="bool" {out.components=1;out.bytes=4;out.alignment=4;return out;}
    if starts_with(name,"vec") || starts_with(name,"ivec") || starts_with(name,"uvec") || starts_with(name,"bvec") {
        n:=cast(s64)name[name.count-1]-#char"0";if n>=2 && n<=4 {out.components=n;out.bytes=n*4;out.alignment=ifx n==2 then 8 else 16;return out;}
    }
    if starts_with(name,"mat") {
        cols:=cast(s64)name[3]-#char"0";rows:=cols;
        if name.count==6 && name[4]==#char"x" rows=cast(s64)name[5]-#char"0";
        if cols>=2 && cols<=4 && rows>=2 && rows<=4 {out.components=rows*cols;out.bytes=rows*16;out.alignment=16;return out;}
    }
    out.known=false;return out;
}
uniform_array_layout :: (tokens:[]GL_Uniform_Token,cursor:*s64,layout:GL_Uniform_Type_Layout,constants:[]GL_Uniform_Constant)->GL_Uniform_Type_Layout {
    out:=layout;
    while cursor.*<tokens.count && tokens[cursor.*].text=="[" {
        if cursor.*+2>=tokens.count || tokens[cursor.*+2].text!="]" {out.known=false;return out;}
        count,ok:=uniform_integer(tokens[cursor.*+1].text,constants);if !ok || count<=0 {out.known=false;return out;}
        out.alignment=uniform_align(out.alignment,16);
        stride:=uniform_align(out.bytes,out.alignment);
        if count>0x7fffffff || stride>0x7fffffff/count || out.components>0x7fffffff/count || out.samplers>0x7fffffff/count {out.known=false;return out;}
        out.bytes=stride*count;out.array_count=count;
        out.components*=count;out.samplers*=count;out.signature=uniform_hash(tprint("%",count),out.signature);cursor.*+=3;
    }
    return out;
}
uniform_analyze_stage :: (plan:*GL_Uniform_Storage,stage:s32)->bool {
    push_allocator(temp);source:=plan.sources[stage];constants:[..]GL_Uniform_Constant;tokens:=uniform_tokens(source,*constants);
    structures:[..]GL_Uniform_Struct_Layout;i:s64;
    while i<tokens.count {
        if tokens[i].text=="const" && i+5<tokens.count && (tokens[i+1].text=="int" || tokens[i+1].text=="uint") && tokens[i+3].text=="=" && tokens[i+5].text==";" {
            value,ok:=uniform_integer(tokens[i+4].text,constants);if ok array_add(*constants,.{tokens[i+2].text,value});i+=6;continue;
        }
        if tokens[i].text=="struct" && i+2<tokens.count && tokens[i+2].text=="{" {
            name:=tokens[i+1].text;end:=uniform_close(tokens,i+2,"{","}");if end<0 {uniform_storage_fail(plan,"Malformed GLSL struct.");return false;}
            layout:GL_Uniform_Type_Layout;layout.known=true;layout.alignment=16;layout.signature=uniform_hash(name);j:=i+3;
            while j<end {
                field_type:=tokens[j].text;j+=1;
                while j<end {
                    member:=tokens[j].text;j+=1;
                    field:=uniform_array_layout(tokens,*j,uniform_type_layout(field_type,structures),constants);
                    if !field.known {uniform_storage_fail(plan,tprint("Cannot account for GLSL field %.% (%).",name,member,field_type));return false;}
                    layout.bytes=uniform_align(layout.bytes,field.alignment)+field.bytes;layout.alignment=max(layout.alignment,field.alignment);
                    layout.components+=field.components;layout.samplers+=field.samplers;layout.signature=uniform_hash(member,layout.signature)^field.signature;
                    if j>=end || (tokens[j].text!="," && tokens[j].text!=";") {uniform_storage_fail(plan,"Unsupported GLSL struct member syntax.");return false;}
                    separator:=tokens[j].text;j+=1;if separator==";" break;
                }
            }
            layout.bytes=uniform_align(layout.bytes,layout.alignment);array_add(*structures,.{name,layout,tokens[end].end});i=end+1;continue;
        }
        if tokens[i].text=="{" {end:=uniform_close(tokens,i,"{","}");if end<0 return false;i=end+1;continue;}
        if tokens[i].text!="uniform" {i+=1;continue;}
        start:=i;if i+2>=tokens.count {uniform_storage_fail(plan,"Incomplete uniform declaration.");return false;}
        type_name:=tokens[i+1].text;name:=tokens[i+2].text;cursor:=i+3;
        layout:=uniform_array_layout(tokens,*cursor,uniform_type_layout(type_name,structures),constants);
        if !layout.known {uniform_storage_fail(plan,tprint("Cannot account for GLSL uniform % (%).",name,type_name));return false;}
        ready:s64;for type:structures if type.name==type_name ready=type.ready;
        initializer:=cursor<tokens.count && tokens[cursor].text=="=";
        end:=cursor;while end<tokens.count && tokens[end].text!=";" end+=1;
        if end>=tokens.count {uniform_storage_fail(plan,"Unterminated uniform declaration.");return false;}
        found:=false;
        for *field:plan.fields if field.name==name {
            if field.signature!=layout.signature || field.components!=layout.components || field.samplers!=layout.samplers {uniform_storage_fail(plan,tprint("Uniform % has incompatible declarations across stages.",name));return false;}
            field.type_ready[stage]=ready;field.stages|=cast(u32)1<<stage;field.ranges[stage]=.{tokens[start].start,tokens[end].end};field.eligible=field.eligible && !initializer;found=true;break;
        }
        if !found {
            push_allocator(plan.allocator);
            field:GL_Uniform_Storage_Field;
            field.name=copy_string(name);field.declaration=copy_string(slice(source,tokens[i+1].start,tokens[cursor-1].end-tokens[i+1].start));
            field.array_count=layout.array_count;
            field.components=layout.components;field.byte_size=layout.bytes;field.alignment=layout.alignment;field.samplers=layout.samplers;field.signature=layout.signature;
            field.type_ready[stage]=ready;field.stages=cast(u32)1<<stage;field.eligible=layout.samplers==0 && !initializer;field.ranges[stage]=.{tokens[start].start,tokens[end].end};array_add(*plan.fields,field);
        }
        i=end+1;
    }
    return true;
}
