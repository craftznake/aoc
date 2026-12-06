const std = @import("std");
const Io = std.Io;

const Entry = struct {
    key: []const u8,
    count: usize,
};

fn productTopThreeHighest(entries: []Entry) !i128 {
    std.mem.sort(Entry, entries, {}, struct {
        fn less(_: void, a: Entry, b: Entry) bool {
            return a.count > b.count;
        }
    }.less);
    return productFirstThree(entries);
}

fn productTopThreeLowest(entries: []Entry) !i128 {
    std.mem.sort(Entry, entries, {}, struct {
        fn less(_: void, a: Entry, b: Entry) bool {
            return a.count < b.count;
        }
    }.less);
    return productFirstThree(entries);
}

fn productFirstThree(entries: []const Entry) !i128 {
    const n = @min(3, entries.len);
    var product: i128 = 1;
    for (entries[0..n]) |entry| {
        const value = try std.fmt.parseInt(i128, entry.key, 10);
        product *= value;
    }
    return product;
}

pub fn main(init: std.process.Init) !void {
    const arena: std.mem.Allocator = init.arena.allocator();
    const io = init.io;

    var args = try init.minimal.args.iterateAllocator(arena);
    _ = args.skip();
    const input_path = args.next() orelse "input.txt";

    var map = std.StringHashMap(usize).init(arena);
    defer map.deinit();

    // read the file and parse numbers into a dynamic array
    const file_content = try Io.Dir.cwd().readFileAlloc(io, input_path, arena, .limited(1024 * 1024));
    defer arena.free(file_content);

    var lines: std.ArrayList([]const u8) = .empty;
    defer lines.deinit(arena);

    // Tokenize by newlines
    var tokens = std.mem.tokenizeScalar(u8, file_content, '\n');
    while (tokens.next()) |raw_line| {
        const line = std.mem.trim(u8, raw_line, " \r\t");
        if (line.len > 0) {
            try lines.append(arena, line);
        }
    }

    for (lines.items) |line| {
        const count = map.get(line) orelse 0;
        try map.put(line, count + 1);
    }

    var entries: std.ArrayList(Entry) = .empty;
    var it = map.iterator();
    while (it.next()) |kv| {
        try entries.append(arena, .{
            .count = kv.value_ptr.*,
            .key = kv.key_ptr.*,
        });
    }

    const highest_product = try productTopThreeHighest(entries.items);
    std.debug.print("Part 1: {d}\n", .{highest_product});

    const lowest_product = try productTopThreeLowest(entries.items);
    std.debug.print("Part 2: {d}\n", .{lowest_product});
}
