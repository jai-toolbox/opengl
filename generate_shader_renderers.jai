#import "Basic";
#import "Math";
#import "GL";
#import "String";
#import "File";
#import "File_Utilities";
#import "Hash_Table";

#import,file "generation/first_fit_virtual_allocator.jai";
using #import "tbx/opengl/wrapper";

create_shader_program :: (vertex_source: string, fragment_source: string) -> program_handle: GL_Shader_Program_Handle, success: bool {
    return 0, false;
}

#load "generation/renderer_generation_per_shader.jai";

main :: () {
    create_code_to_render_stuff_with_shader_program_files();
}
