const std = @import("std");
const sdk = @import("sdk");

const SliceViewConst = sdk.SliceViewConst;

/// Непрозрачный хэндл GPU-буфера (0 = невалидный).
pub const BufferId = u32;

/// Непрозрачный хэндл GPU-текстуры (0 = невалидный).
pub const TextureId = u32;

/// Непрозрачный хэндл сэмплера (0 = невалидный).
pub const SamplerId = u32;

/// Непрозрачный хэндл шейдерного модуля (0 = невалидный).
pub const ShaderId = u32;

/// Непрозрачный хэндл раскладки группы биндингов (0 = невалидный).
pub const BindGroupLayoutId = u32;

/// Непрозрачный хэндл группы биндингов (0 = невалидный).
pub const BindGroupId = u32;

/// Непрозрачный хэндл графического конвейера (0 = невалидный).
pub const PipelineId = u32;

/// Максимальное число одновременно привязанных вершинных буферов.
pub const MAX_BOUND_VBUFFERS: usize = 4;

/// Максимальное число групп биндингов (`@group(0..3)`).
pub const MAX_BOUND_GROUPS: usize = 4;

/// Тип нативной оконной подсистемы для создания поверхности рендера.
pub const SurfaceBackend = enum(u8) {
    none = 0,
    win32 = 1,
    wayland = 2,
    x11 = 3,
    cocoa = 4,
};

/// Независимое описание нативной поверхности вывода для `render.api`.
pub const RenderSurfaceDesc = extern struct {
    pub const Self = @This();

    backend: SurfaceBackend,
    display: ?*anyopaque,
    window: ?*anyopaque,
    width: u32,
    height: u32,
    dpi_scale: f32,

    /// Пустой дескриптор поверхности.
    pub const empty: Self = .{
        .backend = .none,
        .display = null,
        .window = null,
        .width = 0,
        .height = 0,
        .dpi_scale = 1.0,
    };
};

/// Текущий размер поверхности рендеринга в пикселях.
pub const ViewportSize = extern struct {
    width: u32,
    height: u32,
};

/// Цвет очистки экрана в линейном RGBA (`0.0 .. 1.0`).
pub const ClearColor = extern struct {
    r: f32,
    g: f32,
    b: f32,
    a: f32,

    pub const default_sky: ClearColor = .{
        .r = 0.08,
        .g = 0.11,
        .b = 0.16,
        .a = 1.0,
    };
};

/// Назначение GPU-буфера.
pub const BufferUsage = enum(u8) {
    vertex = 1,
    index = 2,
    uniform = 3,
    storage = 4,
};

/// Формат пикселей текстуры.
pub const TextureFormat = enum(u8) {
    rgba8_unorm = 1,
    bgra8_unorm = 2,
    r8_unorm = 3,
};

/// Описание создаваемой 2D-текстуры или массива слоёв (`texture_2d_array`).
pub const TextureDesc = extern struct {
    width: u32,
    height: u32,
    layers: u32,
    format: TextureFormat,
};

/// Режим фильтрации текстуры.
pub const FilterMode = enum(u8) {
    nearest = 1,
    linear = 2,
};

/// Режим повторения UV-координат.
pub const AddressMode = enum(u8) {
    clamp_to_edge = 1,
    repeat = 2,
    mirror_repeat = 3,
};

/// Описание сэмплера.
pub const SamplerDesc = extern struct {
    mag_filter: FilterMode,
    min_filter: FilterMode,
    address_u: AddressMode,
    address_v: AddressMode,

    pub const linear_repeat: SamplerDesc = .{
        .mag_filter = .linear,
        .min_filter = .linear,
        .address_u = .repeat,
        .address_v = .repeat,
    };

    pub const nearest_clamp: SamplerDesc = .{
        .mag_filter = .nearest,
        .min_filter = .nearest,
        .address_u = .clamp_to_edge,
        .address_v = .clamp_to_edge,
    };
};

/// Формат атрибута вершины.
pub const VertexFormat = enum(u8) {
    float32 = 1,
    float32x2 = 2,
    float32x3 = 3,
    float32x4 = 4,
    uint32 = 5,
};

/// Шаг чтения вершинного буфера.
pub const VertexStepMode = enum(u8) {
    vertex = 1,
    instance = 2,
};

/// Описание одного атрибута в вершинном буфере.
pub const VertexAttrDesc = extern struct {
    format: VertexFormat,
    offset: u64,
    location: u32,
};

/// Раскладка одного вершинного буфера.
pub const VertexBufferDesc = extern struct {
    stride: u64,
    step_mode: VertexStepMode,
    attrs: SliceViewConst(VertexAttrDesc),
};

/// Режим отсечения граней.
pub const CullMode = enum(u8) {
    none = 1,
    front = 2,
    back = 3,
};

/// Режим смешивания цветов.
pub const BlendMode = enum(u8) {
    solid = 1,
    alpha = 2,
    additive = 3,
};

