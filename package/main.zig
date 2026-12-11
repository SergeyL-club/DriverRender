const std = @import("std");
const sdk = @import("sdk");
const render_sdk = @import("render_sdk");
const wgpu = @import("wgpu.zig");
const state = @import("state.zig");

const AllocatorApi = sdk.AllocatorApi;
const ResourcesApi = sdk.ResourcesApi;
const SliceViewConst = sdk.SliceViewConst;

const RenderApi = render_sdk.RenderApi;
const RenderSurfaceDesc = render_sdk.RenderSurfaceDesc;
const RenderState = state.RenderState;

/// Ресурс в `World.resources`, хранящий активный контекст `render`.
pub const RenderContextRes = extern struct {
    ptr: ?*RenderState,
};

const Info: sdk.PackageInfo = .{
    .name = .sliceOf("render"),
    .version = .{ .major = 0, .minor = 3, .patch = 0 },
};

const Requires = sdk.RequireSchema(&.{});

const Imports = sdk.ImportSchema(&.{
    .add("allocator", AllocatorApi),
    .add("resources", ResourcesApi),
});

const Exports = sdk.ExportSchema(&.{
    .named("render.api", RenderApi),
});

const Phases = sdk.PhaseSchema(&.{
    .add("Render", .{ .order = 20, .after = "Update", .needs_barrier = true }),
});

const FrameQuery = sdk.QuerySchema(&.{});

const Systems = sdk.SystemSchema(&.{
    .add("render.frame", "Render", frameStep, FrameQuery, .{
        .single_threaded = true,
        .affinity = .main_thread,
    }),
});

var active_state: ?*RenderState = null;

fn mapBufferUsage(usage: render_sdk.BufferUsage) wgpu.Flags {
    return switch (usage) {
        .vertex => wgpu.BUFFER_USAGE_VERTEX | wgpu.BUFFER_USAGE_COPY_DST,
        .index => wgpu.BUFFER_USAGE_INDEX | wgpu.BUFFER_USAGE_COPY_DST,
        .uniform => wgpu.BUFFER_USAGE_UNIFORM | wgpu.BUFFER_USAGE_COPY_DST,
        .storage => wgpu.BUFFER_USAGE_STORAGE | wgpu.BUFFER_USAGE_COPY_DST,
    };
}

fn mapTextureFormat(fmt: render_sdk.TextureFormat) struct { wgpu_fmt: u32, bpp: u32 } {
    return switch (fmt) {
        .rgba8_unorm => .{ .wgpu_fmt = wgpu.TEXTURE_FORMAT_RGBA8_UNORM, .bpp = 4 },
        .bgra8_unorm => .{ .wgpu_fmt = wgpu.TEXTURE_FORMAT_BGRA8_UNORM, .bpp = 4 },
        .r8_unorm => .{ .wgpu_fmt = wgpu.TEXTURE_FORMAT_R8_UNORM, .bpp = 1 },
    };
}

fn mapFilter(mode: render_sdk.FilterMode) u32 {
    return switch (mode) {
        .nearest => wgpu.FILTER_MODE_NEAREST,
        .linear => wgpu.FILTER_MODE_LINEAR,
    };
}

fn mapAddress(mode: render_sdk.AddressMode) u32 {
    return switch (mode) {
        .clamp_to_edge => wgpu.ADDRESS_MODE_CLAMP_TO_EDGE,
        .repeat => wgpu.ADDRESS_MODE_REPEAT,
        .mirror_repeat => wgpu.ADDRESS_MODE_MIRROR_REPEAT,
    };
}

fn mapVertexFormat(fmt: render_sdk.VertexFormat) u32 {
    return switch (fmt) {
        .float32 => wgpu.VERTEX_FORMAT_FLOAT32,
        .float32x2 => wgpu.VERTEX_FORMAT_FLOAT32X2,
        .float32x3 => wgpu.VERTEX_FORMAT_FLOAT32X3,
        .float32x4 => wgpu.VERTEX_FORMAT_FLOAT32X4,
        .uint32 => wgpu.VERTEX_FORMAT_UINT32,
    };
}

fn mapStepMode(mode: render_sdk.VertexStepMode) u32 {
    return switch (mode) {
        .vertex => wgpu.VERTEX_STEP_MODE_VERTEX,
        .instance => wgpu.VERTEX_STEP_MODE_INSTANCE,
    };
}

