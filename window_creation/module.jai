// Windows created here share one OpenGL context on the render thread. All GL
// objects, including VAOs, survive switching drawables and closing another window.
#import "Basic";
#import "GL";
#import "tbx/opengl";
WC :: #import "Window_Creation";

create_opengl_window :: (width: s32, height: s32, title: string) -> WC.Window_Type {
    surface: Window_Surface;
    surface.window = WC.create_window(width, height, title);
    if !surface.window return WC.WT.INVALID_WINDOW;

    first := surfaces.count == 0;
    if !open_drawable(*surface, first) || !select_drawable(surface) {
        log_error("Could not initialize the OpenGL drawable for '%'.", title);
        if first && native_context detach_drawable();
        close_drawable(surface);
        if first release_native_context();
        return WC.WT.INVALID_WINDOW;
    }
    if first {
        gl = .{};
        gl_load(*gl);
        if !gl_use_context_state(*context_metadata,newly_created=true) {
            log_error("Window creation requires an OpenGL %.% capable context.", GL_TARGET_MAJOR_VERSION, GL_TARGET_MINOR_VERSION);
            detach_drawable();
            close_drawable(surface);
            release_native_context();
            gl_release_context_state(*context_metadata);
            return WC.WT.INVALID_WINDOW;
        }
        gl_enable_debug_output(break_on_error = true);
    }
    array_add(*surfaces, surface);
    if !begin_window_frame(surface.window) {
        destroy_opengl_window(surface.window);
        return WC.WT.INVALID_WINDOW;
    }
    return surface.window;
}

// Most GL commands use the calling thread's current context. This call activates
// the shared context on the window's drawable, which supplies framebuffer 0.
// Offscreen framebuffers are bound separately. On Linux, Windows, and macOS,
// an editor with a detached preview must reactivate its main window after drawing
// the preview. Otherwise its next draw to framebuffer 0 still goes to the preview.
// The backend skips the switch if the context and drawable are already current.
// Returns true on success. An unknown window or a failed activation returns false.
make_window_current :: (window: WC.Window_Type) -> bool {
    for surface: surfaces if surface.window == window {
        if !select_drawable(surface) return false;
        return gl_use_context_state(*context_metadata);
    }
    return false;
}

// prepare the window for rendering. The caller clears, draws, and presents the frame.
begin_window_frame :: (window: WC.Window_Type) -> (ok: bool, width: s32, height: s32) {
    // Activate this drawable and the shared context on the calling thread. Stop on
    // failure so the GL calls below cannot change another window's render state.
    if !make_window_current(window) return false, 0, 0;

    // Read the current size in backing pixels so resizes and display scale changes
    // are reflected in this frame's viewport.
    _, _, width, height, success := WC.get_dimensions(window, false);
    if !success return false, 0, 0;

    // Let AppKit refresh the drawable after a change to its view or backing scale.
    #if OS == .MACOS AppKit.NSOpenGLContext.update(native_context);

    // Making the context current preserves its framebuffer binding. An offscreen
    // pass may have left an FBO bound, so select the window's back buffer for drawing.
    gl_bind_default_framebuffer(.FRAMEBUFFER);
    gl_set_draw_buffer_for_bound_draw_framebuffer(.BACK);

    // The viewport also persists. Map the frame to the full drawable even if the
    // previous pass used a smaller texture or only part of the window.
    gl_set_viewport_rectangle(0, 0, cast(GLsizei) width, cast(GLsizei) height);

    // Give the engine and UI the same pixel dimensions used for rendering.
    return true, width, height;
}

present_window :: (window: WC.Window_Type) {
    for surface: surfaces if surface.window == window {
        if select_drawable(surface) swap_drawable(surface);
        else log_error("Could not make the OpenGL window current for presentation.");
        return;
    }
}

destroy_opengl_window :: (window: WC.Window_Type) {
    for surface, i: surfaces if surface.window == window {
        retiring := surface;
        array_ordered_remove_by_index(*surfaces, i);
        if surfaces.count {
            // Move the context off the retiring drawable before releasing it.
            if is_current_drawable(retiring) {
                if !select_drawable(surfaces[0]) {
                    log_error("Could not activate the surviving OpenGL window.");
                    detach_drawable();
                }
            }
        } else {
            detach_drawable();
            gl_release_context_state(*context_metadata);
        }
        close_drawable(retiring);
        if !surfaces.count {
            release_native_context();
            // This global array is reused when the next window opens.
            array_reset(*surfaces);
        }
        return;
    }
}

#scope_module
surfaces: [..] Window_Surface;
context_metadata: GL_State;
#if OS == {
    case .LINUX;   #load "linux.jai";
    case .WINDOWS; #load "windows.jai";
    case .MACOS;   #load "macos.jai";
    case; #assert false, "No native OpenGL window backend on this platform.";
}
