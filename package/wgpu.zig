const std = @import("std");

pub const Instance = *opaque {};
pub const Surface = *opaque {};
pub const Adapter = *opaque {};
pub const Device = *opaque {};
pub const Queue = *opaque {};
pub const Texture = *opaque {};
pub const TextureView = *opaque {};
pub const Sampler = *opaque {};
pub const ShaderModule = *opaque {};
pub const BindGroupLayout = *opaque {};
pub const PipelineLayout = *opaque {};
pub const BindGroup = *opaque {};
pub const RenderPipeline = *opaque {};
pub const Buffer = *opaque {};
pub const CommandEncoder = *opaque {};
pub const RenderPassEncoder = *opaque {};
pub const CommandBuffer = *opaque {};

pub const Bool = u32;
pub const Flags = u64;
pub const SType = u32;

pub const STYPE_SHADER_SOURCE_WGSL: SType = 0x00000002;
pub const STYPE_SURFACE_SOURCE_METAL_LAYER: SType = 0x00000004;
pub const STYPE_SURFACE_SOURCE_WINDOWS_HWND: SType = 0x00000005;
pub const STYPE_SURFACE_SOURCE_XLIB_WINDOW: SType = 0x00000006;
pub const STYPE_SURFACE_SOURCE_WAYLAND_SURFACE: SType = 0x00000007;

pub const FEATURE_LEVEL_CORE: u32 = 0x00000002;
pub const CALLBACK_MODE_ALLOW_SPONTANEOUS: u32 = 0x00000003;

pub const TEXTURE_FORMAT_R8_UNORM: u32 = 0x00000001;
pub const TEXTURE_FORMAT_RGBA8_UNORM: u32 = 0x00000016;
pub const TEXTURE_FORMAT_BGRA8_UNORM: u32 = 0x0000001B;
pub const TEXTURE_FORMAT_DEPTH24_PLUS: u32 = 0x0000002E;

pub const TEXTURE_USAGE_COPY_DST: Flags = 0x0000000000000002;
pub const TEXTURE_USAGE_TEXTURE_BINDING: Flags = 0x0000000000000004;
pub const TEXTURE_USAGE_RENDER_ATTACHMENT: Flags = 0x0000000000000010;

pub const TEXTURE_DIMENSION_2D: u32 = 0x00000002;
pub const TEXTURE_VIEW_DIMENSION_2D: u32 = 0x00000002;
pub const TEXTURE_VIEW_DIMENSION_2D_ARRAY: u32 = 0x00000003;
pub const TEXTURE_ASPECT_ALL: u32 = 0x00000001;
pub const TEXTURE_SAMPLE_TYPE_FLOAT: u32 = 0x00000002;

pub const BUFFER_USAGE_COPY_DST: Flags = 0x0000000000000008;
pub const BUFFER_USAGE_INDEX: Flags = 0x0000000000000010;
pub const BUFFER_USAGE_VERTEX: Flags = 0x0000000000000020;
pub const BUFFER_USAGE_UNIFORM: Flags = 0x0000000000000040;
pub const BUFFER_USAGE_STORAGE: Flags = 0x0000000000000080;

pub const BUFFER_BINDING_TYPE_UNIFORM: u32 = 0x00000002;
pub const BUFFER_BINDING_TYPE_READ_ONLY_STORAGE: u32 = 0x00000004;
pub const SAMPLER_BINDING_TYPE_FILTERING: u32 = 0x00000002;

pub const FILTER_MODE_NEAREST: u32 = 0x00000001;
pub const FILTER_MODE_LINEAR: u32 = 0x00000002;
pub const MIPMAP_FILTER_MODE_NEAREST: u32 = 0x00000001;
pub const MIPMAP_FILTER_MODE_LINEAR: u32 = 0x00000002;
pub const ADDRESS_MODE_CLAMP_TO_EDGE: u32 = 0x00000001;
pub const ADDRESS_MODE_REPEAT: u32 = 0x00000002;
pub const ADDRESS_MODE_MIRROR_REPEAT: u32 = 0x00000003;

pub const SHADER_STAGE_VERTEX: Flags = 0x0000000000000001;
pub const SHADER_STAGE_FRAGMENT: Flags = 0x0000000000000002;

