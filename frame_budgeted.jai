/*
Because you cannot just use a job system on opengl stuff because it can only 
happen in the main thread then we need a system that can still allow us to run
asynchronous logic when it comes to working with opengl. 

This system is a solution to that. The solution is simple, break down big calls
into a sequence of small calls which can make progress at realtime scale.
*/

/*
When you borrow source memory it must remain valid until gl_budgeted_operations_complete
returns true. COPY is intended for stack data or other short-lived staging memory.
*/
GL_Budgeted_Data_Lifetime :: enum {
    BORROW_UNTIL_COMPLETE;
    COPY;
}

GL_Budgeted_Operation_Kind :: enum {
    ALLOCATE_BUFFER_STORAGE;
    UPDATE_BUFFER_SUBDATA;
    DEFINE_TEXTURE_1D;
    DEFINE_TEXTURE_2D;
    DEFINE_TEXTURE_3D;
    UPDATE_TEXTURE_3D_SUBIMAGE;
    UPDATE_COMPRESSED_TEXTURE_3D_SUBIMAGE;
    COPY_TEXTURE_ARRAY_PAGE;
}

// The operation's captured_texture_binding_target selects one concrete member.
// Queued work never stores a kind-erased texture name.
GL_Budgeted_Texture_Payload :: union {
    texture_1d: GL_Texture_Handle(.TEXTURE_1D);
    texture_2d: GL_Texture_Handle(.TEXTURE_2D);
    texture_3d: GL_Texture_Handle(.TEXTURE_3D);
    texture_1d_array: GL_Texture_Handle(.TEXTURE_1D_ARRAY);
    texture_2d_array: GL_Texture_Handle(.TEXTURE_2D_ARRAY);
    texture_rectangle: GL_Texture_Handle(.TEXTURE_RECTANGLE);
    texture_cube_map: GL_Texture_Handle(.TEXTURE_CUBE_MAP);
    texture_buffer: GL_Texture_Handle(.TEXTURE_BUFFER);
    texture_2d_multisample: GL_Texture_Handle(.TEXTURE_2D_MULTISAMPLE);
    texture_2d_multisample_array: GL_Texture_Handle(.TEXTURE_2D_MULTISAMPLE_ARRAY);
    texture_cube_map_array: GL_Texture_Handle(.TEXTURE_CUBE_MAP_ARRAY);
}

GL_Budgeted_Operation :: struct {
    kind: GL_Budgeted_Operation_Kind;

    binding_target: GLenum;
    captured_buffer: GL_Buffer_Handle;
    captured_texture: GL_Budgeted_Texture_Payload;
    captured_texture_generation: u64;
    captured_texture_unit: GL_Texture_Unit;
    captured_texture_binding_target: GL_Texture_Binding_Target;
    captured_vertex_array: GL_Vertex_Array_Handle;
    source_texture: GL_Texture_Handle(.TEXTURE_2D_ARRAY);
    source_texture_generation: u64;

    byte_offset: GLintptr;
    storage_byte_count: GLsizeiptr;
    usage: GLenum;

    mipmap_level: GLint;
    internal_format: GL_Texture_Internal_Format;
    border: GLint;
    x_offset: GLint;
    y_offset: GLint;
    z_offset: GLint;
    width: GLsizei;
    height: GLsizei;
    depth: GLsizei;
    pixel_format: GL_Pixel_Format;
    pixel_data_type: GL_Pixel_Data_Type;
    compression_format: GLenum;
    unpack_alignment: GLint = 4;
    unpack_row_length: GLint;
    unpack_skip_pixels: GLint;
    unpack_skip_rows: GLint;
    unpack_swap_bytes: GLint;

    data: *u8;
    data_byte_count: s64;
    owns_data: bool;

    bytes_per_row: s64;
    compressed_block_height: GLsizei;
    completed_byte_count: s64;
    completed_rows: s64;
    allocation_complete: bool;

    total_work: s64;
    completed_work: s64;
}

GL_Budgeter :: struct {
    operations: [..] GL_Budgeted_Operation;
    next_operation_index: int;

    total_work: s64;
    completed_work: s64;

    // a chunk is one atomic glBufferSubData call
    // it is modest so one call does not consume the entire frame budget on ordinary desktop drivers.
    // we could also dynamically choose this based on real timings made, for now this works.
    maximum_buffer_chunk_bytes: s64 = 1024 * 1024;
    maximum_texture_chunk_bytes: s64 = 1024 * 1024;

    #if OPENGL_ENABLE_BUDGETER_PROFILING {
        last_process_seconds: float64;
        maximum_process_seconds: float64;
        maximum_single_operation_seconds: float64;
        maximum_single_operation_kind: GL_Budgeted_Operation_Kind;
        maximum_single_operation_index: int = -1;
        maximum_single_operation_mipmap_level: GLint;
        maximum_single_operation_width: GLsizei;
        maximum_single_operation_height: GLsizei;
        maximum_single_operation_depth: GLsizei;
        maximum_single_operation_bytes_processed: s64;
    }
}

// Copy an already resident layer when growing an array. The caller owns both
// texture objects until all queued operations have completed.
gl_copy_texture_array_page :: (budgeter: *GL_Budgeter, source: GL_Texture_Handle(.TEXTURE_2D_ARRAY), destination: GL_Texture_Handle(.TEXTURE_2D_ARRAY),
    mip: GLint, page: GLint, side: GLsizei) {
    if !budgeter {
        gl.glCopyImageSubData(cast(GLuint) source.value, GL_TEXTURE_2D_ARRAY, mip, 0, 0, page,
            cast(GLuint) destination.value, GL_TEXTURE_2D_ARRAY, mip, 0, 0, page, side, side, 1);
        return;
    }
    operation := GL_Budgeted_Operation.{
        kind = .COPY_TEXTURE_ARRAY_PAGE, source_texture = source, source_texture_generation = gl_texture_object_generation(source),
        mipmap_level = mip, z_offset = page, width = side, height = side,
        total_work = cast(s64) side * side,
    };
    gl_budgeted_capture_texture(*operation, destination);
    array_add(*budgeter.operations, operation);
    budgeter.total_work += operation.total_work;
}

