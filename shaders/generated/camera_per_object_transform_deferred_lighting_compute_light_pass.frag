#version 330 core
// Generated from Jai procedure deferred_lighting_fragment_shader.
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
struct Deferred_Light {
    vec3 position;
    vec3 color;
};
in vec2 passthrough_uv;
layout(location=0) out vec4 gpu_rendering_pipeline_stage_attachment_color;
uniform TextureUnitSampler2D position_texture;
uniform TextureUnitSampler2D normal_texture;
uniform TextureUnitSampler2D color_texture;
uniform Deferred_Light lights[32];
uniform vec3 camera_position;

void main() {
    vec3 position = texture(position_texture, passthrough_uv).xyz;
    vec3 surface_normal = texture(normal_texture, passthrough_uv).xyz;
    vec3 color = texture(color_texture, passthrough_uv).xyz;
    vec3 lighting = (color * 0.1);
    for (int i = 0, jai_glsl_range_end_0 = 31; i <= jai_glsl_range_end_0; ++i) {
        Deferred_Light light = lights[i];
        vec3 light_dir = normalize((light.position - position));
        float diff = max(dot(surface_normal, light_dir), 0.0);
        vec3 diffuse = ((color * light.color) * diff);
        vec3 halfway = normalize((light_dir + camera_position));
        vec3 specular = (light.color * ((0.5 * pow(max(dot(surface_normal, halfway), 0.0), 64.0)) * diff));
        lighting += (diffuse + specular);
    }
    gpu_rendering_pipeline_stage_attachment_color = vec4(lighting.x, lighting.y, lighting.z, 1.0);
}