fn mapCullMode(mode: render_sdk.CullMode) u32 {
    return switch (mode) {
        .none => wgpu.CULL_MODE_NONE,
        .front => wgpu.CULL_MODE_FRONT,
        .back => wgpu.CULL_MODE_BACK,
    };
}

fn mapTopology(topo: render_sdk.PrimitiveTopology) u32 {
    return switch (topo) {
        .triangle_list => wgpu.PRIMITIVE_TOPOLOGY_TRIANGLE_LIST,
        .line_list => wgpu.PRIMITIVE_TOPOLOGY_LINE_LIST,
    };
}

fn mapCompare(func: render_sdk.CompareFunc) u32 {
    return switch (func) {
        .always => wgpu.COMPARE_FUNCTION_ALWAYS,
        .less => wgpu.COMPARE_FUNCTION_LESS,
        .less_equal => wgpu.COMPARE_FUNCTION_LESS_EQUAL,
    };
}

fn mapStageMask(mask: render_sdk.ShaderStageMask) wgpu.Flags {
    var flags: wgpu.Flags = 0;
    if (mask.vertex) flags |= wgpu.SHADER_STAGE_VERTEX;
    if (mask.fragment) flags |= wgpu.SHADER_STAGE_FRAGMENT;
    return flags;
}

fn apiAttachSurface(raw: ?*anyopaque, desc: *const RenderSurfaceDesc) callconv(.c) bool {
    const st: *RenderState = @ptrCast(@alignCast(raw.?));
    if (desc.backend == .none or desc.width == 0 or desc.height == 0) return false;
    return st.initGpu(desc.*);
}

fn apiResizeSurface(raw: ?*anyopaque, width: u32, height: u32) callconv(.c) bool {
    const st: *RenderState = @ptrCast(@alignCast(raw.?));
    if (!st.has_surface) return false;
    if (width == 0 or height == 0) {
        st.width = 0;
        st.height = 0;
        return true;
    }
    if (st.surface == null) {
        var next = st.target_surface;
        next.width = width;
        next.height = height;
        return st.initGpu(next);
    }
    return st.configureSurface(width, height);
}

fn apiDetachSurface(raw: ?*anyopaque) callconv(.c) void {
    const st: *RenderState = @ptrCast(@alignCast(raw.?));
    st.has_surface = false;
    st.target_surface = .empty;
    st.releaseGpu();
}

fn apiGetViewportSize(raw: ?*anyopaque) callconv(.c) render_sdk.ViewportSize {
    const st: *const RenderState = @ptrCast(@alignCast(raw.?));
    return .{ .width = st.width, .height = st.height };
}

fn apiSetClearColor(raw: ?*anyopaque, color: render_sdk.ClearColor) callconv(.c) void {
    const st: *RenderState = @ptrCast(@alignCast(raw.?));
    st.clear_color = color;
}

fn apiCreateBuffer(raw: ?*anyopaque, usage: render_sdk.BufferUsage, size: u64) callconv(.c) render_sdk.BufferId {
    const st: *RenderState = @ptrCast(@alignCast(raw.?));
    const device = st.device orelse return 0;
    if (size == 0) return 0;

    const desc: wgpu.BufferDescriptor = .{ .usage = mapBufferUsage(usage), .size = size };
    const buf = wgpu.wgpuDeviceCreateBuffer(device, &desc) orelse return 0;
    const id = st.buffers.insert(buf);
    if (id == 0) wgpu.wgpuBufferRelease(buf);
    return id;
}

fn apiWriteBuffer(raw: ?*anyopaque, id: render_sdk.BufferId, offset: u64, data: SliceViewConst(u8)) callconv(.c) bool {
    const st: *RenderState = @ptrCast(@alignCast(raw.?));
    const queue = st.queue orelse return false;
    const buf = st.buffers.get(id) orelse return false;
    const slice = data.atSlice();
    if (slice.len == 0) return true;
    wgpu.wgpuQueueWriteBuffer(queue, buf, offset, slice.ptr, slice.len);
    return true;
}

fn apiDestroyBuffer(raw: ?*anyopaque, id: render_sdk.BufferId) callconv(.c) void {
    const st: *RenderState = @ptrCast(@alignCast(raw.?));
    if (st.buffers.remove(id)) |buf| wgpu.wgpuBufferRelease(buf);
}

