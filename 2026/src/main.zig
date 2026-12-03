const std = @import("std");

const days = .{
    @import("day1.zig"),
    @import("day2.zig"),
    @import("day3.zig"),
    @import("day4.zig"),
    @import("day5.zig"),
    @import("day6.zig"),
    @import("day7.zig"),
    @import("day8.zig"),
    @import("day9.zig"),
    @import("day10.zig"),
    @import("day11.zig"),
    @import("day12.zig"),
};

const bench_samples = 100;
const bench_batch = 1_000;

const slow_bench_samples = 1_000;
const slow_bench_batch = 1;

const usage_text = "usage: zig build run [-Ddebug] -- [--bench] [--slow] [--day N]\n";

extern "c" fn setpriority(which: c_int, who: c_uint, prio: c_int) c_int;

const Options = struct {
    // Only run this day; null runs all.
    day: ?usize = null,
    bench: bool = false,
    // Treat every part as slow.
    slow: bool = false,
};

// Running mean and standard deviation of the per-run time in nanoseconds.
const Stats = struct {
    count: f64 = 0,
    mean: f64 = 0,
    m2: f64 = 0,

    fn add(self: *Stats, x: f64) void {
        self.count += 1;
        const delta = x - self.mean;
        self.mean += delta / self.count;
        self.m2 += delta * (x - self.mean);
    }

    fn stdDev(self: Stats) f64 {
        return @sqrt(self.m2 / (self.count - 1));
    }
};

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const gpa = init.gpa;

    const options = parseArgs(init.minimal.args);
    if (options.bench) {
        if (setpriority(0, 0, -20) != 0) {
            std.debug.print("Could not set nice -20 (try sudo), continuing at default priority\n", .{});
        }
    }

    inline for (days, 1..) |solution, n| {
        if (options.day == null or options.day.? == n) {
            const input = try std.Io.Dir.cwd().readFileAlloc(io, std.fmt.comptimePrint("{d}.txt", .{n}), gpa, .unlimited);
            defer gpa.free(input);

            std.debug.print("Day {d}\n", .{n});
            if (@hasDecl(solution, "part1")) try runPart(io, gpa, "Part 1", solution.part1, input, options, false);
            if (@hasDecl(solution, "part1_slow")) try runPart(io, gpa, "Part 1", solution.part1_slow, input, options, true);
            if (@hasDecl(solution, "part2")) try runPart(io, gpa, "Part 2", solution.part2, input, options, false);
            if (@hasDecl(solution, "part2_slow")) try runPart(io, gpa, "Part 2", solution.part2_slow, input, options, true);
        }
    }
}

fn parseArgs(process_args: std.process.Args) Options {
    var options: Options = .{};
    var args = process_args.iterate();
    _ = args.skip();
    while (args.next()) |arg| {
        if (std.mem.eql(u8, arg, "--bench")) {
            options.bench = true;
        } else if (std.mem.eql(u8, arg, "--slow")) {
            options.slow = true;
        } else if (std.mem.eql(u8, arg, "--day")) {
            const day = std.fmt.parseInt(usize, args.next() orelse "", 10) catch usage();
            if (day < 1 or day > days.len) usage();
            options.day = day;
        } else usage();
    }
    return options;
}

// Solves once and prints the answer and time; benchmarks too with --bench.
// Slow parts benchmark fewer runs and print ms (us) instead of us (ns).
fn runPart(
    io: std.Io,
    gpa: std.mem.Allocator,
    comptime label: []const u8,
    comptime solve: anytype,
    original_input: []const u8,
    options: Options,
    is_slow: bool,
) !void {
    const slow = is_slow or options.slow;

    const work = try gpa.dupe(u8, original_input);
    defer gpa.free(work);

    const start = std.Io.Timestamp.now(io, .awake);
    const answer = try solve(gpa, work);
    const took_ns = nanos(start.untilNow(io, .awake));

    if (!options.bench) {
        if (slow) {
            std.debug.print("{s}: {d} took {d:.3}ms\n", .{ label, answer, took_ns / std.time.ns_per_ms });
        } else {
            std.debug.print("{s}: {d} took {d:.3}us\n", .{ label, answer, took_ns / std.time.ns_per_us });
        }
        return;
    }

    const samples: usize = if (slow) slow_bench_samples else bench_samples;
    const batch: usize = if (slow) slow_bench_batch else bench_batch;

    const stats = try benchmark(io, gpa, solve, original_input, samples, batch);
    const mean = stats.mean;
    const std_dev = stats.stdDev();

    if (slow) {
        std.debug.print("{s}: {d} took {d:.3}ms ({d:.1}us) ± {d:.3}ms ({d:.1}us)\n", .{
            label,
            answer,
            mean / std.time.ns_per_ms,
            mean / std.time.ns_per_us,
            std_dev / std.time.ns_per_ms,
            std_dev / std.time.ns_per_us,
        });
    } else {
        std.debug.print("{s}: {d} took {d:.3}us ({d:.1}ns) ± {d:.3}us ({d:.1}ns)\n", .{
            label,
            answer,
            mean / std.time.ns_per_us,
            mean,
            std_dev / std.time.ns_per_us,
            std_dev,
        });
    }
}

fn benchmark(
    io: std.Io,
    gpa: std.mem.Allocator,
    comptime solve: anytype,
    original_input: []const u8,
    samples: usize,
    batch: usize,
) !Stats {
    const len = original_input.len;
    const copies = try gpa.alloc(u8, len * batch);
    defer gpa.free(copies);

    var stats: Stats = .{};
    for (0..samples) |_| {
        for (0..batch) |i| @memcpy(copies[i * len ..][0..len], original_input);

        const start = std.Io.Timestamp.now(io, .awake);
        for (0..batch) |i| {
            const input = copies[i * len ..][0..len];
            std.mem.doNotOptimizeAway(input);
            std.mem.doNotOptimizeAway(try solve(gpa, input));
        }
        stats.add(nanos(start.untilNow(io, .awake)) / @as(f64, @floatFromInt(batch)));
    }
    return stats;
}

fn nanos(d: std.Io.Duration) f64 {
    return @floatFromInt(d.toNanoseconds());
}

fn usage() noreturn {
    std.debug.print(usage_text, .{});
    std.process.exit(1);
}
