# OpenGL shaders

These shaders belong to the `tbx/opengl` backend and are kept beside the code
that owns their OpenGL programs.

## Directory layout

- `src/` contains the hand-written legacy GLSL and its local `#include` files.
- `out/` contains the preprocessed legacy GLSL consumed by OpenGL renderers.
- `generated/` contains GLSL translated from the backend-neutral virtual GPU Jai
  sources in `tbx/virtual_gpu_rendering/shaders`.
- `programs/` describes the vertex/fragment pair and renderer options for each
  generated OpenGL renderer.

The generated renderer files embed their GLSL at Jai compile time using paths
relative to `tbx/opengl`. Applications therefore do not need to copy an
additional `data/shaders` tree beside their executable.

## Regeneration

From a project root containing `modules/tbx`, run:

```sh
/path/to/jai/bin/jai-linux modules/tbx/opengl/generation/regenerate_shaders.jai
```

That command performs the complete sequence:

1. Preprocess `shaders/src` into `shaders/out`.
2. Run `virtual_gpu_rendering/tools/generate_shaders.jai` to translate
   the shared Jai shaders into `shaders/generated` and write their `.program`
   descriptors into `shaders/programs`.
3. Read those descriptors and regenerate the OpenGL renderer files in `renderers/`.

The shared module owns shader selection, Jai-to-GLSL compilation and descriptor
generation. OpenGL owns descriptor reading and renderer generation. The shared
tool accepts output directories from its caller and imports no graphics backend.

OpenGL still compiles and links the embedded GLSL into driver-specific programs
when each renderer is initialized.

## Sampler names

The shared [`better_api.glsl`](../../virtual_gpu_rendering/glsl/better_api.glsl)
defines `TextureUnitSampler1D`, `TextureUnitSampler2D`, `TextureUnitSampler3D`,
`TextureUnitSampler2DArray`, `TextureUnitSamplerCube`, `TextureUnitSamplerCubeArray`
and `TextureUnitSamplerBuffer` as aliases for the native GLSL sampler types.
A sampler uniform stores a texture-unit index. Its type selects the texture
target binding on that unit. These macros only change the names.

Jai-to-GLSL generation inserts the shared definitions after `#version` and
extension directives. A `#line` directive identifies the definition file as
source 1 and restores source 0 for the generated procedure. Legacy GLSL uses
the existing include preprocessor, which expands the same file before OpenGL
compilation. Renderer reflection resolves the aliases from that definition file.

Application-specific Jai pipelines write their own GLSL and `.program`
descriptor together in the requested output directory. The same descriptor
processor generates their OpenGL renderers. Optional `jai_bindings` preserve
native vertex and uniform types for the generated upload helpers.

## Navigating to a Jai shader

Each renderer generated from a Jai pipeline declares `<Program>_original_vertex_shader`
and `<Program>_original_fragment_shader` near the top of the file. Follow either
symbol to its shader procedure. The descriptor records the procedure name and its
Jai module. For application-local procedures outside the configured module roots,
the descriptor records a relative source path and the host must bring the procedure
into scope when loading the renderer. A pipeline can supply its public module
through the corresponding `original_vertex_shader.module_name` or
`original_fragment_shader.module_name` option.

The selection outline is authored in `tbx/virtual_gpu_rendering/shaders/selection_outline.jai`.
Its fragment output carries a discard flag. GLSL discards that fragment and the
software rasterizer skips its color and depth writes.