fn apiCreateTexture(raw: ?*anyopaque, desc: *const render_sdk.TextureDesc) callconv(.c) render_sdk.TextureId {
    const st: *RenderState = @ptrCast(@alignCast(raw.?));
    const device = st.device orelse return 0;
    if (desc.width == 0 or desc.height == 0) return 0;

    const layers: u32 = @max(desc.layers, 1);
    const fmt_info = mapTextureFormat(desc.format);
    const tex_desc: wgpu.TextureDescriptor = .{
        .usage = wgpu.TEXTURE_USAGE_TEXTURE_BINDING | wgpu.TEXTURE_USAGE_COPY_DST,
        .size = .{ .width = desc.width, .height = desc.height, .depth_or_array_layers = layers },
        .format = fmt_info.wgpu_fmt,
    };
    const tex = wgpu.wgpuDeviceCreateTexture(device, &tex_desc) orelse return 0;

    const view_desc: wgpu.TextureViewDescriptor = .{
        .format = fmt_info.wgpu_fmt,
        .dimension = if (layers > 1) wgpu.TEXTURE_VIEW_DIMENSION_2D_ARRAY else wgpu.TEXTURE_VIEW_DIMENSION_2D,
        .array_layer_count = layers,
    };
    const view = wgpu.wgpuTextureCreateView(tex, &view_desc) orelse {
        wgpu.wgpuTextureRelease(tex);
        return 0;
    };

    const id = st.textures.insert(.{
        .texture = tex,
        .view = view,
        .width = desc.width,
        .height = desc.height,
        .layers = layers,
        .bytes_per_pixel = fmt_info.bpp,
    });
    if (id == 0) {
        wgpu.wgpuTextureViewRelease(view);
        wgpu.wgpuTextureRelease(tex);
    }
    return id;
}

fn apiWriteTextureLayer(raw: ?*anyopaque, id: render_sdk.TextureId, layer: u32, data: SliceViewConst(u8)) callconv(.c) bool {
    const st: *RenderState = @ptrCast(@alignCast(raw.?));
    const queue = st.queue orelse return false;
    const res = st.textures.get(id) orelse return false;
    if (layer >= res.layers) return false;

    const src = data.atSlice();
    const unaligned_bpr = res.width * res.bytes_per_pixel;
    const expected_bytes: usize = @as(usize, unaligned_bpr) * @as(usize, res.height);
    if (src.len < expected_bytes) return false;

    const dst: wgpu.TexelCopyTextureInfo = .{ .texture = res.texture, .origin = .{ .x = 0, .y = 0, .z = layer } };
    const extent: wgpu.Extent3D = .{ .width = res.width, .height = res.height, .depth_or_array_layers = 1 };
    const aligned_bpr = std.mem.alignForward(u32, unaligned_bpr, 256);

    if (aligned_bpr == unaligned_bpr) {
        const layout: wgpu.TexelCopyBufferLayout = .{ .bytes_per_row = aligned_bpr, .rows_per_image = res.height };
        wgpu.wgpuQueueWriteTexture(queue, &dst, src.ptr, expected_bytes, &layout, &extent);
        return true;
    }

    const alloc = st.alloc_api.stdAllocator();
    const total_padded: usize = @as(usize, aligned_bpr) * @as(usize, res.height);
    const padded = alloc.alloc(u8, total_padded) catch return false;
    defer alloc.free(padded);
    @memset(padded, 0);

    var row: u32 = 0;
    while (row < res.height) : (row += 1) {
        const s_off = @as(usize, row) * @as(usize, unaligned_bpr);
        const d_off = @as(usize, row) * @as(usize, aligned_bpr);
        @memcpy(padded[d_off .. d_off + unaligned_bpr], src[s_off .. s_off + unaligned_bpr]);
    }
    const layout: wgpu.TexelCopyBufferLayout = .{ .bytes_per_row = aligned_bpr, .rows_per_image = res.height };
    wgpu.wgpuQueueWriteTexture(queue, &dst, padded.ptr, total_padded, &layout, &extent);
    return true;
}

fn apiDestroyTexture(raw: ?*anyopaque, id: render_sdk.TextureId) callconv(.c) void {
    const st: *RenderState = @ptrCast(@alignCast(raw.?));
    if (st.textures.remove(id)) |res| {
        wgpu.wgpuTextureViewRelease(res.view);
        wgpu.wgpuTextureRelease(res.texture);
    }
}

