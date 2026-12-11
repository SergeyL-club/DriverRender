const std = @import("std");
const sdk = @import("sdk");
const render_sdk = @import("render_sdk");
const wgpu = @import("wgpu.zig");

const AllocatorApi = sdk.AllocatorApi;
const RenderSurfaceDesc = render_sdk.RenderSurfaceDesc;

/// Внутренняя запись текстуры и её `TextureView`.
pub const TextureResource = struct {
    texture: wgpu.Texture,
    view: wgpu.TextureView,
    width: u32,
    height: u32,
    layers: u32,
    bytes_per_pixel: u32,
};

/// Внутренняя запись графического конвейера и его `PipelineLayout`.
pub const PipelineResource = struct {
    pipeline: wgpu.RenderPipeline,
    layout: ?wgpu.PipelineLayout,
};

/// Типизированный пул GPU-ресурсов с 16-битными поколениями хэндлов.
pub fn ResourcePool(comptime T: type, comptime max_items: usize) type {
    return struct {
        const Self = @This();

        const Slot = struct {
            generation: u16 = 1,
            active: bool = false,
            value: T = undefined,
        };

        slots: [max_items]Slot = [_]Slot{.{}} ** max_items,

        /// Помещает значение в свободный слот и возвращает хэндл `u32` (`0` при переполнении).
        pub fn insert(self: *Self, val: T) u32 {
            var i: usize = 1;
            while (i < max_items) : (i += 1) {
                if (!self.slots[i].active) {
                    self.slots[i].active = true;
                    self.slots[i].value = val;
                    return (@as(u32, self.slots[i].generation) << 16) | @as(u32, @intCast(i));
                }
            }
            return 0;
        }

        /// Возвращает значение по хэндлу с проверкой поколения.
        pub fn get(self: *const Self, id: u32) ?T {
            if (id == 0) return null;
            const idx: usize = id & 0xFFFF;
            const gen: u16 = @intCast(id >> 16);
            if (idx == 0 or idx >= max_items) return null;
            const slot = &self.slots[idx];
            if (!slot.active or slot.generation != gen) return null;
            return slot.value;
        }

        /// Освобождает слот и инкрементирует поколение.
        pub fn remove(self: *Self, id: u32) ?T {
            if (id == 0) return null;
            const idx: usize = id & 0xFFFF;
            const gen: u16 = @intCast(id >> 16);
            if (idx == 0 or idx >= max_items) return null;
            const slot = &self.slots[idx];
            if (!slot.active or slot.generation != gen) return null;
            const val = slot.value;
            slot.active = false;
            slot.generation +%= 1;
            if (slot.generation == 0) slot.generation = 1;
            return val;
        }
    };
}