gl_budgeted_copy_or_borrow_data :: (
    data: *void,
    byte_count: s64,
    lifetime: GL_Budgeted_Data_Lifetime,
) -> result: *u8, owns_result: bool {
    if data == null || byte_count <= 0 return null, false;

    if lifetime == .BORROW_UNTIL_COMPLETE {
        return cast(*u8) data, false;
    }

    copied_data := cast(*u8) alloc(byte_count);
    memcpy(copied_data, data, byte_count);
    return copied_data, true;
}

gl_budgeted_append_operation :: (
    budgeter: *GL_Budgeter,
    operation: GL_Budgeted_Operation,
) {
    normalized_operation := operation;
    normalized_operation.total_work = max(cast(s64) 1, operation.total_work);
    array_add(*budgeter.operations, normalized_operation);
    budgeter.total_work += normalized_operation.total_work;
}

gl_budgeted_tracked_pixel_store_or_default :: (
    parameter_name: GLenum,
    default_value: GLint,
) -> GLint {
    value, was_set := gl_get_tracked_integer_pixel_storage_parameter(parameter_name);
    return ifx was_set then value else default_value;
}

gl_budgeted_capture_unpack_state :: (operation: *GL_Budgeted_Operation) {
    operation.unpack_alignment = gl_budgeted_tracked_pixel_store_or_default(GL_UNPACK_ALIGNMENT, 4);
    operation.unpack_row_length = gl_budgeted_tracked_pixel_store_or_default(GL_UNPACK_ROW_LENGTH, 0);
    operation.unpack_skip_pixels = gl_budgeted_tracked_pixel_store_or_default(GL_UNPACK_SKIP_PIXELS, 0);
    operation.unpack_skip_rows = gl_budgeted_tracked_pixel_store_or_default(GL_UNPACK_SKIP_ROWS, 0);
    operation.unpack_swap_bytes = gl_budgeted_tracked_pixel_store_or_default(GL_UNPACK_SWAP_BYTES, 0);
}

gl_budgeted_allocate_storage_for_buffer_bound_to_binding_target :: (
    budgeter: *GL_Budgeter,
    binding_target: GLenum,
    byte_count: GLsizeiptr,
    initial_data: *void,
    usage: GLenum,
    data_lifetime: GL_Budgeted_Data_Lifetime = .COPY,
) -> bool {
    buffer := gl_get_tracked_buffer_bound_to_binding_target(binding_target);
    if buffer == 0 {
        log_error("Cannot budget buffer allocation: no buffer is bound to target %", binding_target);
        return false;
    }

    copied_data, owns_data := gl_budgeted_copy_or_borrow_data(
        initial_data, cast(s64) byte_count, data_lifetime);
    data_bytes := ifx initial_data != null then cast(s64) byte_count else 0;
    gl_budgeted_append_operation(budgeter, .{
        kind = .ALLOCATE_BUFFER_STORAGE,
        binding_target = binding_target,
        captured_buffer = buffer,
        captured_vertex_array = gl_state.vertex_array,
        storage_byte_count = byte_count,
        usage = usage,
        data = copied_data,
        data_byte_count = data_bytes,
        owns_data = owns_data,
        total_work = cast(s64) byte_count + data_bytes,
    });
    return true;
}

gl_allocate_storage_for_buffer_bound_to_binding_target :: (
    budgeter: *GL_Budgeter,
    binding_target: GLenum,
    byte_count: GLsizeiptr,
    initial_data: *void,
    usage: GLenum,
    data_lifetime: GL_Budgeted_Data_Lifetime = .COPY,
) -> bool {
    if budgeter {
        return gl_budgeted_allocate_storage_for_buffer_bound_to_binding_target(
            budgeter,
            binding_target,
            byte_count,
            initial_data,
            usage,
            data_lifetime,
        );
    }

    gl_allocate_storage_for_buffer_bound_to_binding_target(
        binding_target,
        byte_count,
        initial_data,
        usage,
    );
    return true;
}

gl_budgeted_update_subdata_in_buffer_bound_to_binding_target :: (
    budgeter: *GL_Budgeter,
    binding_target: GLenum,
    byte_offset: GLintptr,
    byte_count: GLsizeiptr,
    data: *void,
    data_lifetime: GL_Budgeted_Data_Lifetime = .COPY,
) -> bool {
    if byte_count <= 0 return true;
    if data == null {
        log_error("Cannot budget % bytes of buffer data from a null pointer", byte_count);
        return false;
    }

    buffer := gl_get_tracked_buffer_bound_to_binding_target(binding_target);
    if buffer == 0 {
        log_error("Cannot budget buffer update: no buffer is bound to target %", binding_target);
        return false;
    }

    budgeted_data, owns_data := gl_budgeted_copy_or_borrow_data(
        data, cast(s64) byte_count, data_lifetime);
    gl_budgeted_append_operation(budgeter, .{
        kind = .UPDATE_BUFFER_SUBDATA,
        binding_target = binding_target,
        captured_buffer = buffer,
        captured_vertex_array = gl_state.vertex_array,
        byte_offset = byte_offset,
        data = budgeted_data,
        data_byte_count = cast(s64) byte_count,
        owns_data = owns_data,
        total_work = cast(s64) byte_count,
    });
    return true;
}

gl_update_subdata_in_buffer_bound_to_binding_target :: (
    budgeter: *GL_Budgeter,
    binding_target: GLenum,
    byte_offset: GLintptr,
    byte_count: GLsizeiptr,
    data: *void,
    data_lifetime: GL_Budgeted_Data_Lifetime = .BORROW_UNTIL_COMPLETE,
) -> bool {
    if budgeter {
        return gl_budgeted_update_subdata_in_buffer_bound_to_binding_target(
            budgeter,
            binding_target,
            byte_offset,
            byte_count,
            data,
            data_lifetime,
        );
    }

    gl_update_subdata_in_buffer_bound_to_binding_target(
        binding_target, byte_offset, byte_count, data);
    return true;
}