fn apiCreateSampler(raw: ?*anyopaque, desc: *const render_sdk.SamplerDesc) callconv(.c) render_sdk.SamplerId {
    const st: *RenderState = @ptrCast(@alignCast(raw.?));
    const device = st.device orelse return 0;

    const s_desc: wgpu.SamplerDescriptor = .{
        .address_mode_u = mapAddress(desc.address_u),
        .address_mode_v = mapAddress(desc.address_v),
        .address_mode_w = wgpu.ADDRESS_MODE_CLAMP_TO_EDGE,
        .mag_filter = mapFilter(desc.mag_filter),
        .min_filter = mapFilter(desc.min_filter),
        .mipmap_filter = mapFilter(desc.min_filter),
    };
    const smp = wgpu.wgpuDeviceCreateSampler(device, &s_desc) orelse return 0;
    const id = st.samplers.insert(smp);
    if (id == 0) wgpu.wgpuSamplerRelease(smp);
    return id;
}

fn apiDestroySampler(raw: ?*anyopaque, id: render_sdk.SamplerId) callconv(.c) void {
    const st: *RenderState = @ptrCast(@alignCast(raw.?));
    if (st.samplers.remove(id)) |smp| wgpu.wgpuSamplerRelease(smp);
}

fn apiCreateShaderWgsl(raw: ?*anyopaque, code: SliceViewConst(u8)) callconv(.c) render_sdk.ShaderId {
    const st: *RenderState = @ptrCast(@alignCast(raw.?));
    const device = st.device orelse return 0;
    const src = code.atSlice();
    if (src.len == 0) return 0;

    const wgsl: wgpu.ShaderSourceWGSL = .{ .code = wgpu.StringView.fromSlice(src) };
    const desc: wgpu.ShaderModuleDescriptor = .{ .next_in_chain = &wgsl.chain };
    const sh = wgpu.wgpuDeviceCreateShaderModule(device, &desc) orelse return 0;
    const id = st.shaders.insert(sh);
    if (id == 0) wgpu.wgpuShaderModuleRelease(sh);
    return id;
}

fn apiDestroyShader(raw: ?*anyopaque, id: render_sdk.ShaderId) callconv(.c) void {
    const st: *RenderState = @ptrCast(@alignCast(raw.?));
    if (st.shaders.remove(id)) |sh| wgpu.wgpuShaderModuleRelease(sh);
}

fn apiCreateBindGroupLayout(raw: ?*anyopaque, entries: SliceViewConst(render_sdk.BindLayoutEntry)) callconv(.c) render_sdk.BindGroupLayoutId {
    const st: *RenderState = @ptrCast(@alignCast(raw.?));
    const device = st.device orelse return 0;
    const in_list = entries.atSlice();
    if (in_list.len > 16) return 0;

    var wgpu_entries: [16]wgpu.BindGroupLayoutEntry = undefined;
    for (in_list, 0..) |item, i| {
        var entry: wgpu.BindGroupLayoutEntry = .{ .binding = item.binding, .visibility = mapStageMask(item.visibility) };
        const dyn = if (item.has_dynamic_offset) wgpu.OPTIONAL_BOOL_TRUE else wgpu.OPTIONAL_BOOL_FALSE;
        switch (item.kind) {
            .uniform_buffer => entry.buffer = .{ .type = wgpu.BUFFER_BINDING_TYPE_UNIFORM, .has_dynamic_offset = dyn },
            .storage_buffer_read => entry.buffer = .{ .type = wgpu.BUFFER_BINDING_TYPE_READ_ONLY_STORAGE, .has_dynamic_offset = dyn },
            .texture_2d => entry.texture = .{ .sample_type = wgpu.TEXTURE_SAMPLE_TYPE_FLOAT, .view_dimension = wgpu.TEXTURE_VIEW_DIMENSION_2D },
            .texture_2d_array => entry.texture = .{ .sample_type = wgpu.TEXTURE_SAMPLE_TYPE_FLOAT, .view_dimension = wgpu.TEXTURE_VIEW_DIMENSION_2D_ARRAY },
            .sampler => entry.sampler = .{ .type = wgpu.SAMPLER_BINDING_TYPE_FILTERING },
        }
        wgpu_entries[i] = entry;
    }

    const desc: wgpu.BindGroupLayoutDescriptor = .{ .entry_count = in_list.len, .entries = &wgpu_entries };
    const bgl = wgpu.wgpuDeviceCreateBindGroupLayout(device, &desc) orelse return 0;
    const id = st.bg_layouts.insert(bgl);
    if (id == 0) wgpu.wgpuBindGroupLayoutRelease(bgl);
    return id;
}

