const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const debug = b.option(bool, "debug", "Build with safety checks instead of ReleaseFast") orelse false;
    const optimize: std.builtin.Optimize = if (debug) .debug else .fast;

    const exe = b.addExecutable(.{
        .name = "_2026",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
        }),
    });
    b.installArtifact(exe);

    const run_cmd = b.addRunArtifact(exe);
    run_cmd.setCwd(b.path("."));
    run_cmd.addPassthruArgs();
    b.step("run", "zig build run [-Ddebug] -- [--bench] [--slow] [--day N]").dependOn(&run_cmd.step);
}