// For 1D and 3D uploads the native image target identifies the binding directly.
gl_budgeted_bound_texture_for_image :: ($image_target: GLenum) -> *GL_Texture_Binding_Metadata(cast(GL_Texture_Binding_Target) image_target) {
    Kind :: cast(GL_Texture_Binding_Target) image_target;
    bindings := gl_texture_binding_registry(Kind, gl_state);
    for *binding: bindings.* if binding.texture_unit == gl_state.active_texture_unit && binding.texture.value != 0 return binding;
    return null;
}

gl_budgeted_define_1d_image_for_texture_bound_to_binding_target_of_active_texture_unit :: (
    budgeter: *GL_Budgeter,
    $binding_target: GLenum,
    mipmap_level: GLint,
    internal_format: GL_Texture_Internal_Format,
    width: GLsizei,
    border: GLint,
    pixel_format: GL_Pixel_Format,
    pixel_data_type: GL_Pixel_Data_Type,
    pixels: *void,
    pixel_byte_count: s64 = 0,
    data_lifetime: GL_Budgeted_Data_Lifetime = .COPY,
) -> bool {
    binding := gl_budgeted_bound_texture_for_image(binding_target);
    if !binding {
        log_error("Cannot budget 1D texture definition: no texture is bound to target %", binding_target);
        return false;
    }

    budgeted_data, owns_data := gl_budgeted_copy_or_borrow_data(
        pixels, pixel_byte_count, data_lifetime);
    operation := GL_Budgeted_Operation.{
        kind = .DEFINE_TEXTURE_1D,
        binding_target = binding_target,
        captured_texture_unit = gl_state.active_texture_unit,
        mipmap_level = mipmap_level,
        internal_format = internal_format,
        width = width,
        border = border,
        pixel_format = pixel_format,
        pixel_data_type = pixel_data_type,
        data = budgeted_data,
        data_byte_count = pixel_byte_count,
        owns_data = owns_data,
        total_work = max(cast(s64) 1, pixel_byte_count),
    };
    gl_budgeted_capture_texture(*operation, binding.texture);
    gl_budgeted_capture_unpack_state(*operation);
    gl_budgeted_append_operation(budgeter, operation);
    return true;
}

gl_define_1d_image_for_texture_bound_to_binding_target_of_active_texture_unit :: (
    budgeter: *GL_Budgeter,
    $binding_target: GLenum,
    mipmap_level: GLint,
    internal_format: GL_Texture_Internal_Format,
    width: GLsizei,
    border: GLint,
    pixel_format: GL_Pixel_Format,
    pixel_data_type: GL_Pixel_Data_Type,
    pixels: *void,
    pixel_byte_count: s64 = 0,
    data_lifetime: GL_Budgeted_Data_Lifetime = .COPY,
) -> bool {
    if budgeter {
        return gl_budgeted_define_1d_image_for_texture_bound_to_binding_target_of_active_texture_unit(
            budgeter,
            binding_target,
            mipmap_level,
            internal_format,
            width,
            border,
            pixel_format,
            pixel_data_type,
            pixels,
            pixel_byte_count,
            data_lifetime,
        );
    }

    gl_define_1d_image_for_texture_bound_to_binding_target_of_active_texture_unit(
        binding_target,
        mipmap_level,
        internal_format,
        width,
        border,
        pixel_format,
        pixel_data_type,
        pixels,
    );
    return true;
}

gl_budgeted_define_2d_image_for_texture_bound_to_binding_target_of_active_texture_unit :: (
    budgeter: *GL_Budgeter,
    $texture_binding_target: GL_Texture_Binding_Target,
    image_target: GLenum,
    mipmap_level: GLint,
    internal_format: GL_Texture_Internal_Format,
    width: GLsizei,
    height: GLsizei,
    border: GLint,
    pixel_format: GL_Pixel_Format,
    pixel_data_type: GL_Pixel_Data_Type,
    pixels: *void,
    pixel_byte_count: s64 = 0,
    data_lifetime: GL_Budgeted_Data_Lifetime = .COPY,
) -> bool {
    texture := gl_get_tracked_texture_bound_to_binding_target_of_active_texture_unit(
        texture_binding_target);
    if texture.value == 0 {
        log_error(
            "Cannot budget 2D texture definition: no texture is bound to target %",
            texture_binding_target);
        return false;
    }

    budgeted_data, owns_data := gl_budgeted_copy_or_borrow_data(
        pixels, pixel_byte_count, data_lifetime);
    operation := GL_Budgeted_Operation.{
        kind = .DEFINE_TEXTURE_2D,
        binding_target = image_target,
        captured_texture_unit = gl_state.active_texture_unit,
        mipmap_level = mipmap_level,
        internal_format = internal_format,
        width = width,
        height = height,
        border = border,
        pixel_format = pixel_format,
        pixel_data_type = pixel_data_type,
        data = budgeted_data,
        data_byte_count = pixel_byte_count,
        owns_data = owns_data,
        total_work = max(cast(s64) 1, pixel_byte_count),
    };
    gl_budgeted_capture_texture(*operation, texture);
    gl_budgeted_capture_unpack_state(*operation);
    gl_budgeted_append_operation(budgeter, operation);
    return true;
}

gl_define_2d_image_for_texture_bound_to_binding_target_of_active_texture_unit :: (
    budgeter: *GL_Budgeter,
    $texture_binding_target: GL_Texture_Binding_Target,
    image_target: GLenum,
    mipmap_level: GLint,
    internal_format: GL_Texture_Internal_Format,
    width: GLsizei,
    height: GLsizei,
    border: GLint,
    pixel_format: GL_Pixel_Format,
    pixel_data_type: GL_Pixel_Data_Type,
    pixels: *void,
    pixel_byte_count: s64 = 0,
    data_lifetime: GL_Budgeted_Data_Lifetime = .COPY,
) -> bool {
    if budgeter {
        return gl_budgeted_define_2d_image_for_texture_bound_to_binding_target_of_active_texture_unit(
            budgeter,
            texture_binding_target,
            image_target,
            mipmap_level,
            internal_format,
            width,
            height,
            border,
            pixel_format,
            pixel_data_type,
            pixels,
            pixel_byte_count,
            data_lifetime,
        );
    }

    gl_define_texture_2d_image_for_active_texture_unit(
        image_target,
        mipmap_level,
        internal_format,
        width,
        height,
        border,
        pixel_format,
        pixel_data_type,
        pixels,
    );
    return true;
}

