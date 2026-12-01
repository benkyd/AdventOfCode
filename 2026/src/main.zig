const std = @import("std");

pub fn main() void {
    var s: str = "Hello, world";
    std.debug.print(s);
}

// const std = @import("std");
//
// pub fn main() !void {
//     const allocator = std.heap.page_allocator;
//
//     const file = try std.fs.cwd().openFile("1.txt", .{});
//     defer file.close();
//
//     var buffered = std.io.bufferedReader(file.reader());
//     const reader = buffered.reader();
//
//     var line_buf: [1024]u8 = undefined;
//
//     while (try reader.readUntilDelimiterOrEof(&line_buf, '\n')) |line| {
//         std.debug.print("{s}\n", .{line});
//     }
// }
