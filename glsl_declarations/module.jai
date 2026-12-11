#scope_module
#import "Basic";
#import "String";
#scope_export

// Shared GLSL declaration lexing for host bindings and runtime storage planning.
GL_Uniform_Token :: struct { text:string;start,end:s64; }
GL_Uniform_Constant :: struct {name:string;value:s64;}

uniform_integer :: (text:string,constants:[]GL_Uniform_Constant)->(s64,bool) {
    for c:constants if c.name==text return c.value,true;
    value:s64;if !text.count return 0,false;
    for ch:text {if ch<#char"0" || ch>#char"9" return 0,false;value=value*10+ch-#char"0";if value>0x7fffffff return 0,false;}
    return value,true;
}
uniform_tokens :: (source:string,constants:*[..]GL_Uniform_Constant)->[..]GL_Uniform_Token {
    out:[..]GL_Uniform_Token;i:s64;
    while i<source.count {
        ch:=source[i];if ch==32 || ch==9 || ch==10 || ch==13 {i+=1;continue;}
        if ch==#char"#" {
            end:=i;while end<source.count && source[end]!=10 end+=1;
            line:=trim(slice(source,i+1,end-i-1));
            if starts_with(line,"define ") {
                parts:=split(trim(advance(line,7))," ");
                if parts.count>=2 {v,ok:=uniform_integer(parts[1],constants.*);if ok array_add(constants,.{parts[0],v});}
            }
            i=end;continue;
        }
        if ch==#char"/" && i+1<source.count && source[i+1]==#char"/" {while i<source.count && source[i]!=10 i+=1;continue;}
        if ch==#char"/" && i+1<source.count && source[i+1]==#char"*" {i+=2;while i+1<source.count && !(source[i]==#char"*" && source[i+1]==#char"/") i+=1;i=min(i+2,source.count);continue;}
        begin:=i;i+=1;
        if (ch>=#char"a" && ch<=#char"z") || (ch>=#char"A" && ch<=#char"Z") || ch==#char"_" || (ch>=#char"0" && ch<=#char"9") {
            while i<source.count {
                c:=source[i];if !((c>=#char"a" && c<=#char"z") || (c>=#char"A" && c<=#char"Z") || (c>=#char"0" && c<=#char"9") || c==#char"_") break;i+=1;
            }
        }
        array_add(*out,.{slice(source,begin,i-begin),begin,i});
    }
    return out;
}
uniform_close :: (tokens:[]GL_Uniform_Token,start:s64,opening:string,closing:string)->s64 {
    depth:s32;
    for i:start..tokens.count-1 {if tokens[i].text==opening depth+=1;if tokens[i].text==closing {depth-=1;if depth==0 return i;}}
    return -1;
}
uniform_normalize_declarations :: (source:string)->(string,bool) {
    allocator:=context.allocator;
    builder:String_Builder;init_string_builder(*builder);
    {
        push_allocator(temp);constants:[..]GL_Uniform_Constant;tokens:=uniform_tokens(source,*constants);cursor:s64;i:s64;
        while i<tokens.count {
            start:=i;
            if tokens[i].text=="layout" && i+1<tokens.count && tokens[i+1].text=="(" {
                end:=uniform_close(tokens,i+1,"(",")");if end<0 return "",false;
                if end+1<tokens.count && tokens[end+1].text=="uniform" i=end+1;
            }
            if tokens[i].text=="{" {end:=uniform_close(tokens,i,"{","}");if end<0 return "",false;i=end+1;continue;}
            if tokens[i].text!="uniform" {i+=1;continue;}
            uniform_start:=tokens[start].start;type_index:=i+1;
            while type_index<tokens.count && (tokens[type_index].text=="highp" || tokens[type_index].text=="mediump" || tokens[type_index].text=="lowp") type_index+=1;
            if type_index+1>=tokens.count return "",false;
            body_index:=type_index+1;
            push_allocator(allocator);
            append(*builder,slice(source,cursor,uniform_start-cursor));
            if tokens[body_index].text=="{" {
                end:=uniform_close(tokens,body_index,"{","}");if end<0 || end+1>=tokens.count return "",false;
                semi:=end+1;while semi<tokens.count && tokens[semi].text!=";" semi+=1;if semi>=tokens.count return "",false;
                body:=slice(source,tokens[body_index].end,tokens[end].start-tokens[body_index].end);
                if tokens[end+1].text==";" {
                    for raw_member:split(body,";") {member:=trim(raw_member);if member.count print_to_builder(*builder,"uniform %;\n",member);}
                } else {
                    type_name:=tprint("TbxImported_%",tokens[type_index].text);
                    print_to_builder(*builder,"struct % {%};\nuniform % %;\n",type_name,body,type_name,slice(source,tokens[end+1].start,tokens[semi].start-tokens[end+1].start));
                }
                cursor=tokens[semi].end;i=semi+1;continue;
            }
            // Split comma declarations without splitting constructor arguments.
            begin:=body_index;depth:s32;end:=begin;
            while end<tokens.count {
                t:=tokens[end].text;if t=="(" || t=="[" depth+=1;if t==")" || t=="]" depth-=1;
                if depth==0 && (t=="," || t==";") {
                    print_to_builder(*builder,"uniform % %;\n",tokens[type_index].text,slice(source,tokens[begin].start,tokens[end].start-tokens[begin].start));
                    begin=end+1;if t==";" break;
                }
                end+=1;
            }
            if end>=tokens.count return "",false;cursor=tokens[end].end;i=end+1;
        }
        push_allocator(allocator);append(*builder,advance(source,cursor));
    }
    return builder_to_string(*builder),true;
}
