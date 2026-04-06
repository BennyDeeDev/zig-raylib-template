const std = @import("std");
const rl = @import("raylib");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    if (target.query.os_tag == .emscripten) {
        buildWeb(b, target, optimize);
    } else {
        buildNative(b, target, optimize);
    }
}

fn buildNative(b: *std.Build, target: std.Build.ResolvedTarget, optimize: std.builtin.OptimizeMode) void {
    const linux_display_backend = b.option(
        rl.LinuxDisplayBackend,
        "linux_display_backend",
        "Linux display backend (default: Wayland)",
    ) orelse .Wayland;

    const raylib_dep = b.dependency("raylib", .{
        .target = target,
        .optimize = optimize,
        .linux_display_backend = linux_display_backend,
    });

    const exe = b.addExecutable(.{
        .name = "zig-raylib-template",
        .use_llvm = true,
        .root_module = b.createModule(.{
            .root_source_file = b.path("main.zig"),
            .target = target,
            .optimize = optimize,
        }),
    });

    exe.root_module.linkLibrary(raylib_dep.artifact("raylib"));

    b.installArtifact(exe);

    const run_cmd = b.addRunArtifact(exe);
    run_cmd.step.dependOn(b.getInstallStep());

    const run_step = b.step("run", "Run");
    run_step.dependOn(&run_cmd.step);
}

fn buildWeb(b: *std.Build, target: std.Build.ResolvedTarget, optimize: std.builtin.OptimizeMode) void {
    const raylib_dep = b.dependency("raylib", .{
        .target = target,
        .optimize = optimize,
    });

    const wasm = b.addLibrary(.{
        .name = "zig-raylib-template",
        .linkage = .static,
        .use_llvm = true,
        .root_module = b.createModule(.{
            .root_source_file = b.path("main.zig"),
            .target = target,
            .optimize = optimize,
        }),
    });
    wasm.root_module.linkLibrary(raylib_dep.artifact("raylib"));

    const install_dir: std.Build.InstallDir = .{ .custom = "web" };
    const emcc_flags = rl.emsdk.emccDefaultFlags(b.allocator, .{ .optimize = optimize });
    const emcc_settings = rl.emsdk.emccDefaultSettings(b.allocator, .{ .optimize = optimize });

    const emcc_step = rl.emsdk.emccStep(b, raylib_dep.artifact("raylib"), wasm, .{
        .optimize = optimize,
        .flags = emcc_flags,
        .settings = emcc_settings,
        .shell_file_path = rl.emsdk.shell(b),
        .install_dir = install_dir,
    });

    b.getInstallStep().dependOn(emcc_step);

    const html_filename = std.fmt.allocPrint(b.allocator, "{s}.html", .{wasm.name}) catch unreachable;
    const emrun_step = rl.emsdk.emrunStep(b, b.getInstallPath(install_dir, html_filename), &.{});
    emrun_step.dependOn(emcc_step);

    const run_step = b.step("run", "Run in browser");
    run_step.dependOn(emrun_step);
}
