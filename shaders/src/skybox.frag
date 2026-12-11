#version 330 core
#include "../../../virtual_gpu_rendering/glsl/better_api.glsl"

#include "tone_mapping.glsl"

in vec3 cubemap_direction;

uniform TextureUnitSamplerCube skybox_cubemap;
uniform float exposure;

out vec4 frag_color;

void main() {
    vec3 color = texture(skybox_cubemap, cubemap_direction).rgb;
    color = max(color, vec3(0.0));
    color *= exposure;
    color = tone_map_aces_to_srgb(color);
    frag_color = vec4(color, 1.0);
}
