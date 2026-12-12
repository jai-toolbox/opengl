#version 330 core
// Generated from Jai procedure hdr_fullscreen_vertex_shader.
// GLSL source 1 is tbx/virtual_gpu_rendering/glsl/better_api.glsl.
#line 1 1
// These macros give the native GLSL sampler types more descriptive names.
// They are naming aliases. A sampler uniform holds a texture-unit index,
// and its sampler type selects the matching target binding on that unit.
#ifndef TBX_BETTER_API_GLSL
#define TBX_BETTER_API_GLSL
#define TextureUnitSampler1D sampler1D
#define TextureUnitSampler2D sampler2D
#define TextureUnitSampler3D sampler3D
#define TextureUnitSampler2DArray sampler2DArray
#define TextureUnitSamplerCube samplerCube
#define TextureUnitSamplerCubeArray samplerCubeArray
#define TextureUnitSamplerBuffer samplerBuffer
#endif

#line 3 0
struct GLSL_Vertex_Shader_Input_Built_In_Variables {
    int vertex_index;
    int instance_index;
};
struct GLSL_Vertex_Shader_Output_Built_In_Variables {
    vec4 position;
};
out vec2 passthrough_uv;

void jai_fullscreen_quad_vertex_shader(GLSL_Vertex_Shader_Input_Built_In_Variables jai_var_input, out GLSL_Vertex_Shader_Output_Built_In_Variables jai_var_output) {
    int index = jai_var_input.vertex_index;
    float x = -(1.0);
    float y = -(1.0);
    if ((((index == 1) || (index == 2)) || (index == 3))) {
        x = 1.0;
    }
    if ((((index == 1) || (index == 3)) || (index == 5))) {
        y = 1.0;
    }
    jai_var_output.position = vec4(x, y, 0.0, 1.0);
}

void main() {
    GLSL_Vertex_Shader_Input_Built_In_Variables jai_var_input;
    jai_var_input.vertex_index = gl_VertexID;
    jai_var_input.instance_index = gl_InstanceID;
    GLSL_Vertex_Shader_Output_Built_In_Variables clip;
    jai_fullscreen_quad_vertex_shader(jai_var_input, clip);
    gl_Position = clip.position;
    passthrough_uv = ((clip.position.xy * 0.5) + vec2(0.5, 0.5));
}
