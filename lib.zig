const std = @import("std");
const xml = @import("xml.zig");

const assert = std.debug.assert;

const Self = @This();
document: *const xml.xml_document,

pub const xml_string = xml.xml_string;
pub const xml_node = xml.xml_node;

fn getNativeString(allocator: std.mem.Allocator, string: [*c]const u8) ![]const u8 {
    const len = std.mem.len(string);
    const str = try allocator.alloc(u8, len);
    @memcpy(str, string[0..len]);
    std.heap.c_allocator.free(string[0..len]);
    return str;
}

///Get node attributes iterator
pub fn attributes(node: *const xml_node) AttributesIterator() {
    return .{
        .node = node,
        .len = node_attributes(node),
    };
}
fn AttributesIterator() type {
    return struct {
        const SelfIttr = @This();
        node: *const xml_node,
        len: usize,
        idx: usize = 0,

        pub fn next(self: *SelfIttr) ?.{ *const xml_string, ?*const xml_string } {
            if (self.idx < self.len) {
                const name = node_attribute_name(self.node, self.idx);
                const value = node_attribute_content(self.node, self.idx);
                self.idx += 1;
                if (name == null) return null;
                return .{ name.?, value };
            }
            return null;
        }
        pub fn reset(self: *SelfIttr) void {
            self.idx = 0;
        }
    };
}

///Get child node iterator
pub fn children(node: *const xml_node) ChildrenIterator() {
    return .{
        .parent = node,
        .len = node_children(node),
    };
}
fn ChildrenIterator() type {
    return struct {
        const SelfIttr = @This();
        parent: *const xml_node,
        len: usize,
        idx: usize = 0,

        pub fn next(self: *SelfIttr) ?*const xml_node {
            if (self.idx < self.len) {
                const child = node_child(self.parent, self.idx);
                self.idx += 1;
                return child;
            }
            return null;
        }
        pub fn reset(self: *SelfIttr) void {
            self.idx = 0;
        }
    };
}

///Tries to parse the XML fragment in buffer
pub fn parse_document(buffer: []const u8) !Self {
    const document = xml.xml_parse_document(buffer.ptr, buffer.len);
    if (document == null) {
        return error.ParseError;
    }
    return .{ .document = document.? };
}

// pub fn open_document(source: std.fs.File) !Self {
//     _ = source;
//     // xml.xml_open_document(source: ?*opaque {})
//     return error.NotImplemented;
// }

pub fn deinit(self: *Self) void {
    xml.xml_document_free(self.document, false);
    self.* = undefined;
}

///Return xml_node representing the document root
pub fn document_root(self: Self) *const xml_node {
    const node = xml.xml_document_root(self.document);
    assert(node != null);
    return node.?;
}

///Return the xml_node's tag name
pub fn node_name(node: *const xml_node) *const xml_string {
    const name = xml.xml_node_name(node);
    assert(name != null);
    return name.?;
}

///Return the xml_node's string content (if available, otherwise error)
pub fn node_content(node: *const xml_node) ?*const xml_string {
    const value = xml.xml_node_content(node);
    return value;
}

///Return number of child nodes
pub fn node_children(node: *const xml_node) usize {
    return xml.xml_node_children(node);
}

///Return the n-th child or null if out of range
pub fn node_child(node: *const xml_node, child: usize) ?*const xml_node {
    const childNode = xml.xml_node_child(node, child);
    return childNode;
}

///Return number of attribute nodes
pub fn node_attributes(node: *const xml_node) usize {
    return xml.xml_node_attributes(node);
}

///Returns the n-th attribute name or null if out of range
pub fn node_attribute_name(node: *const xml_node, attribute: usize) ?*const xml_string {
    const attr = xml.xml_node_attribute_name(node, attribute);
    return attr;
}

///Returns the n-th attribute content or null if out of range
pub fn node_attribute_content(node: *const xml_node, attribute: usize) ?*const xml_string {
    const value = xml.xml_node_attribute_content(node, attribute);
    return value;
}

///Returns the node described by the path or 0 if child cannot be found
///
///Each element on the way must be unique
pub fn easy_child(node: *const xml_node, childNodes: []const [:0]const u8) !*const xml_node {
    const childNode = @call(
        .auto,
        xml.xml_easy_child,
        .{
            node,
            childNodes.ptr,
            null,
        },
    );
    // TODO:
    if (childNode == null) {
        return error.ChildNotFound;
    }
    return childNode;
}

///Returns copy of node name
pub fn easy_name(allocator: std.mem.Allocator, node: *const xml_node) ![]const u8 {
    const name = xml.xml_easy_name(node);
    return getNativeString(allocator, name);
}

///Returns the node content
pub fn easy_content(allocator: std.mem.Allocator, node: *const xml_node) ![]const u8 {
    const value = xml.xml_easy_content(node);
    return getNativeString(allocator, value);
}

///Returns length of the string
pub fn string_length(string: ?*const xml_string) usize {
    return xml.xml_string_length(string);
}

///Returns a native string given the string object
pub fn string_copyAlloc(allocator: std.mem.Allocator, string: ?*const xml.xml_string) ![]const u8 {
    const length = string_length(string);
    const str = try allocator.alloc(u8, length);
    string_copy(string, str);
    return str;
}

///Copies the string into the supplied buffer
///
///Will write at most length bytes, even if the string is longer
pub fn string_copy(string: ?*const xml.xml_string, buffer: []u8) void {
    xml.xml_string_copy(string, buffer.ptr, buffer.len);
}