fn apiDestroyBindGroupLayout(raw: ?*anyopaque, id: render_sdk.BindGroupLayoutId) callconv(.c) void {
    const st: *RenderState = @ptrCast(@alignCast(raw.?));
    if (st.bg_layouts.remove(id)) |bgl| wgpu.wgpuBindGroupLayoutRelease(bgl);
}

fn apiCreateBindGroup(raw: ?*anyopaque, layout_id: render_sdk.BindGroupLayoutId, entries: SliceViewConst(render_sdk.BindResourceEntry)) callconv(.c) render_sdk.BindGroupId {
    const st: *RenderState = @ptrCast(@alignCast(raw.?));
    const device = st.device orelse return 0;
    const bgl = st.bg_layouts.get(layout_id) orelse return 0;
    const in_list = entries.atSlice();
    if (in_list.len > 16) return 0;

    var wgpu_entries: [16]wgpu.BindGroupEntry = undefined;
    for (in_list, 0..) |item, i| {
        var entry: wgpu.BindGroupEntry = .{ .binding = item.binding };
        if (item.buffer != 0) {
            entry.buffer = st.buffers.get(item.buffer) orelse return 0;
            entry.offset = item.offset;
            entry.size = if (item.size == 0) wgpu.WHOLE_SIZE else item.size;
        }
        if (item.texture != 0) entry.texture_view = (st.textures.get(item.texture) orelse return 0).view;
        if (item.sampler != 0) entry.sampler = st.samplers.get(item.sampler) orelse return 0;
        wgpu_entries[i] = entry;
    }

    const desc: wgpu.BindGroupDescriptor = .{ .layout = bgl, .entry_count = in_list.len, .entries = &wgpu_entries };
    const bg = wgpu.wgpuDeviceCreateBindGroup(device, &desc) orelse return 0;
    const id = st.bind_groups.insert(bg);
    if (id == 0) wgpu.wgpuBindGroupRelease(bg);
    return id;
}

fn apiDestroyBindGroup(raw: ?*anyopaque, id: render_sdk.BindGroupId) callconv(.c) void {
    const st: *RenderState = @ptrCast(@alignCast(raw.?));
    if (st.bind_groups.remove(id)) |bg| wgpu.wgpuBindGroupRelease(bg);
}

fn buildBlendState(mode: render_sdk.BlendMode) ?wgpu.BlendState {
    return switch (mode) {
        .solid => null,
        .alpha => .{
            .color = .{ .operation = wgpu.BLEND_OPERATION_ADD, .src_factor = wgpu.BLEND_FACTOR_SRC_ALPHA, .dst_factor = wgpu.BLEND_FACTOR_ONE_MINUS_SRC_ALPHA },
            .alpha = .{ .operation = wgpu.BLEND_OPERATION_ADD, .src_factor = wgpu.BLEND_FACTOR_ONE, .dst_factor = wgpu.BLEND_FACTOR_ONE_MINUS_SRC_ALPHA },
        },
        .additive => .{
            .color = .{ .operation = wgpu.BLEND_OPERATION_ADD, .src_factor = wgpu.BLEND_FACTOR_SRC_ALPHA, .dst_factor = wgpu.BLEND_FACTOR_ONE },
            .alpha = .{ .operation = wgpu.BLEND_OPERATION_ADD, .src_factor = wgpu.BLEND_FACTOR_ONE, .dst_factor = wgpu.BLEND_FACTOR_ONE },
        },
    };
}

