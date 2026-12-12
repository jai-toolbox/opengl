#scope_module
ObjC :: #import "Objective_C";
AppKit :: #import "Objective_C/AppKit";
native_context: *AppKit.NSOpenGLContext;
Window_Surface :: struct { window: WC.Window_Type; view: *AppKit.NSView; }

open_drawable :: (surface: *Window_Surface, first: bool) -> bool {
    ObjC.retain(surface.window);
    // AppKit offers 3.2 and 4.1 core profiles. The engine shaders require GLSL 330.
    if first native_context = nsgl_create_context(4, 1, wanted_msaa = 0);
    if !native_context return false;
    surface.view = AppKit.NSWindow.contentView(surface.window);
    if !surface.view return false;
    AppKit.NSView.setWantsBestResolutionOpenGLSurface(surface.view, ObjC.YES);
    return true;
}

is_current_drawable :: (surface: Window_Surface) -> bool {
    return AppKit.NSOpenGLContext.currentContext() == native_context &&
           AppKit.NSOpenGLContext.view(native_context) == surface.view;
}

select_drawable :: (surface: Window_Surface) -> bool {
    if !is_current_drawable(surface) {
        AppKit.NSOpenGLContext.setView(native_context, surface.view);
        AppKit.NSOpenGLContext.makeCurrentContext(native_context);
    }
    return is_current_drawable(surface);
}

swap_drawable :: (surface: Window_Surface) { AppKit.NSOpenGLContext.flushBuffer(native_context); }
detach_drawable :: () {
    ObjC.objc_msgSend_typed(native_context, ObjC.selector("clearDrawable"));
    ObjC.objc_msgSend_typed(ObjC.class(AppKit.NSOpenGLContext), ObjC.selector("clearCurrentContext"));
}
close_drawable :: (surface: Window_Surface) {
    AppKit.NSWindow.setDelegate(surface.window, null);
    AppKit.NSWindow.close(surface.window);
    ObjC.release(surface.window);
}
release_native_context :: () {
    if native_context ObjC.release(native_context);
    native_context = null;
}
