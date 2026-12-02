const std = @import("std");

const days = .{
    @import("day1.zig"),
    @import("day2.zig"),
};

const bench_runs = 10_000;

/// Usage: `[--bench] [--day N]`
pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const gpa = init.gpa;

    var day: ?usize = null;
    var bench = false;

    var args = init.minimal.args.iterate();
    _ = args.skip();
    while (args.next()) |arg| {
        if (std.mem.eql(u8, arg, "--bench")) {
            bench = true;
        } else if (std.mem.eql(u8, arg, "--day")) {
            day = std.fmt.parseInt(usize, args.next() orelse "", 10) catch usage();
        } else usage();
    }
    if (day) |d| if (d < 1 or d > days.len) usage();

    inline for (days, 1..) |solution, n| {
        if (day == null or day.? == n) {
            const input = try std.Io.Dir.cwd().readFileAlloc(io, std.fmt.comptimePrint("{d}.txt", .{n}), gpa, .unlimited);
            defer gpa.free(input);

            std.debug.print("Day {d}\n", .{n});
            if (@hasDecl(solution, "part1")) try runPart(io, gpa, "Part 1", solution.part1, input, bench);
            if (@hasDecl(solution, "part2")) try runPart(io, gpa, "Part 2", solution.part2, input, bench);
        }
    }
}

fn runPart(
    io: std.Io,
    gpa: std.mem.Allocator,
    comptime label: []const u8,
    comptime solve: anytype,
    input: []const u8,
    bench: bool,
) !void {
    const start = std.Io.Timestamp.now(io, .awake);
    const answer = try solve(gpa, input);
    const took = micros(start.untilNow(io, .awake));

    if (!bench) {
        std.debug.print("{s}: {d} took {d:.3}us\n", .{ label, answer, took });
        return;
    }

    var sum: f64 = 0;
    var sum_sq: f64 = 0;
    var min: f64 = std.math.inf(f64);
    for (0..bench_runs) |_| {
        std.mem.doNotOptimizeAway(input);
        const t0 = std.Io.Timestamp.now(io, .awake);
        std.mem.doNotOptimizeAway(try solve(gpa, input));
        const us = micros(t0.untilNow(io, .awake));
        sum += us;
        sum_sq += us * us;
        min = @min(min, us);
    }
    const mean = sum / bench_runs;
    const std_dev = @sqrt((sum_sq - sum * mean) / (bench_runs - 1));

    std.debug.print("{s}: {d} took {d:.3}us ({d:.3}ns) ± {d:.3}us ({} runs)\n", .{ label, answer, mean, mean*100, std_dev, bench_runs });
}

/// Converts a duration to fractional microseconds.
fn micros(d: std.Io.Duration) f64 {
    return @as(f64, @floatFromInt(d.toNanoseconds())) / std.time.ns_per_us;
}

/// Prints usage and exits with status 1.
fn usage() noreturn {
    std.debug.print("usage: zig build run [-Ddebug] -- [--bench] [--day N]\n", .{});
    std.process.exit(1);
}