fn apiCreatePipeline(raw: ?*anyopaque, desc: *const render_sdk.PipelineDesc) callconv(.c) render_sdk.PipelineId {
    const st: *RenderState = @ptrCast(@alignCast(raw.?));
    const device = st.device orelse return 0;
    const module = st.shaders.get(desc.shader) orelse return 0;

    const vb_list = desc.vertex_buffers.atSlice();
    if (vb_list.len > render_sdk.MAX_BOUND_VBUFFERS) return 0;
    var wgpu_attrs: [32]wgpu.VertexAttribute = undefined;
    var wgpu_layouts: [render_sdk.MAX_BOUND_VBUFFERS]wgpu.VertexBufferLayout = undefined;
    var attr_cursor: usize = 0;

    for (vb_list, 0..) |vb_desc, i| {
        const attrs = vb_desc.attrs.atSlice();
        if (attr_cursor + attrs.len > wgpu_attrs.len) return 0;
        const start = attr_cursor;
        for (attrs) |a| {
            wgpu_attrs[attr_cursor] = .{ .format = mapVertexFormat(a.format), .offset = a.offset, .shader_location = a.location };
            attr_cursor += 1;
        }
        wgpu_layouts[i] = .{
            .step_mode = mapStepMode(vb_desc.step_mode),
            .array_stride = vb_desc.stride,
            .attribute_count = attrs.len,
            .attributes = if (attrs.len != 0) wgpu_attrs[start..attr_cursor].ptr else &wgpu_attrs,
        };
    }

    const bgl_ids = desc.bind_group_layouts.atSlice();
    if (bgl_ids.len > render_sdk.MAX_BOUND_GROUPS) return 0;
    var wgpu_bgls: [render_sdk.MAX_BOUND_GROUPS]wgpu.BindGroupLayout = undefined;
    for (bgl_ids, 0..) |bgl_id, i| wgpu_bgls[i] = st.bg_layouts.get(bgl_id) orelse return 0;

    const pl_desc: wgpu.PipelineLayoutDescriptor = .{ .bind_group_layout_count = bgl_ids.len, .bind_group_layouts = if (bgl_ids.len != 0) &wgpu_bgls else null };
    const pipe_layout = wgpu.wgpuDeviceCreatePipelineLayout(device, &pl_desc) orelse return 0;

    const blend_val = buildBlendState(desc.blend_mode);
    const targets = [_]wgpu.ColorTargetState{.{ .format = wgpu.TEXTURE_FORMAT_BGRA8_UNORM, .blend = if (blend_val) |*b| b else null }};
    const fragment: wgpu.FragmentState = .{ .module = module, .entry_point = wgpu.StringView.fromSlice(desc.fs_entry.atSlice()), .target_count = targets.len, .targets = &targets };
    const depth_state: wgpu.DepthStencilState = .{
        .format = wgpu.TEXTURE_FORMAT_DEPTH24_PLUS,
        .depth_write_enabled = if (desc.depth_write) wgpu.OPTIONAL_BOOL_TRUE else wgpu.OPTIONAL_BOOL_FALSE,
        .depth_compare = if (desc.depth_test) mapCompare(desc.depth_compare) else wgpu.COMPARE_FUNCTION_ALWAYS,
    };
    const pipe_desc: wgpu.RenderPipelineDescriptor = .{
        .layout = pipe_layout,
        .vertex = .{ .module = module, .entry_point = wgpu.StringView.fromSlice(desc.vs_entry.atSlice()), .buffer_count = vb_list.len, .buffers = if (vb_list.len != 0) &wgpu_layouts else null },
        .primitive = .{ .topology = mapTopology(desc.topology), .cull_mode = mapCullMode(desc.cull_mode) },
        .depth_stencil = &depth_state,
        .fragment = &fragment,
    };

    const pipe = wgpu.wgpuDeviceCreateRenderPipeline(device, &pipe_desc) orelse {
        wgpu.wgpuPipelineLayoutRelease(pipe_layout);
        return 0;
    };
    const id = st.pipelines.insert(.{ .pipeline = pipe, .layout = pipe_layout });
    if (id == 0) {
        wgpu.wgpuRenderPipelineRelease(pipe);
        wgpu.wgpuPipelineLayoutRelease(pipe_layout);
    }
    return id;
}

fn apiDestroyPipeline(raw: ?*anyopaque, id: render_sdk.PipelineId) callconv(.c) void {
    const st: *RenderState = @ptrCast(@alignCast(raw.?));
    if (st.pipelines.remove(id)) |res| {
        wgpu.wgpuRenderPipelineRelease(res.pipeline);
        if (res.layout) |l| wgpu.wgpuPipelineLayoutRelease(l);
    }
}

fn apiSubmitDraw(raw: ?*anyopaque, item: render_sdk.DrawItem) callconv(.c) bool {
    const st: *RenderState = @ptrCast(@alignCast(raw.?));
    if (item.pipeline == 0 or item.element_count == 0) return false;
    st.draws.append(st.alloc_api.stdAllocator(), item) catch return false;
    return true;
}

fn drawLessThan(_: void, a: render_sdk.DrawItem, b: render_sdk.DrawItem) bool {
    return a.sort_key < b.sort_key;
}