/// Состояние RHI-драйвера `DriverRender`.
pub const RenderState = struct {
    const Self = @This();

    alloc_api: AllocatorApi,

    instance: ?wgpu.Instance = null,
    surface: ?wgpu.Surface = null,
    adapter: ?wgpu.Adapter = null,
    device: ?wgpu.Device = null,
    queue: ?wgpu.Queue = null,

    depth_tex: ?wgpu.Texture = null,
    depth_view: ?wgpu.TextureView = null,

    target_surface: RenderSurfaceDesc = .empty,
    has_surface: bool = false,
    width: u32 = 0,
    height: u32 = 0,
    clear_color: render_sdk.ClearColor = .default_sky,

    buffers: ResourcePool(wgpu.Buffer, 1024) = .{},
    textures: ResourcePool(TextureResource, 512) = .{},
    samplers: ResourcePool(wgpu.Sampler, 64) = .{},
    shaders: ResourcePool(wgpu.ShaderModule, 128) = .{},
    bg_layouts: ResourcePool(wgpu.BindGroupLayout, 128) = .{},
    bind_groups: ResourcePool(wgpu.BindGroup, 1024) = .{},
    pipelines: ResourcePool(PipelineResource, 256) = .{},

    draws: std.ArrayListUnmanaged(render_sdk.DrawItem) = .empty,

    /// Создаёт пустое состояние рендера без привязки к окну.
    pub fn initEmpty(alloc_api: AllocatorApi) Self {
        return .{ .alloc_api = alloc_api };
    }

    /// Инициализирует `wgpu` устройство, очередь, поверхность и буфер глубины.
    pub fn initGpu(self: *Self, surface_info: RenderSurfaceDesc) bool {
        self.releaseGpu();
        self.target_surface = surface_info;
        self.has_surface = true;

        const inst_desc: wgpu.InstanceDescriptor = .{};
        const instance = wgpu.wgpuCreateInstance(&inst_desc) orelse return false;
        errdefer wgpu.wgpuInstanceRelease(instance);

        const surface = createPlatformSurface(instance, surface_info) orelse return false;
        errdefer wgpu.wgpuSurfaceRelease(surface);

        const adapter = requestAdapterSync(instance, surface) orelse return false;
        errdefer wgpu.wgpuAdapterRelease(adapter);

        const device = requestDeviceSync(instance, adapter) orelse return false;
        errdefer wgpu.wgpuDeviceRelease(device);

        const queue = wgpu.wgpuDeviceGetQueue(device) orelse return false;

        self.instance = instance;
        self.surface = surface;
        self.adapter = adapter;
        self.device = device;
        self.queue = queue;

        return self.configureSurface(surface_info.width, surface_info.height);
    }

    /// Перенастраивает свопчейн и буфер глубины при изменении размеров поверхности.
    pub fn configureSurface(self: *Self, width: u32, height: u32) bool {
        if (width == 0 or height == 0) return true;
        const surface = self.surface orelse return false;
        const device = self.device orelse return false;

        if (self.depth_view) |v| wgpu.wgpuTextureViewRelease(v);
        if (self.depth_tex) |t| wgpu.wgpuTextureRelease(t);
        self.depth_view = null;
        self.depth_tex = null;

        const config: wgpu.SurfaceConfiguration = .{
            .device = device,
            .format = wgpu.TEXTURE_FORMAT_BGRA8_UNORM,
            .usage = wgpu.TEXTURE_USAGE_RENDER_ATTACHMENT,
            .width = width,
            .height = height,
            .alpha_mode = wgpu.COMPOSITE_ALPHA_MODE_OPAQUE,
            .present_mode = wgpu.PRESENT_MODE_FIFO,
        };
        wgpu.wgpuSurfaceConfigure(surface, &config);

        const depth_desc: wgpu.TextureDescriptor = .{
            .usage = wgpu.TEXTURE_USAGE_RENDER_ATTACHMENT,
            .size = .{ .width = width, .height = height, .depth_or_array_layers = 1 },
            .format = wgpu.TEXTURE_FORMAT_DEPTH24_PLUS,
        };
        const depth_tex = wgpu.wgpuDeviceCreateTexture(device, &depth_desc) orelse return false;
        const depth_view = wgpu.wgpuTextureCreateView(depth_tex, null) orelse {
            wgpu.wgpuTextureRelease(depth_tex);
            return false;
        };

        self.depth_tex = depth_tex;
        self.depth_view = depth_view;
        self.width = width;
        self.height = height;
        self.target_surface.width = width;
        self.target_surface.height = height;
        return true;
    }

    /// Освобождает все GPU-ресурсы, пулы хэндлов и поверхность вывода.
    pub fn releaseGpu(self: *Self) void {
        for (&self.pipelines.slots) |*slot| {
            if (slot.active) {
                wgpu.wgpuRenderPipelineRelease(slot.value.pipeline);
                if (slot.value.layout) |l| wgpu.wgpuPipelineLayoutRelease(l);
                slot.active = false;
                slot.generation +%= 1;
                if (slot.generation == 0) slot.generation = 1;
            }
        }
        for (&self.bind_groups.slots) |*slot| {
            if (slot.active) {
                wgpu.wgpuBindGroupRelease(slot.value);
                slot.active = false;
                slot.generation +%= 1;
                if (slot.generation == 0) slot.generation = 1;
            }
        }
        for (&self.bg_layouts.slots) |*slot| {
            if (slot.active) {
                wgpu.wgpuBindGroupLayoutRelease(slot.value);
                slot.active = false;
                slot.generation +%= 1;
                if (slot.generation == 0) slot.generation = 1;
            }
        }
        for (&self.shaders.slots) |*slot| {
            if (slot.active) {
                wgpu.wgpuShaderModuleRelease(slot.value);
                slot.active = false;
                slot.generation +%= 1;
                if (slot.generation == 0) slot.generation = 1;
            }
        }
        for (&self.samplers.slots) |*slot| {
            if (slot.active) {
                wgpu.wgpuSamplerRelease(slot.value);
                slot.active = false;
                slot.generation +%= 1;
                if (slot.generation == 0) slot.generation = 1;
            }
        }
        for (&self.textures.slots) |*slot| {
            if (slot.active) {
                wgpu.wgpuTextureViewRelease(slot.value.view);
                wgpu.wgpuTextureRelease(slot.value.texture);
                slot.active = false;
                slot.generation +%= 1;
                if (slot.generation == 0) slot.generation = 1;
            }
        }
        for (&self.buffers.slots) |*slot| {
            if (slot.active) {
                wgpu.wgpuBufferRelease(slot.value);
                slot.active = false;
                slot.generation +%= 1;
                if (slot.generation == 0) slot.generation = 1;
            }
        }

        if (self.depth_view) |v| wgpu.wgpuTextureViewRelease(v);
        if (self.depth_tex) |t| wgpu.wgpuTextureRelease(t);
        if (self.queue) |q| wgpu.wgpuQueueRelease(q);
        if (self.device) |d| wgpu.wgpuDeviceRelease(d);
        if (self.adapter) |a| wgpu.wgpuAdapterRelease(a);
        if (self.surface) |s| {
            wgpu.wgpuSurfaceUnconfigure(s);
            wgpu.wgpuSurfaceRelease(s);
        }
        if (self.instance) |i| wgpu.wgpuInstanceRelease(i);

        self.depth_view = null;
        self.depth_tex = null;
        self.queue = null;
        self.device = null;
        self.adapter = null;
        self.surface = null;
        self.instance = null;
        self.width = 0;
        self.height = 0;
    }
};