pub const COMPOSITE_ALPHA_MODE_AUTO: u32 = 0x00000000;
pub const COMPOSITE_ALPHA_MODE_OPAQUE: u32 = 0x00000001;
pub const PRESENT_MODE_FIFO: u32 = 0x00000001;
pub const LOAD_OP_CLEAR: u32 = 0x00000002;
pub const STORE_OP_STORE: u32 = 0x00000001;
pub const STORE_OP_DISCARD: u32 = 0x00000002;

pub const COMPARE_FUNCTION_LESS: u32 = 0x00000002;
pub const COMPARE_FUNCTION_LESS_EQUAL: u32 = 0x00000004;
pub const COMPARE_FUNCTION_ALWAYS: u32 = 0x00000008;
pub const STENCIL_OPERATION_KEEP: u32 = 0x00000001;
pub const OPTIONAL_BOOL_FALSE: u32 = 0x00000000;
pub const OPTIONAL_BOOL_TRUE: u32 = 0x00000001;

pub const VERTEX_STEP_MODE_VERTEX: u32 = 0x00000001;
pub const VERTEX_STEP_MODE_INSTANCE: u32 = 0x00000002;
pub const VERTEX_FORMAT_FLOAT32: u32 = 0x0000001C;
pub const VERTEX_FORMAT_FLOAT32X2: u32 = 0x0000001D;
pub const VERTEX_FORMAT_FLOAT32X3: u32 = 0x0000001E;
pub const VERTEX_FORMAT_FLOAT32X4: u32 = 0x0000001F;
pub const VERTEX_FORMAT_UINT32: u32 = 0x00000020;
pub const INDEX_FORMAT_UINT32: u32 = 0x00000002;

pub const PRIMITIVE_TOPOLOGY_LINE_LIST: u32 = 0x00000002;
pub const PRIMITIVE_TOPOLOGY_TRIANGLE_LIST: u32 = 0x00000004;
pub const FRONT_FACE_CCW: u32 = 0x00000001;
pub const CULL_MODE_NONE: u32 = 0x00000001;
pub const CULL_MODE_FRONT: u32 = 0x00000002;
pub const CULL_MODE_BACK: u32 = 0x00000003;

pub const BLEND_FACTOR_ZERO: u32 = 0x00000001;
pub const BLEND_FACTOR_ONE: u32 = 0x00000002;
pub const BLEND_FACTOR_SRC_ALPHA: u32 = 0x00000005;
pub const BLEND_FACTOR_ONE_MINUS_SRC_ALPHA: u32 = 0x00000006;
pub const BLEND_OPERATION_ADD: u32 = 0x00000001;
pub const COLOR_WRITE_MASK_ALL: Flags = 0x000000000000000F;

pub const WHOLE_SIZE: u64 = std.math.maxInt(u64);
pub const STRLEN: usize = std.math.maxInt(usize);
pub const DEPTH_SLICE_UNDEFINED: u32 = std.math.maxInt(u32);
pub const ARRAY_LAYER_COUNT_UNDEFINED: u32 = std.math.maxInt(u32);
pub const MIP_LEVEL_COUNT_UNDEFINED: u32 = std.math.maxInt(u32);

pub const ChainedStruct = extern struct {
    next: ?*const ChainedStruct = null,
    s_type: SType,
};

pub const StringView = extern struct {
    data: ?[*]const u8 = null,
    length: usize = STRLEN,

    pub fn empty() StringView {
        return .{ .data = null, .length = 0 };
    }

    pub fn fromSlice(slice: []const u8) StringView {
        return .{ .data = slice.ptr, .length = slice.len };
    }
};

pub const InstanceLimits = extern struct {
    next_in_chain: ?*const ChainedStruct = null,
    timed_wait_any_max_count: usize = 0,
};

pub const InstanceDescriptor = extern struct {
    next_in_chain: ?*const ChainedStruct = null,
    required_feature_count: usize = 0,
    required_features: ?[*]const u32 = null,
    required_limits: ?*const InstanceLimits = null,
};

pub const SurfaceSourceWindowsHWND = extern struct {
    chain: ChainedStruct = .{ .s_type = STYPE_SURFACE_SOURCE_WINDOWS_HWND },
    hinstance: ?*anyopaque,
    hwnd: ?*anyopaque,
};

pub const SurfaceSourceWaylandSurface = extern struct {
    chain: ChainedStruct = .{ .s_type = STYPE_SURFACE_SOURCE_WAYLAND_SURFACE },
    display: ?*anyopaque,
    surface: ?*anyopaque,
};

