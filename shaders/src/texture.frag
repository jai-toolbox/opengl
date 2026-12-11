#version 330 core
#include "../../../virtual_gpu_rendering/glsl/better_api.glsl"

in vec2 texture_coordinate;

uniform TextureUnitSampler2D texture_sampler;
out vec4 frag_color;

void main() {
    frag_color = texture(texture_sampler, texture_coordinate);
}
