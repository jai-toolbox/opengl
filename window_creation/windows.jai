#scope_module
W :: #import "Windows";
// Window_Creation installs Jai Input's window procedure when it registers the window class.
Input :: #import "Input";
native_context: W.HGLRC;
pixel_format: s32;
pixel_format_descriptor: W.PIXELFORMATDESCRIPTOR;
Window_Surface :: struct { window: WC.Window_Type; dc: W.HDC; }

open_drawable :: (surface: *Window_Surface, first: bool) -> bool {
    if first {
        native_context, surface.dc = wgl_create_context(surface.window, null, GL_TARGET_MAJOR_VERSION, GL_TARGET_MINOR_VERSION, wanted_msaa = 0);
        if !native_context return false;
        pixel_format = W.GetPixelFormat(surface.dc);
        return W.DescribePixelFormat(surface.dc, pixel_format, size_of(W.PIXELFORMATDESCRIPTOR), *pixel_format_descriptor) != 0;
    }
    surface.dc = W.GetDC(surface.window);
    return surface.dc != null && W.SetPixelFormat(surface.dc, pixel_format, *pixel_format_descriptor) != 0;
}

is_current_drawable :: (surface: Window_Surface) -> bool {
    return W.wglGetCurrentContext() == native_context && W.wglGetCurrentDC() == surface.dc;
}

select_drawable :: (surface: Window_Surface) -> bool {
    return is_current_drawable(surface) || W.wglMakeCurrent(surface.dc, native_context) != 0;
}

swap_drawable :: (surface: Window_Surface) { W.SwapBuffers(surface.dc); }
detach_drawable :: () { W.wglMakeCurrent(null, null); }
close_drawable :: (surface: Window_Surface) {
    if surface.dc W.ReleaseDC(surface.window, surface.dc);
    W.DestroyWindow(surface.window);
}
release_native_context :: () {
    if native_context W.wglDeleteContext(native_context);
    native_context = null;
}