pub const SurfaceSourceXlibWindow = extern struct {
    chain: ChainedStruct = .{ .s_type = STYPE_SURFACE_SOURCE_XLIB_WINDOW },
    display: ?*anyopaque,
    window: u64,
};

pub const SurfaceSourceMetalLayer = extern struct {
    chain: ChainedStruct = .{ .s_type = STYPE_SURFACE_SOURCE_METAL_LAYER },
    layer: ?*anyopaque,
};

pub const SurfaceDescriptor = extern struct {
    next_in_chain: ?*const ChainedStruct = null,
    label: StringView = StringView.empty(),
};

pub const RequestAdapterOptions = extern struct {
    next_in_chain: ?*const ChainedStruct = null,
    feature_level: u32 = FEATURE_LEVEL_CORE,
    power_preference: u32 = 0,
    force_fallback_adapter: Bool = 0,
    backend_type: u32 = 0,
    compatible_surface: ?Surface = null,
};

pub const RequestAdapterCallback = *const fn (
    status: u32,
    adapter: ?Adapter,
    message: StringView,
    userdata1: ?*anyopaque,
    userdata2: ?*anyopaque,
) callconv(.c) void;

pub const RequestAdapterCallbackInfo = extern struct {
    next_in_chain: ?*const ChainedStruct = null,
    mode: u32 = CALLBACK_MODE_ALLOW_SPONTANEOUS,
    callback: RequestAdapterCallback,
    userdata1: ?*anyopaque = null,
    userdata2: ?*anyopaque = null,
};

pub const DeviceDescriptor = extern struct {
    next_in_chain: ?*const ChainedStruct = null,
    label: StringView = StringView.empty(),
    required_feature_count: usize = 0,
    required_features: ?[*]const u32 = null,
    required_limits: ?*const anyopaque = null,
    default_queue: extern struct {
        next_in_chain: ?*const ChainedStruct = null,
        label: StringView = StringView.empty(),
    } = .{},
    device_lost_callback_info: extern struct {
        next_in_chain: ?*const ChainedStruct = null,
        mode: u32 = CALLBACK_MODE_ALLOW_SPONTANEOUS,
        callback: ?*const anyopaque = null,
        userdata1: ?*anyopaque = null,
        userdata2: ?*anyopaque = null,
    } = .{},
    uncaptured_error_callback_info: extern struct {
        next_in_chain: ?*const ChainedStruct = null,
        callback: ?*const anyopaque = null,
        userdata1: ?*anyopaque = null,
        userdata2: ?*anyopaque = null,
    } = .{},
};

pub const RequestDeviceCallback = *const fn (
    status: u32,
    device: ?Device,
    message: StringView,
    userdata1: ?*anyopaque,
    userdata2: ?*anyopaque,
) callconv(.c) void;

pub const RequestDeviceCallbackInfo = extern struct {
    next_in_chain: ?*const ChainedStruct = null,
    mode: u32 = CALLBACK_MODE_ALLOW_SPONTANEOUS,
    callback: RequestDeviceCallback,
    userdata1: ?*anyopaque = null,
    userdata2: ?*anyopaque = null,
};

pub const Future = extern struct {
    id: u64,
};

pub const SurfaceConfiguration = extern struct {
    next_in_chain: ?*const ChainedStruct = null,
    device: Device,
    format: u32,
    usage: Flags,
    width: u32,
    height: u32,
    view_format_count: usize = 0,
    view_formats: ?[*]const u32 = null,
    alpha_mode: u32 = COMPOSITE_ALPHA_MODE_AUTO,
    present_mode: u32 = PRESENT_MODE_FIFO,
};

pub const SurfaceTexture = extern struct {
    next_in_chain: ?*const ChainedStruct = null,
    texture: ?Texture = null,
    status: u32 = 0,
};

pub const Extent3D = extern struct {
    width: u32,
    height: u32,
    depth_or_array_layers: u32 = 1,
};

pub const Origin3D = extern struct {
    x: u32 = 0,
    y: u32 = 0,
    z: u32 = 0,
};

pub const TextureDescriptor = extern struct {
    next_in_chain: ?*const ChainedStruct = null,
    label: StringView = StringView.empty(),
    usage: Flags,
    dimension: u32 = TEXTURE_DIMENSION_2D,
    size: Extent3D,
    format: u32,
    mip_level_count: u32 = 1,
    sample_count: u32 = 1,
    view_format_count: usize = 0,
    view_formats: ?[*]const u32 = null,
};

