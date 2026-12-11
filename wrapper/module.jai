// The main program can select a target on its first import of this module:
// GL_Config :: #import "tbx/opengl/wrapper"()(OPENGL_TARGET_MAJOR_VERSION = 4, OPENGL_TARGET_MINOR_VERSION = 1);
#module_parameters()(OPENGL_TARGET_MAJOR_VERSION := 3, OPENGL_TARGET_MINOR_VERSION := 3);

#scope_module
#import "Basic";
#import "String";
#import "Hash_Table";
#import "GL";
#import "Math";
#scope_export

#load "version.jai";

// See terminology.txt for naming conventions and OpenGL state ownership.

// API operations and resource helpers.
#load "operations/textures.jai";
#load "operations/texture_units.jai";
#load "operations/samplers.jai";
#load "operations/buffers.jai";
#load "operations/shader_programs.jai";
#load "operations/vertex_arrays.jai";
#load "operations/framebuffers.jai";
#load "operations/drawing.jai";
#load "operations/stencil.jai";
#load "operations/clipping.jai";
#load "operations/rasterization.jai";
#load "operations/color.jai";
#load "operations/multisampling.jai";
#load "operations/vertex_processing.jai";
#load "operations/hints.jai";
#load "operations/queries.jai";
#load "operations/helpers.jai";
#load "operations/texture_helpers.jai";
#load "operations/synchronization.jai";

// Context and resource state, formats, and capabilities.
#load "state/context_state.jai";
#load "state/texture_state.jai";
#load "state/image_formats.jai";
#load "state/sampling_state.jai";
#load "state/buffer_objects.jai";
#load "state/program_state.jai";
#load "state/vertex_values.jai";
#load "state/framebuffer_state.jai";
#load "state/render_state.jai";
#load "state/stencil.jai";
#load "state/color.jai";
#load "state/rasterization.jai";
#load "state/vertex_processing.jai";
#load "state/hints.jai";
#load "state/multisampling.jai";
#load "state/clipping.jai";
#load "state/initialization.jai";
#load "state/limits.jai";
#load "state/command_phases.jai";

// Scoped state recording and restoration.
#load "state/recording/state_changes.jai";
#load "state/recording/state_changes_bindings.jai";
#load "state/recording/state_recording_captures.jai";

// Uniform values, binding destinations, and storage planning.
#load "uniforms/uniforms.jai";
#load "uniforms/uniform_storage_plan.jai";
#load "uniforms/uniform_bindings.jai";
