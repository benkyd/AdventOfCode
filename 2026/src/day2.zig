const std = @import("std");

fn indexFromPos(p: u8) u8 {
    return switch (p) {
        'r' => 0,
        'o' => 1,
        'y' => 2,
        'g' => 3,
        'b' => 4,
        'v' => 5,
        else => unreachable,
    };
}

fn calculateCost(p1: u8, p2: u8) u8 {
    const index1 = indexFromPos(p1);
    const index2 = indexFromPos(p2);

    if (index1 == index2) return 6;

    return (index2 + 6 - index1) % 6;
}

pub fn part1 (gpa: std.mem.Allocator, input: []const u8) !u32 {
    _ = gpa;

    const trimmed = std.mem.trimEnd(u8, input, "\n");

    var total: u32 = 0;
    var last: u8 = 'r';

    for (trimmed) |byte| {
        total += calculateCost(last, byte);
        last = byte;
    }

    return total;
}

pub fn costSort(_: void, a: u8, b: u8) bool {
    const cost_a = indexFromPos(a);
    const cost_b = indexFromPos(b);

    if (cost_a > cost_b) return true;
    return false;
}

pub fn part2(gpa: std.mem.Allocator, input: []const u8) !usize {
    _ = gpa;
    return 6 * input.len - 5;
}