pub const TextureViewDescriptor = extern struct {
    next_in_chain: ?*const ChainedStruct = null,
    label: StringView = StringView.empty(),
    format: u32 = 0,
    dimension: u32 = 0,
    base_mip_level: u32 = 0,
    mip_level_count: u32 = MIP_LEVEL_COUNT_UNDEFINED,
    base_array_layer: u32 = 0,
    array_layer_count: u32 = ARRAY_LAYER_COUNT_UNDEFINED,
    aspect: u32 = TEXTURE_ASPECT_ALL,
    usage: Flags = 0,
};

pub const TexelCopyTextureInfo = extern struct {
    texture: Texture,
    mip_level: u32 = 0,
    origin: Origin3D = .{},
    aspect: u32 = TEXTURE_ASPECT_ALL,
};

pub const TexelCopyBufferLayout = extern struct {
    offset: u64 = 0,
    bytes_per_row: u32,
    rows_per_image: u32,
};

pub const SamplerDescriptor = extern struct {
    next_in_chain: ?*const ChainedStruct = null,
    label: StringView = StringView.empty(),
    address_mode_u: u32 = ADDRESS_MODE_CLAMP_TO_EDGE,
    address_mode_v: u32 = ADDRESS_MODE_CLAMP_TO_EDGE,
    address_mode_w: u32 = ADDRESS_MODE_CLAMP_TO_EDGE,
    mag_filter: u32 = FILTER_MODE_NEAREST,
    min_filter: u32 = FILTER_MODE_NEAREST,
    mipmap_filter: u32 = MIPMAP_FILTER_MODE_NEAREST,
    lod_min_clamp: f32 = 0.0,
    lod_max_clamp: f32 = 32.0,
    compare: u32 = 0,
    max_anisotropy: u16 = 1,
};

pub const Color = extern struct {
    r: f64,
    g: f64,
    b: f64,
    a: f64,
};

pub const RenderPassColorAttachment = extern struct {
    next_in_chain: ?*const ChainedStruct = null,
    view: ?TextureView,
    depth_slice: u32 = DEPTH_SLICE_UNDEFINED,
    resolve_target: ?TextureView = null,
    load_op: u32,
    store_op: u32,
    clear_value: Color,
};

pub const RenderPassDepthStencilAttachment = extern struct {
    next_in_chain: ?*const ChainedStruct = null,
    view: TextureView,
    depth_load_op: u32,
    depth_store_op: u32,
    depth_clear_value: f32,
    depth_read_only: Bool = 0,
    stencil_load_op: u32 = 0,
    stencil_store_op: u32 = 0,
    stencil_clear_value: u32 = 0,
    stencil_read_only: Bool = 1,
};

pub const RenderPassDescriptor = extern struct {
    next_in_chain: ?*const ChainedStruct = null,
    label: StringView = StringView.empty(),
    color_attachment_count: usize,
    color_attachments: [*]const RenderPassColorAttachment,
    depth_stencil_attachment: ?*const RenderPassDepthStencilAttachment = null,
    occlusion_query_set: ?*anyopaque = null,
    timestamp_writes: ?*const anyopaque = null,
};

pub const CommandEncoderDescriptor = extern struct {
    next_in_chain: ?*const ChainedStruct = null,
    label: StringView = StringView.empty(),
};

pub const CommandBufferDescriptor = extern struct {
    next_in_chain: ?*const ChainedStruct = null,
    label: StringView = StringView.empty(),
};

pub const ShaderSourceWGSL = extern struct {
    chain: ChainedStruct = .{ .s_type = STYPE_SHADER_SOURCE_WGSL },
    code: StringView,
};

pub const ShaderModuleDescriptor = extern struct {
    next_in_chain: ?*const ChainedStruct = null,
    label: StringView = StringView.empty(),
};

pub const BufferDescriptor = extern struct {
    next_in_chain: ?*const ChainedStruct = null,
    label: StringView = StringView.empty(),
    usage: Flags,
    size: u64,
    mapped_at_creation: Bool = 0,
};

