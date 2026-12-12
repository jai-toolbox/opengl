#version 330 core
// Generated from Jai procedure hdr_blur_fragment_shader.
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
in vec2 passthrough_uv;
layout(location=0) out vec4 gpu_rendering_pipeline_stage_attachment_color;
uniform TextureUnitSampler2D source_texture;
uniform vec2 texel_step;

void main() {
    float weights[5];
    weights[0] = 0.227027;
    weights[1] = 0.1945946;
    weights[2] = 0.1216216;
    weights[3] = 0.054054;
    weights[4] = 0.016216;
    vec3 color = (texture(source_texture, passthrough_uv).xyz * weights[0]);
    for (int i = 1, jai_glsl_range_end_0 = 4; i <= jai_glsl_range_end_0; ++i) {
        vec2 offset = (texel_step * float(i));
        color += ((texture(source_texture, (passthrough_uv + offset)).xyz + texture(source_texture, (passthrough_uv - offset)).xyz) * weights[i]);
    }
    gpu_rendering_pipeline_stage_attachment_color = vec4(color.x, color.y, color.z, 1.0);
}