fn createPlatformSurface(instance: wgpu.Instance, info: RenderSurfaceDesc) ?wgpu.Surface {
    return switch (info.backend) {
        .win32 => blk: {
            const win_source: wgpu.SurfaceSourceWindowsHWND = .{
                .hinstance = info.display,
                .hwnd = info.window,
            };
            const desc: wgpu.SurfaceDescriptor = .{ .next_in_chain = &win_source.chain };
            break :blk wgpu.wgpuInstanceCreateSurface(instance, &desc);
        },
        .wayland => blk: {
            const src: wgpu.SurfaceSourceWaylandSurface = .{
                .display = info.display,
                .surface = info.window,
            };
            const desc: wgpu.SurfaceDescriptor = .{ .next_in_chain = &src.chain };
            break :blk wgpu.wgpuInstanceCreateSurface(instance, &desc);
        },
        .x11 => blk: {
            const src: wgpu.SurfaceSourceXlibWindow = .{
                .display = info.display,
                .window = @intFromPtr(info.window),
            };
            const desc: wgpu.SurfaceDescriptor = .{ .next_in_chain = &src.chain };
            break :blk wgpu.wgpuInstanceCreateSurface(instance, &desc);
        },
        .cocoa => blk: {
            const src: wgpu.SurfaceSourceMetalLayer = .{
                .layer = info.window,
            };
            const desc: wgpu.SurfaceDescriptor = .{ .next_in_chain = &src.chain };
            break :blk wgpu.wgpuInstanceCreateSurface(instance, &desc);
        },
        .none => null,
    };
}

fn requestAdapterSync(instance: wgpu.Instance, surface: wgpu.Surface) ?wgpu.Adapter {
    const Result = struct { adapter: ?wgpu.Adapter = null, done: bool = false };
    var res: Result = .{};
    const cb = struct {
        fn onAdapter(status: u32, adapter: ?wgpu.Adapter, _: wgpu.StringView, ud1: ?*anyopaque, _: ?*anyopaque) callconv(.c) void {
            const out: *Result = @ptrCast(@alignCast(ud1.?));
            if (status == 1) out.adapter = adapter;
            out.done = true;
        }
    }.onAdapter;

    const opts: wgpu.RequestAdapterOptions = .{ .compatible_surface = surface };
    _ = wgpu.wgpuInstanceRequestAdapter(instance, &opts, .{ .callback = cb, .userdata1 = &res });
    while (!res.done) wgpu.wgpuInstanceProcessEvents(instance);
    return res.adapter;
}

fn requestDeviceSync(instance: wgpu.Instance, adapter: wgpu.Adapter) ?wgpu.Device {
    const Result = struct { device: ?wgpu.Device = null, done: bool = false };
    var res: Result = .{};
    const cb = struct {
        fn onDevice(status: u32, device: ?wgpu.Device, _: wgpu.StringView, ud1: ?*anyopaque, _: ?*anyopaque) callconv(.c) void {
            const out: *Result = @ptrCast(@alignCast(ud1.?));
            if (status == 1) out.device = device;
            out.done = true;
        }
    }.onDevice;

    const desc: wgpu.DeviceDescriptor = .{};
    _ = wgpu.wgpuAdapterRequestDevice(adapter, &desc, .{ .callback = cb, .userdata1 = &res });
    while (!res.done) wgpu.wgpuInstanceProcessEvents(instance);
    return res.device;
}