pub const BufferBindingLayout = extern struct {
    next_in_chain: ?*const ChainedStruct = null,
    type: u32 = BUFFER_BINDING_TYPE_UNIFORM,
    has_dynamic_offset: Bool = 0,
    min_binding_size: u64 = 0,
};

pub const SamplerBindingLayout = extern struct {
    next_in_chain: ?*const ChainedStruct = null,
    type: u32 = 0,
};

pub const TextureBindingLayout = extern struct {
    next_in_chain: ?*const ChainedStruct = null,
    sample_type: u32 = 0,
    view_dimension: u32 = 0,
    multisampled: Bool = 0,
};

pub const StorageTextureBindingLayout = extern struct {
    next_in_chain: ?*const ChainedStruct = null,
    access: u32 = 0,
    format: u32 = 0,
    view_dimension: u32 = 0,
};

pub const BindGroupLayoutEntry = extern struct {
    next_in_chain: ?*const ChainedStruct = null,
    binding: u32,
    visibility: Flags,
    binding_array_size: u32 = 0,
    buffer: BufferBindingLayout = .{},
    sampler: SamplerBindingLayout = .{},
    texture: TextureBindingLayout = .{},
    storage_texture: StorageTextureBindingLayout = .{},
};

pub const BindGroupLayoutDescriptor = extern struct {
    next_in_chain: ?*const ChainedStruct = null,
    label: StringView = StringView.empty(),
    entry_count: usize,
    entries: [*]const BindGroupLayoutEntry,
};

pub const PipelineLayoutDescriptor = extern struct {
    next_in_chain: ?*const ChainedStruct = null,
    label: StringView = StringView.empty(),
    bind_group_layout_count: usize,
    bind_group_layouts: ?[*]const BindGroupLayout = null,
    immediate_size: u32 = 0,
};

pub const BindGroupEntry = extern struct {
    next_in_chain: ?*const ChainedStruct = null,
    binding: u32,
    buffer: ?Buffer = null,
    offset: u64 = 0,
    size: u64 = WHOLE_SIZE,
    sampler: ?Sampler = null,
    texture_view: ?TextureView = null,
};

pub const BindGroupDescriptor = extern struct {
    next_in_chain: ?*const ChainedStruct = null,
    label: StringView = StringView.empty(),
    layout: BindGroupLayout,
    entry_count: usize,
    entries: [*]const BindGroupEntry,
};

pub const VertexAttribute = extern struct {
    next_in_chain: ?*const ChainedStruct = null,
    format: u32,
    offset: u64,
    shader_location: u32,
};

pub const VertexBufferLayout = extern struct {
    next_in_chain: ?*const ChainedStruct = null,
    step_mode: u32 = VERTEX_STEP_MODE_VERTEX,
    array_stride: u64,
    attribute_count: usize,
    attributes: [*]const VertexAttribute,
};

pub const VertexState = extern struct {
    next_in_chain: ?*const ChainedStruct = null,
    module: ShaderModule,
    entry_point: StringView,
    constant_count: usize = 0,
    constants: ?*const anyopaque = null,
    buffer_count: usize = 0,
    buffers: ?[*]const VertexBufferLayout = null,
};

pub const PrimitiveState = extern struct {
    next_in_chain: ?*const ChainedStruct = null,
    topology: u32 = PRIMITIVE_TOPOLOGY_TRIANGLE_LIST,
    strip_index_format: u32 = 0,
    front_face: u32 = FRONT_FACE_CCW,
    cull_mode: u32 = CULL_MODE_NONE,
    unclipped_depth: Bool = 0,
};

pub const StencilFaceState = extern struct {
    compare: u32 = COMPARE_FUNCTION_ALWAYS,
    fail_op: u32 = STENCIL_OPERATION_KEEP,
    depth_fail_op: u32 = STENCIL_OPERATION_KEEP,
    pass_op: u32 = STENCIL_OPERATION_KEEP,
};

pub const DepthStencilState = extern struct {
    next_in_chain: ?*const ChainedStruct = null,
    format: u32,
    depth_write_enabled: u32,
    depth_compare: u32,
    stencil_front: StencilFaceState = .{},
    stencil_back: StencilFaceState = .{},
    stencil_read_mask: u32 = 0xFFFFFFFF,
    stencil_write_mask: u32 = 0xFFFFFFFF,
    depth_bias: i32 = 0,
    depth_bias_slope_scale: f32 = 0.0,
    depth_bias_clamp: f32 = 0.0,
};