gl_budgeted_define_3d_image_for_texture_bound_to_binding_target_of_active_texture_unit :: (
    budgeter: *GL_Budgeter,
    $binding_target: GLenum,
    mipmap_level: GLint,
    internal_format: GL_Texture_Internal_Format,
    width: GLsizei,
    height: GLsizei,
    depth: GLsizei,
    border: GLint,
    pixel_format: GL_Pixel_Format,
    pixel_data_type: GL_Pixel_Data_Type,
    pixels: *void,
    pixel_byte_count: s64 = 0,
    data_lifetime: GL_Budgeted_Data_Lifetime = .COPY,
) -> bool {
    binding := gl_budgeted_bound_texture_for_image(binding_target);
    if !binding {
        log_error("Cannot budget 3D texture definition: no texture is bound to target %", binding_target);
        return false;
    }

    budgeted_data, owns_data := gl_budgeted_copy_or_borrow_data(
        pixels, pixel_byte_count, data_lifetime);
    operation := GL_Budgeted_Operation.{
        kind = .DEFINE_TEXTURE_3D,
        binding_target = binding_target,
        captured_texture_unit = gl_state.active_texture_unit,
        mipmap_level = mipmap_level,
        internal_format = internal_format,
        width = width,
        height = height,
        depth = depth,
        border = border,
        pixel_format = pixel_format,
        pixel_data_type = pixel_data_type,
        data = budgeted_data,
        data_byte_count = pixel_byte_count,
        owns_data = owns_data,
        total_work = max(cast(s64) 1, pixel_byte_count),
    };
    gl_budgeted_capture_texture(*operation, binding.texture);
    gl_budgeted_capture_unpack_state(*operation);
    gl_budgeted_append_operation(budgeter, operation);
    return true;
}

gl_define_3d_image_for_texture_bound_to_binding_target_of_active_texture_unit :: (
    budgeter: *GL_Budgeter,
    $binding_target: GLenum,
    mipmap_level: GLint,
    internal_format: GL_Texture_Internal_Format,
    width: GLsizei,
    height: GLsizei,
    depth: GLsizei,
    border: GLint,
    pixel_format: GL_Pixel_Format,
    pixel_data_type: GL_Pixel_Data_Type,
    pixels: *void,
    pixel_byte_count: s64 = 0,
    data_lifetime: GL_Budgeted_Data_Lifetime = .COPY,
) -> bool {
    if budgeter {
        return gl_budgeted_define_3d_image_for_texture_bound_to_binding_target_of_active_texture_unit(
            budgeter,
            binding_target,
            mipmap_level,
            internal_format,
            width,
            height,
            depth,
            border,
            pixel_format,
            pixel_data_type,
            pixels,
            pixel_byte_count,
            data_lifetime,
        );
    }

    gl_define_3d_image_for_texture_bound_to_binding_target_of_active_texture_unit(
        binding_target,
        mipmap_level,
        internal_format,
        width,
        height,
        depth,
        border,
        pixel_format,
        pixel_data_type,
        pixels,
    );
    return true;
}

gl_budgeted_update_3d_subimage_of_texture_bound_to_binding_target_of_active_texture_unit :: (
    budgeter: *GL_Budgeter,
    $binding_target: GLenum,
    mipmap_level: GLint,
    x_offset: GLint,
    y_offset: GLint,
    z_offset: GLint,
    width: GLsizei,
    height: GLsizei,
    depth: GLsizei,
    pixel_format: GL_Pixel_Format,
    pixel_data_type: GL_Pixel_Data_Type,
    pixels: *void,
    pixel_byte_count: s64,
    bytes_per_row: s64 = 0,
    data_lifetime: GL_Budgeted_Data_Lifetime = .COPY,
) -> bool {
    if pixel_byte_count <= 0 || pixels == null return true;

    binding := gl_budgeted_bound_texture_for_image(binding_target);
    if !binding {
        log_error("Cannot budget 3D texture update: no texture is bound to target %", binding_target);
        return false;
    }

    budgeted_data, owns_data := gl_budgeted_copy_or_borrow_data(
        pixels, pixel_byte_count, data_lifetime);
    operation := GL_Budgeted_Operation.{
        kind = .UPDATE_TEXTURE_3D_SUBIMAGE,
        binding_target = binding_target,
        captured_texture_unit = gl_state.active_texture_unit,
        mipmap_level = mipmap_level,
        x_offset = x_offset,
        y_offset = y_offset,
        z_offset = z_offset,
        width = width,
        height = height,
        depth = depth,
        pixel_format = pixel_format,
        pixel_data_type = pixel_data_type,
        data = budgeted_data,
        data_byte_count = pixel_byte_count,
        owns_data = owns_data,
        bytes_per_row = bytes_per_row,
        total_work = pixel_byte_count,
    };
    gl_budgeted_capture_texture(*operation, binding.texture);
    gl_budgeted_capture_unpack_state(*operation);
    gl_budgeted_append_operation(budgeter, operation);
    return true;
}

