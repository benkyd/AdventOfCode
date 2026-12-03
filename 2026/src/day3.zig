const std = @import("std");

// key is coordinate (y * width + x) (returns width which is always the same as height)
fn populateForest(gpa: std.mem.Allocator, map: *std.ArrayList(bool), input: []u8) !usize {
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

fn checkBelow(x: usize, y: usize, gap: usize, size: usize, map: *const std.ArrayList(bool)) bool {
    if (y + gap > size) return false;

    return map.items[(y + gap) * size + x];
}

fn isTopLeftOfSquares(x: usize, y: usize, size: usize, map: *const std.ArrayList(bool)) u32 {
    // We can seek to the right, if there is occupied slots, then we can search
    // down from the occupied slot and the starting slot, if the gaps are the same
    // then we have found a square, hash it's coordinates and maybe return the hash
    var hits: u32 = 0;
    for (x + 1..size) | position | {
        const box_size = position - x;
        if (map.items[y * size + position])
        {
            const bottom_left = checkBelow(x, y ,box_size, size, map);
            const bottom_right = checkBelow(position, y ,box_size, size, map);
            if (bottom_left and bottom_right) {
                hits += 1;
            }
        }
    }
    return hits;
}

fn isTopLeftOfRotatedSquares(x: usize, y: usize, size: usize, map: *const std.ArrayList(bool)) u32 {
    var hits: u32 = 0;
    for (1..x + 1) |dy| {
        for (1..size - x) |dx| {
            if (y + dy + dx >= size) break;
            if (!map.items[(y + dy) * size + (x + dx)]) continue;
            if (map.items[(y + dx) * size + (x - dy)] and map.items[(y + dx + dy) * size + (x + dx - dy)]) {
                hits += 1;
            }
        }
    }
    return hits;
}

pub fn part1(gpa: std.mem.Allocator, input: []u8) !u32 {
    var map: std.ArrayList(bool) = .empty;
    try map.ensureTotalCapacity(gpa, input.len);

    const size = try populateForest(gpa, &map, input);

    var total: u32 = 0;

    for (0..size) |x| {
        for (0..size) |y| {
            const tree: bool = map.items[y * size + x];
            if (tree) {
                const amount = isTopLeftOfSquares(x, y, size, &map);
                total += amount;
            }
        }
    }

    return total;
}

pub fn part2_slow(gpa: std.mem.Allocator, input: []u8) !u32 {
    var map: std.ArrayList(bool) = .empty;
    try map.ensureTotalCapacity(gpa, input.len);

    const size = try populateForest(gpa, &map, input);

    var total: u32 = 0;

    for (0..size) |x| {
        for (0..size) |y| {
            const tree: bool = map.items[y * size + x];
            if (tree) {
                total += isTopLeftOfSquares(x, y, size, &map);
                total += isTopLeftOfRotatedSquares(x, y, size, &map);
            }
        }
    }

    return total;
}