pub const MultisampleState = extern struct {
    next_in_chain: ?*const ChainedStruct = null,
    count: u32 = 1,
    mask: u32 = 0xFFFFFFFF,
    alpha_to_coverage_enabled: Bool = 0,
};

pub const BlendComponent = extern struct {
    operation: u32 = BLEND_OPERATION_ADD,
    src_factor: u32 = BLEND_FACTOR_ONE,
    dst_factor: u32 = BLEND_FACTOR_ZERO,
};

pub const BlendState = extern struct {
    color: BlendComponent = .{},
    alpha: BlendComponent = .{},
};

pub const ColorTargetState = extern struct {
    next_in_chain: ?*const ChainedStruct = null,
    format: u32,
    blend: ?*const BlendState = null,
    write_mask: Flags = COLOR_WRITE_MASK_ALL,
};

pub const FragmentState = extern struct {
    next_in_chain: ?*const ChainedStruct = null,
    module: ShaderModule,
    entry_point: StringView,
    constant_count: usize = 0,
    constants: ?*const anyopaque = null,
    target_count: usize,
    targets: [*]const ColorTargetState,
};

pub const RenderPipelineDescriptor = extern struct {
    next_in_chain: ?*const ChainedStruct = null,
    label: StringView = StringView.empty(),
    layout: ?PipelineLayout = null,
    vertex: VertexState,
    primitive: PrimitiveState = .{},
    depth_stencil: ?*const DepthStencilState = null,
    multisample: MultisampleState = .{},
    fragment: ?*const FragmentState = null,
};