/// Топология примитивов.
pub const PrimitiveTopology = enum(u8) {
    triangle_list = 1,
    line_list = 2,
};

/// Функция сравнения глубины.
pub const CompareFunc = enum(u8) {
    always = 1,
    less = 2,
    less_equal = 3,
};

/// Описание графического конвейера (`Pipeline`).
pub const PipelineDesc = extern struct {
    shader: ShaderId,
    vs_entry: SliceViewConst(u8),
    fs_entry: SliceViewConst(u8),
    vertex_buffers: SliceViewConst(VertexBufferDesc),
    bind_group_layouts: SliceViewConst(BindGroupLayoutId),
    topology: PrimitiveTopology,
    cull_mode: CullMode,
    blend_mode: BlendMode,
    depth_test: bool,
    depth_write: bool,
    depth_compare: CompareFunc,
};

/// Видимость биндинга по стадиям шейдера.
pub const ShaderStageMask = packed struct(u8) {
    vertex: bool = false,
    fragment: bool = false,
    _pad: u6 = 0,

    pub const all_graphics: ShaderStageMask = .{ .vertex = true, .fragment = true };
};

/// Тип ресурса в раскладке биндингов.
pub const BindKind = enum(u8) {
    uniform_buffer = 1,
    storage_buffer_read = 2,
    texture_2d = 3,
    texture_2d_array = 4,
    sampler = 5,
};

/// Запись раскладки группы биндингов.
pub const BindLayoutEntry = extern struct {
    binding: u32,
    visibility: ShaderStageMask,
    kind: BindKind,
    has_dynamic_offset: bool,
};

/// Привязка конкретного ресурса к слоту `BindGroup`.
pub const BindResourceEntry = extern struct {
    binding: u32,
    buffer: BufferId,
    offset: u64,
    size: u64,
    texture: TextureId,
    sampler: SamplerId,
};

/// Область отсечения (Scissor) в пикселях.
pub const ScissorRect = extern struct {
    x: u32,
    y: u32,
    width: u32,
    height: u32,

    pub const empty: ScissorRect = .{ .x = 0, .y = 0, .width = 0, .height = 0 };
};

/// Низкоуровневая команда отрисовки (`DrawItem`).
pub const DrawItem = extern struct {
    sort_key: u64,
    pipeline: PipelineId,
    bind_groups: [MAX_BOUND_GROUPS]BindGroupId,
    dynamic_offsets: [MAX_BOUND_GROUPS]u32,
    dynamic_offset_count: u8,
    vertex_buffers: [MAX_BOUND_VBUFFERS]BufferId,
    vertex_offsets: [MAX_BOUND_VBUFFERS]u64,
    index_buffer: BufferId,
    index_offset: u64,
    element_count: u32,
    instance_count: u32,
    first_element: u32,
    first_instance: u32,
    scissor: ScissorRect,

    pub const empty: DrawItem = .{
        .sort_key = 0,
        .pipeline = 0,
        .bind_groups = .{ 0, 0, 0, 0 },
        .dynamic_offsets = .{ 0, 0, 0, 0 },
        .dynamic_offset_count = 0,
        .vertex_buffers = .{ 0, 0, 0, 0 },
        .vertex_offsets = .{ 0, 0, 0, 0 },
        .index_buffer = 0,
        .index_offset = 0,
        .element_count = 0,
        .instance_count = 1,
        .first_element = 0,
        .first_instance = 0,
        .scissor = .empty,
    };
};

