#import "tbx/opengl/glsl_declarations";
// Reuse the storage planner's lexer/constants, but retain declared member paths
// for host caches. This is declaration handling, not a uniform-name policy.
GLSL_Uniform_Declaration :: struct {
    type_name, name: string;
    dimensions: [..] u32;
}
GLSL_Uniform_Structure :: struct {name:string;members:[..]GLSL_Uniform_Declaration;}

glsl_uniform_array_dimensions :: (tokens:[]GL_Uniform_Token,cursor:*s64,constants:[]GL_Uniform_Constant,out:*[..]u32)->bool {
    total:s64=1;
    while cursor.*<tokens.count && tokens[cursor.*].text=="[" {
        if cursor.*+2>=tokens.count || tokens[cursor.*+2].text!="]" return false;
        count,ok:=uniform_integer(tokens[cursor.*+1].text,constants);
        if !ok || count<=0 || count>65536 || total>65536/count return false;
        total*=count;array_add(out,cast(u32)count);cursor.*+=3;
    }
    return true;
}

glsl_expand_uniform_declaration :: (declaration:GLSL_Uniform_Declaration,path:string,
    structures:[]GLSL_Uniform_Structure,out:*[..]GLSL_Shader_Variable,dimension:int=0,depth:int=0)->bool {
    if depth>32 || out.count>=65536 return false;
    if dimension<declaration.dimensions.count {
        for i:0..declaration.dimensions[dimension]-1
            if !glsl_expand_uniform_declaration(declaration,tprint("%[%]",path,i),structures,out,dimension+1,depth+1) return false;
        return true;
    }
    for structure:structures if structure.name==declaration.type_name {
        for member:structure.members
            if !glsl_expand_uniform_declaration(member,tprint("%.%",path,member.name),structures,out,0,depth+1) return false;
        return true;
    }
    array_add(out,.{type_name=declaration.type_name,name=path});return true;
}

glsl_collect_uniform_leaves :: (source:string)->([..]GLSL_Shader_Variable,bool,string) {
    out:[..]GLSL_Shader_Variable;
    normalized,ok:=uniform_normalize_declarations(source);
    if !ok return out,false,"Unsupported GLSL uniform declaration syntax";
    constants:[..]GL_Uniform_Constant;tokens:=uniform_tokens(normalized,*constants);
    structures:[..]GLSL_Uniform_Structure;i:s64;
    while i<tokens.count {
        if tokens[i].text=="const" && i+5<tokens.count && (tokens[i+1].text=="int" || tokens[i+1].text=="uint") && tokens[i+3].text=="=" && tokens[i+5].text==";" {
            value,valid:=uniform_integer(tokens[i+4].text,constants);
            if valid array_add(*constants,.{tokens[i+2].text,value});i+=6;continue;
        }
        if tokens[i].text=="struct" && i+2<tokens.count && tokens[i+2].text=="{" {
            structure:GLSL_Uniform_Structure;structure.name=tokens[i+1].text;
            end:=uniform_close(tokens,i+2,"{","}");if end<0 return out,false,"Malformed GLSL uniform structure";
            j:=i+3;
            while j<end {
                type_name:=tokens[j].text;j+=1;
                while j<end {
                    member:GLSL_Uniform_Declaration;member.type_name=type_name;member.name=tokens[j].text;j+=1;
                    if !glsl_uniform_array_dimensions(tokens,*j,constants,*member.dimensions) return out,false,tprint("Unsupported GLSL array %.%",structure.name,member.name);
                    array_add(*structure.members,member);
                    if j>=end || (tokens[j].text!=";" && tokens[j].text!=",") return out,false,"Unsupported GLSL uniform member syntax";
                    separator:=tokens[j].text;j+=1;if separator==";" break;
                }
            }
            array_add(*structures,structure);i=end+1;continue;
        }
        if tokens[i].text=="{" {end:=uniform_close(tokens,i,"{","}");if end<0 return out,false,"Malformed GLSL scope";i=end+1;continue;}
        if tokens[i].text!="uniform" {i+=1;continue;}
        if i+2>=tokens.count return out,false,"Incomplete GLSL uniform declaration";
        declaration:GLSL_Uniform_Declaration;declaration.type_name=tokens[i+1].text;declaration.name=tokens[i+2].text;
        cursor:=i+3;
        if !glsl_uniform_array_dimensions(tokens,*cursor,constants,*declaration.dimensions) return out,false,tprint("Unsupported GLSL uniform array %",declaration.name);
        if !glsl_expand_uniform_declaration(declaration,declaration.name,structures,*out) return out,false,"Uniform declaration exceeds nesting/leaf generation limits";
        while cursor<tokens.count && tokens[cursor].text!=";" cursor+=1;
        if cursor>=tokens.count return out,false,"Unterminated GLSL uniform declaration";
        i=cursor+1;
    }
    return out,true,"";
}
