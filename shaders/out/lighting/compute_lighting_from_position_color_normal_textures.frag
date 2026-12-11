#version 330 core
// Begin include: ../../../../virtual_gpu_rendering/glsl/better_api.glsl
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
// End include: ../../../../virtual_gpu_rendering/glsl/better_api.glsl

out vec4 frag_color;
  
in vec2 texture_coordinate;

uniform TextureUnitSampler2D position_texture;
uniform TextureUnitSampler2D normal_texture;
uniform TextureUnitSampler2D color_texture;

struct Light {
    vec3 position;
    vec3 color;
};

const int MAX_LIGHTS = 32;
uniform Light lights[MAX_LIGHTS];
uniform vec3 camera_position;

// Begin include: blinn_phong.glsl
vec3 compute_specular_blinn_phong(vec3 light_dir, vec3 view_dir, vec3 normal, float specular_strength, float shininess, vec3 light_color) {
    float ndotl = max(dot(normal, light_dir), 0.0);

    vec3 halfway_dir = normalize(light_dir + view_dir);
    float spec_angle = max(dot(normal, halfway_dir), 0.0);
    float specular_term = pow(spec_angle, shininess);

    // Scale specular by ndotl to fade it as the light moves away from the surface
    return specular_strength * specular_term * ndotl * light_color;
}
// End include: blinn_phong.glsl

void main() {             
    vec3 world_space_position = texture(position_texture, texture_coordinate).rgb;
    vec3 normal = texture(normal_texture, texture_coordinate).rgb;
    vec3 color = texture(color_texture, texture_coordinate).rgb;
    // don't have support for specmaps yet.
    // float Specular = texture(gAlbedoSpec, TexCoords).a;
    float specular_strength = 0.5;
    float shininess = 64.0;
    
    vec3 lighting = color * 0.1; // hard-coded ambient component
    vec3 camera_to_frag_pos_dir = normalize(camera_position - world_space_position);

    for(int i = 0; i < MAX_LIGHTS; ++i) {
        vec3 light_dir = normalize(lights[i].position - world_space_position);

        // diffuse
        // note that a negative dot product means the angle between the normal and light
        // is greater than 90 degrees so light cannot hit that, so we make sure to 
        // make the diff 0 in those cases using max
        float diff = max(dot(normal, light_dir), 0.0);
        vec3 diffuse = diff * color * lights[i].color;

        vec3 specular = compute_specular_blinn_phong(light_dir, camera_position, normal, specular_strength, shininess, lights[i].color);

        lighting += diffuse + specular;
    }

    frag_color = vec4(lighting, 1.0);

}  
