const std = @import("std");


const Pair = struct { key: u32, val: u32 };

pub fn sortByValGreater(_: void, a: Pair, b: Pair) bool {
    return a.val > b.val;
}

pub fn sortByValLess(_: void, a: Pair, b: Pair) bool {
    return a.val < b.val;
}

pub fn part1(gpa: std.mem.Allocator, input: []const u8) !u32 {
    var reader: std.Io.Reader = .fixed(input);

    var map: std.AutoHashMap(u32, u32) = .init(gpa);
    defer map.deinit();

    while (try reader.takeDelimiter('\n')) |line| {

        const asint = try std.fmt.parseInt(u32, line, 10);
        const gop = try map.getOrPut(asint);

        if (!gop.found_existing) {
            gop.key_ptr.* = asint;
            gop.value_ptr.* = 1;
        } else {
            gop.value_ptr.* += 1;
        }

    }

    var it = map.iterator();

    var pairs: std.ArrayList(Pair) = .empty;
    defer pairs.deinit(gpa);

    try pairs.ensureTotalCapacity(gpa, map.count());
    while (it.next()) |kv| {
        pairs.appendAssumeCapacity(.{ .key = kv.key_ptr.*, .val = kv.value_ptr.*});
    }

    std.mem.sort(Pair, pairs.items, {}, sortByValGreater);

    const res = pairs.items[0].key * pairs.items[1].key * pairs.items[2].key;
    return res;
}

pub fn part2(gpa: std.mem.Allocator, input: []const u8) !u32 {
    var reader: std.Io.Reader = .fixed(input);

    var map: std.AutoHashMap(u32, u32) = .init(gpa);
    defer map.deinit();

    while (try reader.takeDelimiter('\n')) |line| {

        const asint = try std.fmt.parseInt(u32, line, 10);
        const gop = try map.getOrPut(asint);

        if (!gop.found_existing) {
            gop.key_ptr.* = asint;
            gop.value_ptr.* = 1;
        } else {
            gop.value_ptr.* += 1;
        }

    }

    var it = map.iterator();

    var pairs: std.ArrayList(Pair) = .empty;
    defer pairs.deinit(gpa);

    try pairs.ensureTotalCapacity(gpa, map.count());
    while (it.next()) |kv| {
        pairs.appendAssumeCapacity(.{ .key = kv.key_ptr.*, .val = kv.value_ptr.*});
    }

    std.mem.sort(Pair, pairs.items, {}, sortByValLess);

    const res = pairs.items[0].key * pairs.items[1].key * pairs.items[2].key;
    return res;
}