pub extern fn wgpuCreateInstance(descriptor: ?*const InstanceDescriptor) callconv(.c) ?Instance;
pub extern fn wgpuInstanceRelease(instance: Instance) callconv(.c) void;
pub extern fn wgpuInstanceProcessEvents(instance: Instance) callconv(.c) void;
pub extern fn wgpuInstanceCreateSurface(instance: Instance, descriptor: *const SurfaceDescriptor) callconv(.c) ?Surface;
pub extern fn wgpuInstanceRequestAdapter(instance: Instance, options: ?*const RequestAdapterOptions, callback_info: RequestAdapterCallbackInfo) callconv(.c) Future;
pub extern fn wgpuAdapterRequestDevice(adapter: Adapter, descriptor: ?*const DeviceDescriptor, callback_info: RequestDeviceCallbackInfo) callconv(.c) Future;
pub extern fn wgpuAdapterRelease(adapter: Adapter) callconv(.c) void;
pub extern fn wgpuDeviceGetQueue(device: Device) callconv(.c) ?Queue;
pub extern fn wgpuDeviceCreateBuffer(device: Device, descriptor: *const BufferDescriptor) callconv(.c) ?Buffer;
pub extern fn wgpuDeviceCreateTexture(device: Device, descriptor: *const TextureDescriptor) callconv(.c) ?Texture;
pub extern fn wgpuDeviceCreateSampler(device: Device, descriptor: ?*const SamplerDescriptor) callconv(.c) ?Sampler;
pub extern fn wgpuDeviceCreateShaderModule(device: Device, descriptor: *const ShaderModuleDescriptor) callconv(.c) ?ShaderModule;
pub extern fn wgpuDeviceCreateBindGroupLayout(device: Device, descriptor: *const BindGroupLayoutDescriptor) callconv(.c) ?BindGroupLayout;
pub extern fn wgpuDeviceCreatePipelineLayout(device: Device, descriptor: *const PipelineLayoutDescriptor) callconv(.c) ?PipelineLayout;
pub extern fn wgpuDeviceCreateBindGroup(device: Device, descriptor: *const BindGroupDescriptor) callconv(.c) ?BindGroup;
pub extern fn wgpuDeviceCreateRenderPipeline(device: Device, descriptor: *const RenderPipelineDescriptor) callconv(.c) ?RenderPipeline;
pub extern fn wgpuDeviceCreateCommandEncoder(device: Device, descriptor: ?*const CommandEncoderDescriptor) callconv(.c) ?CommandEncoder;
pub extern fn wgpuDeviceRelease(device: Device) callconv(.c) void;
pub extern fn wgpuQueueWriteBuffer(queue: Queue, buffer: Buffer, buffer_offset: u64, data: *const anyopaque, size: usize) callconv(.c) void;
pub extern fn wgpuQueueWriteTexture(queue: Queue, destination: *const TexelCopyTextureInfo, data: *const anyopaque, data_size: usize, data_layout: *const TexelCopyBufferLayout, write_size: *const Extent3D) callconv(.c) void;
pub extern fn wgpuQueueSubmit(queue: Queue, command_count: usize, commands: [*]const CommandBuffer) callconv(.c) void;
pub extern fn wgpuQueueRelease(queue: Queue) callconv(.c) void;
pub extern fn wgpuBufferRelease(buffer: Buffer) callconv(.c) void;
pub extern fn wgpuTextureCreateView(texture: Texture, descriptor: ?*const TextureViewDescriptor) callconv(.c) ?TextureView;
pub extern fn wgpuTextureRelease(texture: Texture) callconv(.c) void;
pub extern fn wgpuTextureViewRelease(texture_view: TextureView) callconv(.c) void;
pub extern fn wgpuSamplerRelease(sampler: Sampler) callconv(.c) void;
pub extern fn wgpuShaderModuleRelease(shader_module: ShaderModule) callconv(.c) void;
pub extern fn wgpuBindGroupLayoutRelease(bind_group_layout: BindGroupLayout) callconv(.c) void;
pub extern fn wgpuPipelineLayoutRelease(pipeline_layout: PipelineLayout) callconv(.c) void;
pub extern fn wgpuBindGroupRelease(bind_group: BindGroup) callconv(.c) void;
pub extern fn wgpuRenderPipelineRelease(render_pipeline: RenderPipeline) callconv(.c) void;
pub extern fn wgpuSurfaceConfigure(surface: Surface, config: *const SurfaceConfiguration) callconv(.c) void;
pub extern fn wgpuSurfaceUnconfigure(surface: Surface) callconv(.c) void;
pub extern fn wgpuSurfaceGetCurrentTexture(surface: Surface, surface_texture: *SurfaceTexture) callconv(.c) void;
pub extern fn wgpuSurfacePresent(surface: Surface) callconv(.c) u32;
pub extern fn wgpuSurfaceRelease(surface: Surface) callconv(.c) void;
pub extern fn wgpuCommandEncoderBeginRenderPass(encoder: CommandEncoder, descriptor: *const RenderPassDescriptor) callconv(.c) ?RenderPassEncoder;
pub extern fn wgpuCommandEncoderFinish(encoder: CommandEncoder, descriptor: ?*const CommandBufferDescriptor) callconv(.c) ?CommandBuffer;
pub extern fn wgpuCommandEncoderRelease(encoder: CommandEncoder) callconv(.c) void;
pub extern fn wgpuRenderPassEncoderSetPipeline(pass: RenderPassEncoder, pipeline: RenderPipeline) callconv(.c) void;
pub extern fn wgpuRenderPassEncoderSetBindGroup(pass: RenderPassEncoder, group_index: u32, group: ?BindGroup, dynamic_offset_count: usize, dynamic_offsets: ?[*]const u32) callconv(.c) void;
pub extern fn wgpuRenderPassEncoderSetVertexBuffer(pass: RenderPassEncoder, slot: u32, buffer: ?Buffer, offset: u64, size: u64) callconv(.c) void;
pub extern fn wgpuRenderPassEncoderSetIndexBuffer(pass: RenderPassEncoder, buffer: ?Buffer, format: u32, offset: u64, size: u64) callconv(.c) void;
pub extern fn wgpuRenderPassEncoderSetScissorRect(pass: RenderPassEncoder, x: u32, y: u32, width: u32, height: u32) callconv(.c) void;
pub extern fn wgpuRenderPassEncoderDraw(pass: RenderPassEncoder, vertex_count: u32, instance_count: u32, first_vertex: u32, first_instance: u32) callconv(.c) void;
pub extern fn wgpuRenderPassEncoderDrawIndexed(pass: RenderPassEncoder, index_count: u32, instance_count: u32, first_index: u32, base_vertex: i32, first_instance: u32) callconv(.c) void;
pub extern fn wgpuRenderPassEncoderEnd(pass: RenderPassEncoder) callconv(.c) void;
pub extern fn wgpuRenderPassEncoderRelease(pass: RenderPassEncoder) callconv(.c) void;
pub extern fn wgpuCommandBufferRelease(buffer: CommandBuffer) callconv(.c) void;
