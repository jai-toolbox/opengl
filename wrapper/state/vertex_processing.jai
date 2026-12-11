GL_Provoking_Vertex :: enum u32 #specified {
    FIRST :: GL_FIRST_VERTEX_CONVENTION;
    LAST :: GL_LAST_VERTEX_CONVENTION;
}

GL_Vertex_Processing_State :: struct {
    primitive_restart: bool;
    restart_index: u32;
    provoking_vertex: GL_Provoking_Vertex;
    current_attributes: [..]GL_Current_Vertex_Attribute;
}