gl_update_3d_subimage_of_texture_bound_to_binding_target_of_active_texture_unit :: (
    budgeter: *GL_Budgeter,
    $binding_target: GLenum,
    mipmap_level: GLint,
    x_offset: GLint,
    y_offset: GLint,
    z_offset: GLint,
    width: GLsizei,
    height: GLsizei,
    depth: GLsizei,
    pixel_format: GL_Pixel_Format,
    pixel_data_type: GL_Pixel_Data_Type,
    pixels: *void,
    pixel_byte_count: s64,
    bytes_per_row: s64 = 0,
    data_lifetime: GL_Budgeted_Data_Lifetime = .COPY,
) -> bool {
    if budgeter {
        return gl_budgeted_update_3d_subimage_of_texture_bound_to_binding_target_of_active_texture_unit(
            budgeter,
            binding_target,
            mipmap_level,
            x_offset,
            y_offset,
            z_offset,
            width,
            height,
            depth,
            pixel_format,
            pixel_data_type,
            pixels,
            pixel_byte_count,
            bytes_per_row,
            data_lifetime,
        );
    }

    gl_update_3d_subimage_of_texture_bound_to_binding_target_of_active_texture_unit(
        binding_target,
        mipmap_level,
        x_offset,
        y_offset,
        z_offset,
        width,
        height,
        depth,
        pixel_format,
        pixel_data_type,
        pixels,
    );
    return true;
}

gl_update_compressed_3d_subimage_of_texture_bound_to_binding_target_of_active_texture_unit :: (
    budgeter: *GL_Budgeter,
    $binding_target: GLenum,
    mipmap_level: GLint,
    x_offset: GLint,
    y_offset: GLint,
    z_offset: GLint,
    width: GLsizei,
    height: GLsizei,
    depth: GLsizei,
    compression_format: GLenum,
    compressed_pixels: *void,
    compressed_byte_count: s64,
    block_width: GLsizei,
    block_height: GLsizei,
    bytes_per_block: s64,
    data_lifetime: GL_Budgeted_Data_Lifetime = .COPY,
) -> bool {
    if compressed_byte_count <= 0 || compressed_pixels == null return true;
    assert(block_width > 0 && block_height > 0 && bytes_per_block > 0);
    block_columns := (cast(s64) width + block_width - 1) / block_width;
    block_rows := (cast(s64) height + block_height - 1) / block_height;
    bytes_per_block_row := block_columns * bytes_per_block;
    assert(compressed_byte_count == bytes_per_block_row * block_rows * depth);
    if !budgeter {
        gl_update_compressed_3d_subimage_of_texture_bound_to_binding_target_of_active_texture_unit(
            binding_target, mipmap_level, x_offset, y_offset, z_offset,
            width, height, depth, compression_format, cast(GLsizei) compressed_byte_count, compressed_pixels);
        return true;
    }
    binding := gl_budgeted_bound_texture_for_image(binding_target);
    if !binding {
        log_error("Cannot budget compressed 3D texture update: no texture is bound to target %", binding_target);
        return false;
    }
    data, owns_data := gl_budgeted_copy_or_borrow_data(compressed_pixels, compressed_byte_count, data_lifetime);
    operation := GL_Budgeted_Operation.{
        kind = .UPDATE_COMPRESSED_TEXTURE_3D_SUBIMAGE,
        binding_target = binding_target,
        captured_texture_unit = gl_state.active_texture_unit,
        mipmap_level = mipmap_level,
        x_offset = x_offset, y_offset = y_offset, z_offset = z_offset,
        width = width, height = height, depth = depth,
        compression_format = compression_format,
        data = data, data_byte_count = compressed_byte_count, owns_data = owns_data,
        bytes_per_row = bytes_per_block_row,
        compressed_block_height = block_height,
        total_work = compressed_byte_count,
    };
    gl_budgeted_capture_texture(*operation, binding.texture);
    gl_budgeted_capture_unpack_state(*operation);
    gl_budgeted_append_operation(budgeter, operation);
    return true;
}

gl_budgeted_release_operation_data :: (operation: *GL_Budgeted_Operation) {
    if operation.owns_data && operation.data != null free(operation.data);
    operation.data = null;
    operation.owns_data = false;
}

gl_budgeted_with_captured_buffer_bound :: (
    operation: *GL_Budgeted_Operation,
    byte_offset: GLintptr,
    byte_count: GLsizeiptr,
    data: *void,
) {
    changes:=gl_start_state_recording();
    defer gl_restore_state_changes(changes);
    if operation.binding_target==GL_ELEMENT_ARRAY_BUFFER gl_bind_vertex_array(operation.captured_vertex_array);
    gl_bind_buffer_to_binding_target(operation.binding_target, operation.captured_buffer);
    gl_update_subdata_in_buffer_bound_to_binding_target(
        operation.binding_target, byte_offset, byte_count, data);

}

