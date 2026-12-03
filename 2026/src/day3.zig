const std = @import("std");

pub fn populateForest(map: *std.AutoHashMap(u32, u32), input: []u8) void {
    _ = map;
    _ = input;
}

pub fn part1(gpa: std.mem.Allocator, input: []u8) !u32 {
    var map: std.AutoHashMap(u32,u32) = .init(gpa);

    populateForest(&map, input);

    var reader: std.Io.Reader = .fixed(input);
    const line = try reader.takeDelimiter('\n');

    for (line.?) | char | {
        std.debug.print("{any}\n", .{char});
    }


    return 0;
}

pub fn part2(gpa: std.mem.Allocator, input: []u8) !u32 {
    _ = gpa;
    _ = input;
    return 0;
}
