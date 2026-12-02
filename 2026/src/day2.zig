const std = @import("std");

const costs: [6]u8 = .{'r', 'o', 'y', 'g', 'b', 'v'};

const Robot = struct {
    current_position: u32,
    last_waypoint: u8,
};

fn indexFromPos(p: u8) u8 {
    var i: u8 = 0;
    while (i < 6) : (i += 1) {
        if (costs[i] == p) {
            return i;
        }
    }

    return 0;
}

fn calculateCost(p1: u8, p2: u8) u8 {
    const index1 = indexFromPos(p1);
    const index2 = indexFromPos(p2);

    std.debug.print("{} {}\n", .{index1, index2});

    if (index2 > index1) {
        return index1 - index2;
    }
    // we are going to loop around
    if (index2 < index1) {
        return (index1 + 6) - index2;
    }
    if (index1 == index2) {
        return 5;
    }
    return 0;
}

pub fn part1 (gpa: std.mem.Allocator, input: []const u8) !u32 {
    var reader: std.Io.Reader = .fixed(input);
    _ = gpa;

    var robot: Robot = .{
        .current_position = 0,
        .last_waypoint = 'r'
    };

    while (reader.takeByte()) |byte| {

        robot.current_position += calculateCost(robot.last_waypoint, byte);
        robot.last_waypoint = byte;

    } else |err| switch (err) {
        error.EndOfStream => {},
        else => return err,
    }

    return robot.current_position;
}

pub fn part2(gpa: std.mem.Allocator, input: []const u8) !u32 {
    _ = gpa;
    _ = input;
    return 0;
}
