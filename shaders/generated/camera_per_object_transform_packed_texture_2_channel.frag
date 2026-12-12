#version 330 core
// Generated from Jai procedure packed_two_channel_fragment_shader.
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
in vec2 passthrough_uv0;
flat in int passthrough_page0;
flat in int passthrough_bounds0;
in vec2 passthrough_uv1;
flat in int passthrough_page1;
flat in int passthrough_bounds1;
layout(location=0) out vec4 gpu_rendering_pipeline_stage_attachment_color;
uniform TextureUnitSampler2DArray packed_textures;
uniform TextureUnitSampler1D packed_texture_bounding_boxes;

vec4 jai_sample_packed_channel(TextureUnitSampler2DArray textures, TextureUnitSampler1D bounding_boxes, vec2 uv, int page, int bounds_index) {
    vec4 bounds = texture(bounding_boxes, (float(bounds_index) / 1024.0));
    vec2 wrapped = vec2((mod((uv.x - bounds.x), bounds.z) + bounds.x), (mod((uv.y - bounds.y), bounds.w) + bounds.y));
    return texture(textures, vec3(wrapped.x, wrapped.y, float(page)));
}

void main() {
    vec4 a = jai_sample_packed_channel(packed_textures, packed_texture_bounding_boxes, passthrough_uv0, passthrough_page0, passthrough_bounds0);
    vec4 b = jai_sample_packed_channel(packed_textures, packed_texture_bounding_boxes, passthrough_uv1, passthrough_page1, passthrough_bounds1);
    gpu_rendering_pipeline_stage_attachment_color = vec4((a.x * b.x), (a.y * b.y), (a.z * b.z), a.w);
}
