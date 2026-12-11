GL_Hint_Value :: enum u32 #specified {
    DONT_CARE :: GL_DONT_CARE;
    FASTEST :: GL_FASTEST;
    NICEST :: GL_NICEST;
}

GL_Hints :: struct {
    line_smoothing, polygon_smoothing, texture_compression, fragment_shader_derivative: GL_Hint_Value;
}