fn frameStep(_: FrameQuery.View) callconv(.c) void {
    const st = active_state orelse return;
    defer st.draws.clearRetainingCapacity();

    if (!st.has_surface or st.width == 0 or st.height == 0) return;
    const surface = st.surface orelse return;
    const device = st.device orelse return;
    const queue = st.queue orelse return;
    const depth_view = st.depth_view orelse return;

    var surf_tex: wgpu.SurfaceTexture = .{};
    wgpu.wgpuSurfaceGetCurrentTexture(surface, &surf_tex);
    if (surf_tex.status != 1 and surf_tex.status != 2) {
        if (surf_tex.texture) |tex| wgpu.wgpuTextureRelease(tex);
        _ = st.configureSurface(st.width, st.height);
        return;
    }

    const tex = surf_tex.texture orelse return;
    defer wgpu.wgpuTextureRelease(tex);
    const view = wgpu.wgpuTextureCreateView(tex, null) orelse return;
    defer wgpu.wgpuTextureViewRelease(view);
    if (st.draws.items.len > 1) std.mem.sort(render_sdk.DrawItem, st.draws.items, {}, drawLessThan);
    const enc_desc: wgpu.CommandEncoderDescriptor = .{};
    const encoder = wgpu.wgpuDeviceCreateCommandEncoder(device, &enc_desc) orelse return;
    defer wgpu.wgpuCommandEncoderRelease(encoder);
    const color_att = [_]wgpu.RenderPassColorAttachment{.{
        .view = view,
        .load_op = wgpu.LOAD_OP_CLEAR,
        .store_op = wgpu.STORE_OP_STORE,
        .clear_value = .{ .r = st.clear_color.r, .g = st.clear_color.g, .b = st.clear_color.b, .a = st.clear_color.a },
    }};

    const depth_att: wgpu.RenderPassDepthStencilAttachment = .{
        .view = depth_view,
        .depth_load_op = wgpu.LOAD_OP_CLEAR,
        .depth_store_op = wgpu.STORE_OP_DISCARD,
        .depth_clear_value = 1.0,
    };

    const pass_desc: wgpu.RenderPassDescriptor = .{
        .color_attachment_count = color_att.len,
        .color_attachments = &color_att,
        .depth_stencil_attachment = &depth_att,
    };

    const pass = wgpu.wgpuCommandEncoderBeginRenderPass(encoder, &pass_desc) orelse return;
    for (st.draws.items) |item| {
        const pipe_res = st.pipelines.get(item.pipeline) orelse continue;
        wgpu.wgpuRenderPassEncoderSetPipeline(pass, pipe_res.pipeline);
        if (item.scissor.width > 0 and item.scissor.height > 0) {
            wgpu.wgpuRenderPassEncoderSetScissorRect(pass, item.scissor.x, item.scissor.y, item.scissor.width, item.scissor.height);
        } else {
            wgpu.wgpuRenderPassEncoderSetScissorRect(pass, 0, 0, st.width, st.height);
        }
        const dyn_total: usize = @min(@as(usize, item.dynamic_offset_count), render_sdk.MAX_BOUND_GROUPS);
        for (item.bind_groups, 0..) |bg_id, slot_idx| {
            if (bg_id == 0) continue;
            const bg = st.bind_groups.get(bg_id) orelse continue;
            if (slot_idx == 0 and dyn_total > 0) {
                wgpu.wgpuRenderPassEncoderSetBindGroup(pass, @intCast(slot_idx), bg, dyn_total, &item.dynamic_offsets);
            } else {
                wgpu.wgpuRenderPassEncoderSetBindGroup(pass, @intCast(slot_idx), bg, 0, null);
            }
        }
        for (item.vertex_buffers, 0..) |vb_id, slot_idx| {
            if (vb_id == 0) continue;
            const vb = st.buffers.get(vb_id) orelse continue;
            wgpu.wgpuRenderPassEncoderSetVertexBuffer(pass, @intCast(slot_idx), vb, item.vertex_offsets[slot_idx], wgpu.WHOLE_SIZE);
        }
        const instances = if (item.instance_count == 0) 1 else item.instance_count;
        if (item.index_buffer != 0) {
            const ib = st.buffers.get(item.index_buffer) orelse continue;
            wgpu.wgpuRenderPassEncoderSetIndexBuffer(pass, ib, wgpu.INDEX_FORMAT_UINT32, item.index_offset, wgpu.WHOLE_SIZE);
            wgpu.wgpuRenderPassEncoderDrawIndexed(pass, item.element_count, instances, item.first_element, 0, item.first_instance);
        } else {
            wgpu.wgpuRenderPassEncoderDraw(pass, item.element_count, instances, item.first_element, item.first_instance);
        }
    }
    wgpu.wgpuRenderPassEncoderEnd(pass);
    wgpu.wgpuRenderPassEncoderRelease(pass);
    const cmd_desc: wgpu.CommandBufferDescriptor = .{};
    const cmd = wgpu.wgpuCommandEncoderFinish(encoder, &cmd_desc) orelse return;
    defer wgpu.wgpuCommandBufferRelease(cmd);
    const cmds = [_]wgpu.CommandBuffer{cmd};
    wgpu.wgpuQueueSubmit(queue, cmds.len, &cmds);
    _ = wgpu.wgpuSurfacePresent(surface);
}

