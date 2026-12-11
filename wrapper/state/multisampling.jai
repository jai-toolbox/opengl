GL_Multisampling_State :: struct {
    enabled, alpha_to_coverage, alpha_to_one, coverage_enabled: bool;
    coverage_value: float32;
    coverage_inverted: bool;
    mask_enabled: bool;
    mask_words: [..]u32;
}

