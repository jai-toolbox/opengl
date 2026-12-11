GL_Stencil_Operation :: enum u32 #specified {
    KEEP :: GL_KEEP;
    ZERO :: GL_ZERO;
    REPLACE :: GL_REPLACE;
    INCREMENT :: GL_INCR;
    INCREMENT_WRAP :: GL_INCR_WRAP;
    DECREMENT :: GL_DECR;
    DECREMENT_WRAP :: GL_DECR_WRAP;
    INVERT :: GL_INVERT;
}

GL_Stencil_Face_State :: struct {
    comparison: GL_Depth_Comparison;
    reference: s32;
    value_mask, write_mask: u32;
    stencil_failure, depth_failure, depth_pass: GL_Stencil_Operation;
}

GL_Stencil_Test_State :: struct {
    enabled: bool;
    front, back: GL_Stencil_Face_State;
    clear_value: s32;
}

