#scope_module
X :: #import "X11";
native_context: X.GLXContext;
framebuffer_config: X.GLXFBConfig;
Window_Surface :: struct {
    window: WC.Window_Type;
    drawable: X.GLXWindow;
    colormap: X.Colormap;
    input_context: X.XIC;
}

glx_lib :: #library,system "libGL";
glXDestroyWindow :: (display: *X.Display, drawable: X.GLXWindow) #foreign glx_lib;

open_drawable :: (surface: *Window_Surface, first: bool) -> bool {
    // Window_Creation selected the visual/MSAA and created a colormap and input context.
    surface.input_context = X.x_global_input_context;
    attributes: X.XWindowAttributes;
    if !X.XGetWindowAttributes(X.x_global_display, surface.window, *attributes) return false;
    surface.colormap = attributes.colormap;
    if first {
        native_context, framebuffer_config = glx_create_context(surface.window, GL_TARGET_MAJOR_VERSION, GL_TARGET_MINOR_VERSION);
        if !native_context return false;
    }
    surface.drawable = X.glXCreateWindow(X.x_global_display, framebuffer_config, surface.window, null);
    return surface.drawable != 0;
}

is_current_drawable :: (surface: Window_Surface) -> bool {
    return X.glXGetCurrentContext() == native_context && glXGetCurrentDrawable() == surface.drawable;
}

select_drawable :: (surface: Window_Surface) -> bool {
    return is_current_drawable(surface) || X.glXMakeCurrent(X.x_global_display, surface.drawable, native_context) != 0;
}

swap_drawable :: (surface: Window_Surface) { X.glXSwapBuffers(X.x_global_display, surface.drawable); }
detach_drawable :: () { X.glXMakeCurrent(X.x_global_display, 0, null); }

close_drawable :: (surface: Window_Surface) {
    d := X.x_global_display;
    if surface.drawable glXDestroyWindow(d, surface.drawable);
    if surface.input_context X.XDestroyIC(surface.input_context);
    if X.x_global_input_context == surface.input_context {
        X.x_global_input_context = ifx surfaces.count then surfaces[surfaces.count - 1].input_context else null;
    }
    for id, i: X.x_global_windows if id == surface.window {
        array_ordered_remove_by_index(*X.x_global_windows, i);
        break;
    }
    X.XDestroyWindow(d, surface.window);
    if surface.colormap X.XFreeColormap(d, surface.colormap);
    X.XFlush(d);
}

release_native_context :: () {
    if native_context X.glXDestroyContext(X.x_global_display, native_context);
    native_context = null;
    framebuffer_config = null;
}