gl_budgeted_capture_texture :: (operation: *GL_Budgeted_Operation, texture: GL_Texture_Handle($Kind)) {
    operation.captured_texture_binding_target = Kind;
    operation.captured_texture_generation = gl_texture_object_generation(texture);
    #if Kind == .TEXTURE_1D { operation.captured_texture.texture_1d = texture; }
    else #if Kind == .TEXTURE_2D { operation.captured_texture.texture_2d = texture; }
    else #if Kind == .TEXTURE_3D { operation.captured_texture.texture_3d = texture; }
    else #if Kind == .TEXTURE_1D_ARRAY { operation.captured_texture.texture_1d_array = texture; }
    else #if Kind == .TEXTURE_2D_ARRAY { operation.captured_texture.texture_2d_array = texture; }
    else #if Kind == .TEXTURE_RECTANGLE { operation.captured_texture.texture_rectangle = texture; }
    else #if Kind == .TEXTURE_CUBE_MAP { operation.captured_texture.texture_cube_map = texture; }
    else #if Kind == .TEXTURE_BUFFER { operation.captured_texture.texture_buffer = texture; }
    else #if Kind == .TEXTURE_2D_MULTISAMPLE { operation.captured_texture.texture_2d_multisample = texture; }
    else #if Kind == .TEXTURE_2D_MULTISAMPLE_ARRAY { operation.captured_texture.texture_2d_multisample_array = texture; }
    else #if Kind == .TEXTURE_CUBE_MAP_ARRAY { operation.captured_texture.texture_cube_map_array = texture; }
    else { #assert false; }
}

gl_budgeted_captured_texture :: (operation: *GL_Budgeted_Operation, $Kind: GL_Texture_Binding_Target) -> GL_Texture_Handle(Kind) {
    assert(operation.captured_texture_binding_target == Kind);
    #if Kind == .TEXTURE_1D { return operation.captured_texture.texture_1d; }
    else #if Kind == .TEXTURE_2D { return operation.captured_texture.texture_2d; }
    else #if Kind == .TEXTURE_3D { return operation.captured_texture.texture_3d; }
    else #if Kind == .TEXTURE_1D_ARRAY { return operation.captured_texture.texture_1d_array; }
    else #if Kind == .TEXTURE_2D_ARRAY { return operation.captured_texture.texture_2d_array; }
    else #if Kind == .TEXTURE_RECTANGLE { return operation.captured_texture.texture_rectangle; }
    else #if Kind == .TEXTURE_CUBE_MAP { return operation.captured_texture.texture_cube_map; }
    else #if Kind == .TEXTURE_BUFFER { return operation.captured_texture.texture_buffer; }
    else #if Kind == .TEXTURE_2D_MULTISAMPLE { return operation.captured_texture.texture_2d_multisample; }
    else #if Kind == .TEXTURE_2D_MULTISAMPLE_ARRAY { return operation.captured_texture.texture_2d_multisample_array; }
    else #if Kind == .TEXTURE_CUBE_MAP_ARRAY { return operation.captured_texture.texture_cube_map_array; }
    else { #assert false; }
}

gl_budgeted_set_unpack_state :: (alignment:GLint,row_length:GLint,skip_pixels:GLint,skip_rows:GLint) {
    gl_set_integer_pixel_storage_parameter(GL_UNPACK_ALIGNMENT, alignment);
    gl_set_integer_pixel_storage_parameter(GL_UNPACK_ROW_LENGTH, row_length);
    gl_set_integer_pixel_storage_parameter(GL_UNPACK_SKIP_PIXELS, skip_pixels);
    gl_set_integer_pixel_storage_parameter(GL_UNPACK_SKIP_ROWS, skip_rows);
}

gl_budgeted_set_captured_unpack_state :: (operation:*GL_Budgeted_Operation) {
    gl_budgeted_set_unpack_state(operation.unpack_alignment,operation.unpack_row_length,operation.unpack_skip_pixels,operation.unpack_skip_rows);
}

gl_budgeted_finish_operation :: (
    budgeter: *GL_Budgeter,
    operation: *GL_Budgeted_Operation,
) {
    remaining_work := max(cast(s64) 0, operation.total_work - operation.completed_work);
    operation.completed_work += remaining_work;
    budgeter.completed_work += remaining_work;
    gl_budgeted_release_operation_data(operation);
    budgeter.next_operation_index += 1;
}

gl_process_one_budgeted_operation :: (budgeter: *GL_Budgeter) {
    operation := *budgeter.operations[budgeter.next_operation_index];

    if operation.kind == .UPDATE_BUFFER_SUBDATA {
        remaining := operation.data_byte_count - operation.completed_byte_count;
        chunk_size := min(remaining, max(cast(s64) 1, budgeter.maximum_buffer_chunk_bytes));
        gl_budgeted_with_captured_buffer_bound(
            operation,
            operation.byte_offset + operation.completed_byte_count,
            cast(GLsizeiptr) chunk_size,
            operation.data + operation.completed_byte_count,
        );
        operation.completed_byte_count += chunk_size;
        operation.completed_work += chunk_size;
        budgeter.completed_work += chunk_size;
        if operation.completed_byte_count >= operation.data_byte_count {
            gl_budgeted_finish_operation(budgeter, operation);
        }
        return;
    }

    if operation.kind == .ALLOCATE_BUFFER_STORAGE {
        changes:=gl_start_state_recording();
        defer gl_restore_state_changes(changes);
        if operation.binding_target==GL_ELEMENT_ARRAY_BUFFER gl_bind_vertex_array(operation.captured_vertex_array);
        gl_bind_buffer_to_binding_target(operation.binding_target,operation.captured_buffer);

        if !operation.allocation_complete {
            gl_allocate_storage_for_buffer_bound_to_binding_target(
                operation.binding_target,
                operation.storage_byte_count,
                null,
                operation.usage,
            );
            operation.allocation_complete = true;
            allocation_work := cast(s64) operation.storage_byte_count;
            operation.completed_work += allocation_work;
            budgeter.completed_work += allocation_work;
        } else if operation.data_byte_count > 0 {
            remaining := operation.data_byte_count - operation.completed_byte_count;
            chunk_size := min(remaining, max(cast(s64) 1, budgeter.maximum_buffer_chunk_bytes));
            gl_update_subdata_in_buffer_bound_to_binding_target(
                operation.binding_target,
                operation.completed_byte_count,
                cast(GLsizeiptr) chunk_size,
                operation.data + operation.completed_byte_count,
            );
            operation.completed_byte_count += chunk_size;
            operation.completed_work += chunk_size;
            budgeter.completed_work += chunk_size;
        }

        if operation.allocation_complete &&
           operation.completed_byte_count >= operation.data_byte_count {
            gl_budgeted_finish_operation(budgeter, operation);
        }
        return;
    }

    if operation.kind == .COPY_TEXTURE_ARRAY_PAGE {
        destination := gl_budgeted_captured_texture(operation, .TEXTURE_2D_ARRAY);
        if operation.source_texture_generation == 0 || operation.captured_texture_generation == 0 ||
           gl_texture_object_generation(operation.source_texture) != operation.source_texture_generation ||
           gl_texture_object_generation(destination) != operation.captured_texture_generation {
            gl_budgeted_discard_stale_texture_operation(budgeter, operation);
            return;
        }
        gl.glCopyImageSubData(cast(GLuint) operation.source_texture.value, GL_TEXTURE_2D_ARRAY,
            operation.mipmap_level, 0, 0, operation.z_offset,
            cast(GLuint) destination.value, GL_TEXTURE_2D_ARRAY,
            operation.mipmap_level, 0, 0, operation.z_offset,
            operation.width, operation.height, 1);
        gl_budgeted_finish_operation(budgeter, operation);
        return;
    }

    if #complete operation.captured_texture_binding_target == {
        case .TEXTURE_1D; gl_process_budgeted_texture_operation(budgeter, operation, .TEXTURE_1D);
        case .TEXTURE_2D; gl_process_budgeted_texture_operation(budgeter, operation, .TEXTURE_2D);
        case .TEXTURE_3D; gl_process_budgeted_texture_operation(budgeter, operation, .TEXTURE_3D);
        case .TEXTURE_1D_ARRAY; gl_process_budgeted_texture_operation(budgeter, operation, .TEXTURE_1D_ARRAY);
        case .TEXTURE_2D_ARRAY; gl_process_budgeted_texture_operation(budgeter, operation, .TEXTURE_2D_ARRAY);
        case .TEXTURE_RECTANGLE; gl_process_budgeted_texture_operation(budgeter, operation, .TEXTURE_RECTANGLE);
        case .TEXTURE_CUBE_MAP; gl_process_budgeted_texture_operation(budgeter, operation, .TEXTURE_CUBE_MAP);
        case .TEXTURE_BUFFER; gl_process_budgeted_texture_operation(budgeter, operation, .TEXTURE_BUFFER);
        case .TEXTURE_2D_MULTISAMPLE; gl_process_budgeted_texture_operation(budgeter, operation, .TEXTURE_2D_MULTISAMPLE);
        case .TEXTURE_2D_MULTISAMPLE_ARRAY; gl_process_budgeted_texture_operation(budgeter, operation, .TEXTURE_2D_MULTISAMPLE_ARRAY);
        case .TEXTURE_CUBE_MAP_ARRAY; gl_process_budgeted_texture_operation(budgeter, operation, .TEXTURE_CUBE_MAP_ARRAY);
    }
}

gl_budgeted_discard_stale_texture_operation :: (budgeter: *GL_Budgeter, operation: *GL_Budgeted_Operation) {
    log_error("Discarding queued texture work whose object was deleted or replaced");
    gl_budgeted_finish_operation(budgeter, operation);
}

gl_process_budgeted_texture_operation :: (budgeter: *GL_Budgeter, operation: *GL_Budgeted_Operation, $Kind: GL_Texture_Binding_Target) {
    texture := gl_budgeted_captured_texture(operation, Kind);
    if operation.captured_texture_generation == 0 || gl_texture_object_generation(texture) != operation.captured_texture_generation {
        gl_budgeted_discard_stale_texture_operation(budgeter, operation);
        return;
    }
    previous_binding := gl_get_tracked_texture_bound_to_binding_target_of_texture_unit(Kind, operation.captured_texture_unit);
    if !gl_texture_binding_can_be_restored(Kind, previous_binding, operation.captured_texture_unit) {
        log_error("Skipping queued texture work because the existing binding cannot be restored");
        gl_budgeted_finish_operation(budgeter, operation);
        return;
    }
    changes:=gl_start_state_recording();
    defer gl_restore_state_changes(changes);
    gl_set_active_texture_unit(operation.captured_texture_unit);
    gl_bind_texture_to_binding_target_of_active_texture_unit(Kind,texture);
    // Queued data is owned/borrowed CPU memory, never a pixel-buffer offset.
    // The surrounding recording restores the execution caller's unpack state.
    gl_bind_buffer_to_binding_target(GL_PIXEL_UNPACK_BUFFER, 0);
    gl_set_integer_pixel_storage_parameter(GL_UNPACK_SWAP_BYTES, operation.unpack_swap_bytes);

    if operation.kind == .DEFINE_TEXTURE_1D {
        gl_budgeted_set_captured_unpack_state(operation);
        gl_define_1d_image_for_texture_bound_to_binding_target_of_active_texture_unit(
            operation.binding_target,
            operation.mipmap_level,
            operation.internal_format,
            operation.width,
            operation.border,
            operation.pixel_format,
            operation.pixel_data_type,
            operation.data,
        );

        gl_budgeted_finish_operation(budgeter, operation);
        return;
    }

    if operation.kind == .DEFINE_TEXTURE_2D {
        gl_budgeted_set_captured_unpack_state(operation);
        gl_define_texture_2d_image_for_active_texture_unit(
            operation.binding_target,
            operation.mipmap_level,
            operation.internal_format,
            operation.width,
            operation.height,
            operation.border,
            operation.pixel_format,
            operation.pixel_data_type,
            operation.data,
        );

        gl_budgeted_finish_operation(budgeter, operation);
        return;
    }

    if operation.kind == .DEFINE_TEXTURE_3D {
        gl_budgeted_set_captured_unpack_state(operation);
        gl_define_3d_image_for_texture_bound_to_binding_target_of_active_texture_unit(
            operation.binding_target,
            operation.mipmap_level,
            operation.internal_format,
            operation.width,
            operation.height,
            operation.depth,
            operation.border,
            operation.pixel_format,
            operation.pixel_data_type,
            operation.data,
        );

        gl_budgeted_finish_operation(budgeter, operation);
        return;
    }

    if operation.kind == .UPDATE_COMPRESSED_TEXTURE_3D_SUBIMAGE {
        // compressed chunks must contain complete block rows and stay inside one page.
        block_height := cast(s64) operation.compressed_block_height;
        block_rows_per_page := (cast(s64) operation.height + block_height - 1) / block_height;
        block_rows_per_chunk := max(cast(s64) 1, budgeter.maximum_texture_chunk_bytes / operation.bytes_per_row);
        page := operation.completed_rows / block_rows_per_page;
        row_in_page := operation.completed_rows % block_rows_per_page;
        row_count := min(block_rows_per_chunk, block_rows_per_page - row_in_page);
        chunk_byte_count := row_count * operation.bytes_per_row;
        chunk_height := min(row_count * block_height, cast(s64) operation.height - row_in_page * block_height);
        gl_update_compressed_3d_subimage_of_texture_bound_to_binding_target_of_active_texture_unit(
            operation.binding_target, operation.mipmap_level,
            operation.x_offset, operation.y_offset + cast(GLint) (row_in_page * block_height),
            operation.z_offset + cast(GLint) page,
            operation.width, cast(GLsizei) chunk_height, 1,
            operation.compression_format, cast(GLsizei) chunk_byte_count,
            operation.data + operation.completed_byte_count);
        operation.completed_rows += row_count;
        operation.completed_byte_count += chunk_byte_count;
        operation.completed_work += chunk_byte_count;
        budgeter.completed_work += chunk_byte_count;

        if operation.completed_rows >= block_rows_per_page * operation.depth {
            gl_budgeted_finish_operation(budgeter, operation);
        }
        return;
    }

    // Supplying bytes_per_row opts into row chunking and also states that the
    // source is tightly packed. Otherwise preserve the exact API operation as
    // one driver call.
    if operation.bytes_per_row > 0 && operation.height > 0 && operation.depth > 0 {
        rows_per_chunk := max(
            cast(s64) 1,
            budgeter.maximum_texture_chunk_bytes / operation.bytes_per_row,
        );
        total_rows := cast(s64) operation.height * cast(s64) operation.depth;
        layer := operation.completed_rows / cast(s64) operation.height;
        row_in_layer := operation.completed_rows % cast(s64) operation.height;
        rows_left_in_layer := cast(s64) operation.height - row_in_layer;
        row_count := min(rows_per_chunk, rows_left_in_layer, total_rows - operation.completed_rows);

        gl_set_integer_pixel_storage_parameter(GL_UNPACK_ALIGNMENT, 1);
        gl_set_integer_pixel_storage_parameter(GL_UNPACK_ROW_LENGTH, 0);
        gl_set_integer_pixel_storage_parameter(GL_UNPACK_SKIP_PIXELS, 0);
        gl_set_integer_pixel_storage_parameter(GL_UNPACK_SKIP_ROWS, 0);
        gl_update_3d_subimage_of_texture_bound_to_binding_target_of_active_texture_unit(
            operation.binding_target,
            operation.mipmap_level,
            operation.x_offset,
            operation.y_offset + cast(GLint) row_in_layer,
            operation.z_offset + cast(GLint) layer,
            operation.width,
            cast(GLsizei) row_count,
            1,
            operation.pixel_format,
            operation.pixel_data_type,
            operation.data + operation.completed_rows * operation.bytes_per_row,
        );

        completed_bytes := min(
            operation.data_byte_count - operation.completed_byte_count,
            row_count * operation.bytes_per_row,
        );
        operation.completed_rows += row_count;
        operation.completed_byte_count += completed_bytes;
        operation.completed_work += completed_bytes;
        budgeter.completed_work += completed_bytes;


        if operation.completed_rows >= total_rows {
            gl_budgeted_finish_operation(budgeter, operation);
        }
        return;
    }

    gl_budgeted_set_captured_unpack_state(operation);
    gl_update_3d_subimage_of_texture_bound_to_binding_target_of_active_texture_unit(
        operation.binding_target,
        operation.mipmap_level,
        operation.x_offset,
        operation.y_offset,
        operation.z_offset,
        operation.width,
        operation.height,
        operation.depth,
        operation.pixel_format,
        operation.pixel_data_type,
        operation.data,
    );

    gl_budgeted_finish_operation(budgeter, operation);
}

gl_process_budgeted_operations :: (
    budgeter: *GL_Budgeter,
    time_budget_seconds: float64 = 0.003,
) {
    #if OPENGL_ENABLE_BUDGETER_PROFILING {
        budgeter.last_process_seconds = 0;
    }
    if budgeter.next_operation_index >= budgeter.operations.count return;

    start_time := current_time_monotonic();
    did_work := false;
    while budgeter.next_operation_index < budgeter.operations.count {
        #if OPENGL_ENABLE_BUDGETER_PROFILING {
            operation_index := budgeter.next_operation_index;
            operation := *budgeter.operations[operation_index];
            completed_bytes_before := operation.completed_byte_count;
            operation_start_time := current_time_monotonic();
        }
        gl_process_one_budgeted_operation(budgeter);
        did_work = true;

        #if OPENGL_ENABLE_BUDGETER_PROFILING {
            operation_seconds := to_float64_seconds(
                current_time_monotonic() - operation_start_time);
            if operation_seconds > budgeter.maximum_single_operation_seconds {
                budgeter.maximum_single_operation_seconds = operation_seconds;
                budgeter.maximum_single_operation_kind = operation.kind;
                budgeter.maximum_single_operation_index = operation_index;
                budgeter.maximum_single_operation_mipmap_level = operation.mipmap_level;
                budgeter.maximum_single_operation_width = operation.width;
                budgeter.maximum_single_operation_height = operation.height;
                budgeter.maximum_single_operation_depth = operation.depth;
                budgeter.maximum_single_operation_bytes_processed = max(
                    cast(s64) 0,
                    operation.completed_byte_count - completed_bytes_before);
            }
        }

        // always make forward progress even if the first indivisible call is
        // slower than the requested budget.
        if did_work && time_budget_seconds > 0.0 &&
           to_float64_seconds(current_time_monotonic() - start_time) >= time_budget_seconds {
            break;
        }
    }

    #if OPENGL_ENABLE_BUDGETER_PROFILING {
        budgeter.last_process_seconds = to_float64_seconds(
            current_time_monotonic() - start_time);
        budgeter.maximum_process_seconds = max(
            budgeter.maximum_process_seconds,
            budgeter.last_process_seconds);
    }
}

gl_budgeted_operations_complete :: (budgeter: *GL_Budgeter) -> bool {
    return budgeter.next_operation_index >= budgeter.operations.count;
}

gl_budgeted_operations_progress :: (budgeter: *GL_Budgeter) -> float32 {
    if budgeter.total_work <= 0 return ifx gl_budgeted_operations_complete(budgeter) then 1.0 else 0.0;
    return clamp(
        cast(float32) budgeter.completed_work / cast(float32) budgeter.total_work,
        0.0,
        1.0,
    );
}

deinit :: (budgeter: *GL_Budgeter) {
    for *operation: budgeter.operations {
        gl_budgeted_release_operation_data(operation);
    }
    array_free(budgeter.operations);
    budgeter.* = .{};
}
