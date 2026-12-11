#version 330 core
// Generated from Jai procedure lightmapped_lit_material_vertex_shader.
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
struct Lit_Material_Transform_Result {
    vec4 position;
    vec3 normal;
    vec3 tangent;
};
struct GLSL_Vertex_Shader_Input_Built_In_Variables {
    int vertex_index;
    int instance_index;
};
struct Lit_Material_Vertex {
    vec3 position;
    vec3 normal;
    vec3 tangent;
    vec2 uv;
    int material_index;
    uint local_to_world_index;
    GLSL_Vertex_Shader_Input_Built_In_Variables gpu;
};
struct Lightmapped_Lit_Material_Vertex {
    Lit_Material_Vertex lit_material;
    vec2 lightmap_uv;
};
in vec3 position;
in vec3 normal;
in vec3 tangent;
in vec2 uv;
in int material_index;
in uint local_to_world_index;
in vec2 lightmap_uv;
out vec3 passthrough_world_position;
out vec3 passthrough_normal;
out vec3 passthrough_tangent;
out vec2 passthrough_uv;
flat out int passthrough_material_index;
out vec2 passthrough_lightmap_uv;
uniform mat4 local_to_world_matrices[1024];
uniform mat4 world_to_camera;
uniform mat4 camera_to_clip;

Lit_Material_Transform_Result jai_lit_material_world_geometry(mat4 local_to_world, Lit_Material_Vertex jai_var_input) {
    vec4 p = (local_to_world * vec4(jai_var_input.position.x, jai_var_input.position.y, jai_var_input.position.z, 1.0));
    vec4 n = (local_to_world * vec4(jai_var_input.normal.x, jai_var_input.normal.y, jai_var_input.normal.z, 0.0));
    vec4 t = (local_to_world * vec4(jai_var_input.tangent.x, jai_var_input.tangent.y, jai_var_input.tangent.z, 0.0));
    return Lit_Material_Transform_Result(p, normalize(vec3(n.x, n.y, n.z)), normalize(vec3(t.x, t.y, t.z)));
}

void main() {
    Lightmapped_Lit_Material_Vertex jai_var_input;
    jai_var_input.lit_material.position = position;
    jai_var_input.lit_material.normal = normal;
    jai_var_input.lit_material.tangent = tangent;
    jai_var_input.lit_material.uv = uv;
    jai_var_input.lit_material.material_index = material_index;
    jai_var_input.lit_material.local_to_world_index = local_to_world_index;
    jai_var_input.lit_material.gpu.vertex_index = gl_VertexID;
    jai_var_input.lit_material.gpu.instance_index = gl_InstanceID;
    jai_var_input.lightmap_uv = lightmap_uv;
    Lit_Material_Transform_Result world = jai_lit_material_world_geometry(local_to_world_matrices[jai_var_input.lit_material.local_to_world_index], jai_var_input.lit_material);
    gl_Position = ((camera_to_clip * world_to_camera) * world.position);
    passthrough_world_position = vec3(world.position.x, world.position.y, world.position.z);
    passthrough_normal = world.normal;
    passthrough_tangent = world.tangent;
    passthrough_uv = jai_var_input.lit_material.uv;
    passthrough_material_index = jai_var_input.lit_material.material_index;
    passthrough_lightmap_uv = jai_var_input.lightmap_uv;
}