/// C-ABI интерфейс RHI-рендера.
pub const RenderApi = extern struct {
    pub const Self = @This();

    ctx: ?*anyopaque,
    vtable: *const VTable,

    pub const VTable = extern struct {
        attachSurface: *const fn (ctx: ?*anyopaque, desc: *const RenderSurfaceDesc) callconv(.c) bool,
        resizeSurface: *const fn (ctx: ?*anyopaque, width: u32, height: u32) callconv(.c) bool,
        detachSurface: *const fn (ctx: ?*anyopaque) callconv(.c) void,
        getViewportSize: *const fn (ctx: ?*anyopaque) callconv(.c) ViewportSize,
        setClearColor: *const fn (ctx: ?*anyopaque, color: ClearColor) callconv(.c) void,
        createBuffer: *const fn (ctx: ?*anyopaque, usage: BufferUsage, size: u64) callconv(.c) BufferId,
        writeBuffer: *const fn (ctx: ?*anyopaque, id: BufferId, offset: u64, data: SliceViewConst(u8)) callconv(.c) bool,
        destroyBuffer: *const fn (ctx: ?*anyopaque, id: BufferId) callconv(.c) void,
        createTexture: *const fn (ctx: ?*anyopaque, desc: *const TextureDesc) callconv(.c) TextureId,
        writeTextureLayer: *const fn (ctx: ?*anyopaque, id: TextureId, layer: u32, data: SliceViewConst(u8)) callconv(.c) bool,
        destroyTexture: *const fn (ctx: ?*anyopaque, id: TextureId) callconv(.c) void,
        createSampler: *const fn (ctx: ?*anyopaque, desc: *const SamplerDesc) callconv(.c) SamplerId,
        destroySampler: *const fn (ctx: ?*anyopaque, id: SamplerId) callconv(.c) void,
        createShaderWgsl: *const fn (ctx: ?*anyopaque, code: SliceViewConst(u8)) callconv(.c) ShaderId,
        destroyShader: *const fn (ctx: ?*anyopaque, id: ShaderId) callconv(.c) void,
        createBindGroupLayout: *const fn (ctx: ?*anyopaque, entries: SliceViewConst(BindLayoutEntry)) callconv(.c) BindGroupLayoutId,
        destroyBindGroupLayout: *const fn (ctx: ?*anyopaque, id: BindGroupLayoutId) callconv(.c) void,
        createBindGroup: *const fn (ctx: ?*anyopaque, layout: BindGroupLayoutId, entries: SliceViewConst(BindResourceEntry)) callconv(.c) BindGroupId,
        destroyBindGroup: *const fn (ctx: ?*anyopaque, id: BindGroupId) callconv(.c) void,
        createPipeline: *const fn (ctx: ?*anyopaque, desc: *const PipelineDesc) callconv(.c) PipelineId,
        destroyPipeline: *const fn (ctx: ?*anyopaque, id: PipelineId) callconv(.c) void,
        submitDraw: *const fn (ctx: ?*anyopaque, item: DrawItem) callconv(.c) bool,
    };

    pub fn attachSurface(self: Self, desc: *const RenderSurfaceDesc) bool {
        return self.vtable.attachSurface(self.ctx, desc);
    }
    pub fn resizeSurface(self: Self, width: u32, height: u32) bool {
        return self.vtable.resizeSurface(self.ctx, width, height);
    }
    pub fn detachSurface(self: Self) void {
        self.vtable.detachSurface(self.ctx);
    }
    pub fn getViewportSize(self: Self) ViewportSize {
        return self.vtable.getViewportSize(self.ctx);
    }
    pub fn setClearColor(self: Self, color: ClearColor) void {
        self.vtable.setClearColor(self.ctx, color);
    }
    pub fn createBuffer(self: Self, usage: BufferUsage, size: u64) BufferId {
        return self.vtable.createBuffer(self.ctx, usage, size);
    }
    pub fn writeBuffer(self: Self, id: BufferId, offset: u64, data: []const u8) bool {
        return self.vtable.writeBuffer(self.ctx, id, offset, .sliceOf(data));
    }
    pub fn destroyBuffer(self: Self, id: BufferId) void {
        self.vtable.destroyBuffer(self.ctx, id);
    }
    pub fn createTexture(self: Self, desc: *const TextureDesc) TextureId {
        return self.vtable.createTexture(self.ctx, desc);
    }
    pub fn writeTextureLayer(self: Self, id: TextureId, layer: u32, data: []const u8) bool {
        return self.vtable.writeTextureLayer(self.ctx, id, layer, .sliceOf(data));
    }
    pub fn destroyTexture(self: Self, id: TextureId) void {
        self.vtable.destroyTexture(self.ctx, id);
    }
    pub fn createSampler(self: Self, desc: *const SamplerDesc) SamplerId {
        return self.vtable.createSampler(self.ctx, desc);
    }
    pub fn destroySampler(self: Self, id: SamplerId) void {
        self.vtable.destroySampler(self.ctx, id);
    }
    pub fn createShaderWgsl(self: Self, code: []const u8) ShaderId {
        return self.vtable.createShaderWgsl(self.ctx, .sliceOf(code));
    }
    pub fn destroyShader(self: Self, id: ShaderId) void {
        self.vtable.destroyShader(self.ctx, id);
    }
    pub fn createBindGroupLayout(self: Self, entries: []const BindLayoutEntry) BindGroupLayoutId {
        return self.vtable.createBindGroupLayout(self.ctx, .sliceOf(entries));
    }
    pub fn destroyBindGroupLayout(self: Self, id: BindGroupLayoutId) void {
        self.vtable.destroyBindGroupLayout(self.ctx, id);
    }
    pub fn createBindGroup(self: Self, layout: BindGroupLayoutId, entries: []const BindResourceEntry) BindGroupId {
        return self.vtable.createBindGroup(self.ctx, layout, .sliceOf(entries));
    }
    pub fn destroyBindGroup(self: Self, id: BindGroupId) void {
        self.vtable.destroyBindGroup(self.ctx, id);
    }
    pub fn createPipeline(self: Self, desc: *const PipelineDesc) PipelineId {
        return self.vtable.createPipeline(self.ctx, desc);
    }
    pub fn destroyPipeline(self: Self, id: PipelineId) void {
        self.vtable.destroyPipeline(self.ctx, id);
    }
    pub fn submitDraw(self: Self, item: DrawItem) bool {
        return self.vtable.submitDraw(self.ctx, item);
    }
};
