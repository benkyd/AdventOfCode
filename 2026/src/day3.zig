const std = @import("std");

// key is coordinate (y * width + x) (returns width which is always the same as height)
pub fn populateForest(gpa: std.mem.Allocator, map: *std.ArrayList(bool), input: []u8) !usize {
    var reader: std.Io.Reader = .fixed(input);
    var size: usize = 0;

    var y: u32 = 0;
    while (try reader.takeDelimiter('\n')) |line| : (y += 1) {
        size = @intCast(line.len);
        for (line) |char| {
            try map.*.append(gpa, char & 1 != 0);
        }
    }

    return size;
}

pub fn isTopLeftOfSquare(x: usize, y: usize, map: *const std.ArrayList(bool)) ?u32 {
    // We can seek to the right, if there is occupied slots, then we can search
    // down from the occupied slot and the starting slot, if the gaps are the same
    // then we have found a square, hash it's coordinates and maybe return the hash


}

pub fn part1(gpa: std.mem.Allocator, input: []u8) !u32 {
    var map: std.ArrayList(bool) = .empty;
    try map.ensureTotalCapacity(gpa, input.len);

    const size = try populateForest(gpa, &map, input);

    // hash = all 4 corners +
    var seen_hashes: std.ArrayList(u32) = .empty;

    for (0..size) |x| {
        for (0..size) |y| {
            const tree: bool = map.items[y * size + x];
            if (tree) {
                const hash = isTopLeftOfSquare(x, y, &map) orelse continue;
                if (std.mem.containsAtLeastScalar(u32, seen_hashes.items, 1, hash)) {
                    continue;
                }
                try seen_hashes.append(gpa, hash);
            }
        }
    }

    return 0;
}

pub fn part2(gpa: std.mem.Allocator, input: []u8) !u32 {
    _ = gpa;
    _ = input;
    return 0;
}
