#version 330 core
// Begin include: ../../../virtual_gpu_rendering/glsl/better_api.glsl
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
// End include: ../../../virtual_gpu_rendering/glsl/better_api.glsl

// Begin include: tone_mapping.glsl
/*
Stephen Hill's ACES RRT/ODT fit, adapted to GLSL from BakingLab/ACES.hlsl:
https://github.com/TheRealMJP/BakingLab/blob/master/BakingLab/ACES.hlsl
This is a real-time approximation of the ACES 1 display transform for linear
sRGB input, not the complete ACES reference color-management pipeline.

MIT License
Copyright (c) 2016 MJP

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:
The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.
THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
*/

// Returns display-linear RGB. Apply the sRGB transfer function exactly once
// afterward, or let an sRGB framebuffer encode it (never both).
vec3 aces_fitted(vec3 scene_linear_rgb) {
    vec3 color = max(scene_linear_rgb, vec3(0.0));
    // Explicit row dot-products avoid HLSL/GLSL matrix-layout ambiguity.
    vec3 working = vec3(
        dot(vec3(0.59719, 0.35458, 0.04823), color),
        dot(vec3(0.07600, 0.90834, 0.01566), color),
        dot(vec3(0.02840, 0.13383, 0.83777), color)
    );
    vec3 numerator = working * (working + 0.0245786) - 0.000090537;
    vec3 denominator = working * (0.983729 * working + 0.4329510) + 0.238081;
    vec3 fitted = numerator / denominator;
    vec3 display_linear = vec3(
        dot(vec3(1.60475, -0.53108, -0.07367), fitted),
        dot(vec3(-0.10208, 1.10813, -0.00605), fitted),
        dot(vec3(-0.00327, -0.07276, 1.07602), fitted)
    );
    return clamp(display_linear, 0.0, 1.0);
}

vec3 tone_map_aces_to_srgb(vec3 scene_linear_rgb) {
    vec3 linear = aces_fitted(scene_linear_rgb);
    vec3 low = 12.92 * linear;
    vec3 high = 1.055 * pow(linear, vec3(1.0 / 2.4)) - 0.055;
    return mix(high, low, lessThanEqual(linear, vec3(0.0031308)));
}
// End include: tone_mapping.glsl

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
