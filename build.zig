const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const core_dep = b.dependency("driver_core", .{
        .target = target,
        .optimize = optimize,
    });
    const sdk_mod = core_dep.module("sdk");

    // Публичный C-ABI контракт рендера для потребителей (`driver_render.module("sdk")`).
    const render_sdk_mod = b.addModule("sdk", .{
        .root_source_file = b.path("package/sdk/root.zig"),
        .target = target,
        .optimize = optimize,
    });
    render_sdk_mod.addImport("sdk", sdk_mod);

    // Динамическая библиотека пакета (`render.dll`).
    const render_mod = b.createModule(.{
        .root_source_file = b.path("package/main.zig"),
        .target = target,
        .optimize = optimize,
    });
    render_mod.addImport("sdk", sdk_mod);
    render_mod.addImport("render_sdk", render_sdk_mod);
    render_mod.addObjectFile(b.path("package/deps/lib/wgpu_native.dll.lib"));

    const render_lib = b.addLibrary(.{
        .name = "render",
        .linkage = .dynamic,
        .root_module = render_mod,
    });
    b.installArtifact(render_lib);
    b.installBinFile("package/deps/lib/wgpu_native.dll", "wgpu_native.dll");

    const test_step = b.step("test", "Run render SDK tests");
    const sdk_tests = b.addTest(.{ .root_module = render_sdk_mod });
    test_step.dependOn(&b.addRunArtifact(sdk_tests).step);
}
