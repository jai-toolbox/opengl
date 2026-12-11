Camera_Infinite_Grid :: struct {
    renderer: Camera_Infinite_Grid_Renderer;
}

Grid_Plane :: enum s32 {
    XZ :: 0;  // horizontal ground plane (Y = 0)
    XY :: 1;  // vertical front/back wall (Z = 0)
    YZ :: 2;  // vertical side wall (X = 0)
}

// Render the perspective grid repeatedly over a small clip-depth interval.
// A coplanar surface consequently produces a stable, soft ghost of the grid
// instead of whichever fragments happen to win an equal-depth test.
GRID_DEPTH_PASS_COUNT       :: 4;
GRID_CLIP_DEPTH_OFFSET_BACK ::  0.00025;
GRID_CLIP_DEPTH_OFFSET_FRONT :: -0.00020;

init :: (using grid: *Camera_Infinite_Grid) {
    assert(init(*renderer), "Failed to initialize the grid renderer");
}

deinit :: (using grid: *Camera_Infinite_Grid) {
    deinit(*renderer);
}

render :: (using grid: *Camera_Infinite_Grid, 
           camera_to_clip: Matrix4, 
           world_to_camera: Matrix4, 
           camera_position: Vector3,
           plane: Grid_Plane = .XZ,
           grid_size: float32 = 100.0,
           place_at_far_depth := false) {

    // The grid is an overlay over the completed scene depth. LEQUAL lets the
    // far-plane orthographic grid appear over cleared depth while all scene
    // geometry remains in front of it.
    gl_discard_fragments_that_fail_depth_test();
    gl_set_depth_test_pass_condition(.LESS_OR_EQUAL);
    gl_set_depth_writes(GL_FALSE);
    gl_enable_blending();
    gl_set_blend_equation_factors(.SRC_ALPHA, .ONE_MINUS_SRC_ALPHA);

    set_uniform(*renderer, *renderer.uniform_bindings.camera_to_clip, camera_to_clip);
    set_uniform(*renderer, *renderer.uniform_bindings.world_to_camera, world_to_camera);
    set_uniform(*renderer, *renderer.uniform_bindings.camera_position, camera_position);
    set_uniform(*renderer, *renderer.uniform_bindings.grid_size, grid_size);
    set_uniform(*renderer, *renderer.uniform_bindings.grid_plane, cast(s32) plane);
    set_uniform(*renderer, *renderer.uniform_bindings.grid_at_far_depth, place_at_far_depth);

    if place_at_far_depth {
        set_uniform(*renderer, *renderer.uniform_bindings.grid_clip_depth_offset, 0.0);
        set_uniform(*renderer, *renderer.uniform_bindings.grid_pass_alpha, 1.0);
        render(*renderer);
    } else {
        for pass_index: 0..GRID_DEPTH_PASS_COUNT - 1 {
            // Four iterations begin at t={0,.25,.5,.75}. Leaving the final
            // endpoint unused keeps the last pass from being pulled fully in
            // front of coplanar scene geometry.
            factor := cast(float32) pass_index / cast(float32) GRID_DEPTH_PASS_COUNT;
            depth_offset := GRID_CLIP_DEPTH_OFFSET_BACK
                + (GRID_CLIP_DEPTH_OFFSET_FRONT - GRID_CLIP_DEPTH_OFFSET_BACK) * factor;
            pass_alpha := 1.0 / cast(float32) (1 << pass_index);
            set_uniform(*renderer, *renderer.uniform_bindings.grid_clip_depth_offset, depth_offset);
            set_uniform(*renderer, *renderer.uniform_bindings.grid_pass_alpha, pass_alpha);
            render(*renderer);
        }
    }

    // Restore the standard scene-rendering state expected by later passes.
    gl_set_depth_writes(GL_TRUE);
    gl_set_depth_test_pass_condition(.LESS);
    gl_disable_blending();
}
