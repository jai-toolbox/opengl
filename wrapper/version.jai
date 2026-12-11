// The API target is selected at compile time, independently of the driver's version.
GL_TARGET_MAJOR_VERSION :: OPENGL_TARGET_MAJOR_VERSION;
GL_TARGET_MINOR_VERSION :: OPENGL_TARGET_MINOR_VERSION;

gl_version_meets_target :: (major:s32, minor:s32)->bool {
    return major > GL_TARGET_MAJOR_VERSION ||
        (major == GL_TARGET_MAJOR_VERSION && minor >= GL_TARGET_MINOR_VERSION);
}

gl_current_context_supports_target :: ()->bool {
    // Version queries below require a modern context and loaded entry points.
    if !gl.GL_VERSION_3_3 return false;
    major, minor:s32;
    glGetIntegerv(GL_MAJOR_VERSION, *major);
    glGetIntegerv(GL_MINOR_VERSION, *minor);
    return gl_version_meets_target(major, minor);
}