const RENDER_VTABLE: RenderApi.VTable = .{
    .attachSurface = apiAttachSurface,
    .resizeSurface = apiResizeSurface,
    .detachSurface = apiDetachSurface,
    .getViewportSize = apiGetViewportSize,
    .setClearColor = apiSetClearColor,
    .createBuffer = apiCreateBuffer,
    .writeBuffer = apiWriteBuffer,
    .destroyBuffer = apiDestroyBuffer,
    .createTexture = apiCreateTexture,
    .writeTextureLayer = apiWriteTextureLayer,
    .destroyTexture = apiDestroyTexture,
    .createSampler = apiCreateSampler,
    .destroySampler = apiDestroySampler,
    .createShaderWgsl = apiCreateShaderWgsl,
    .destroyShader = apiDestroyShader,
    .createBindGroupLayout = apiCreateBindGroupLayout,
    .destroyBindGroupLayout = apiDestroyBindGroupLayout,
    .createBindGroup = apiCreateBindGroup,
    .destroyBindGroup = apiDestroyBindGroup,
    .createPipeline = apiCreatePipeline,
    .destroyPipeline = apiDestroyPipeline,
    .submitDraw = apiSubmitDraw,
};

export fn package(info: *sdk.PackageInfo, requires: *sdk.RequiresOut, imports: *sdk.ImportsOut, exports: *sdk.ExportsOut) callconv(.c) bool {
    return Info.applyTo(info) and Requires.applyTo(requires) and Imports.applyTo(imports) and Exports.applyTo(exports);
}

export fn schedule(phases: *sdk.PhasesOut, systems: *sdk.SystemsOut) callconv(.c) bool {
    return Phases.applyTo(phases) and Systems.applyTo(systems);
}

export fn init(imp: Imports.View, exp: Exports.View) callconv(.c) bool {
    const alloc_api = imp.get("allocator", AllocatorApi);
    const gpa = alloc_api.stdAllocator();
    const res = imp.get("resources", ResourcesApi);

    const st = gpa.create(RenderState) catch return false;
    errdefer gpa.destroy(st);

    st.* = RenderState.initEmpty(alloc_api);
    if (!res.insertType(RenderContextRes, .{ .ptr = st })) return false;
    active_state = st;

    const slot = exp.entry(RenderApi);
    slot.setCtx(st);
    slot.setVTable(&RENDER_VTABLE);
    return true;
}

export fn reload(imp: Imports.View, exp: Exports.View) callconv(.c) bool {
    const slot = exp.entry(RenderApi);
    slot.setVTable(&RENDER_VTABLE);

    const st = slot.getCtx(RenderState) orelse return false;
    st.alloc_api = imp.get("allocator", AllocatorApi);
    _ = imp.get("resources", ResourcesApi).insertType(RenderContextRes, .{ .ptr = st });
    active_state = st;
    return true;
}

export fn deinit(imp: Imports.View, exp: Exports.View) callconv(.c) void {
    const gpa = imp.get("allocator", AllocatorApi).stdAllocator();
    const slot = exp.entry(RenderApi);
    if (slot.getCtx(RenderState)) |st| {
        _ = imp.get("resources", ResourcesApi).removeType(RenderContextRes);
        st.releaseGpu();
        st.draws.deinit(gpa);
        gpa.destroy(st);
        slot.setCtx(null);
    }
    active_state = null;
}
