#version 330 core
// Generated from Jai procedure point_fragment_shader.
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
in vec3 passthrough_tint_rgb;
layout(location=0) out vec4 gpu_rendering_pipeline_stage_attachment_color;

void main() {
    bool jai_fragment_discarded = false;
    vec2 coord = ((gl_PointCoord * 2.0) - vec2(1.0, 1.0));
    if ((dot(coord, coord) > 1.0)) {
        jai_fragment_discarded = true;
        if (jai_fragment_discarded) discard;
        return;
    }
    gpu_rendering_pipeline_stage_attachment_color = vec4(passthrough_tint_rgb.x, passthrough_tint_rgb.y, passthrough_tint_rgb.z, 1.0);
    if (jai_fragment_discarded) discard;
}
