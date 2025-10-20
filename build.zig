const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const dynamic = b.option(bool, "dynamic", "Build dynamic library") orelse false;
    const strip = b.option(bool, "strip", "Omit debug information");
    const pic = b.option(bool, "pie", "Produce Position Independent Code");

    const xmlc_upstream = b.dependency("xmlc_upstream", .{});

    const xmlc = b.addLibrary(.{
        .name = "xml",
        .root_module = b.createModule(.{
            .target = target,
            .optimize = optimize,
            .link_libc = true,
            .pic = pic,
            .strip = strip,
        }),
        .linkage = if (dynamic) .dynamic else .static,
    });
    xmlc.root_module.addCSourceFile(.{ .file = xmlc_upstream.path("src/xml.c") });
    xmlc.installHeader(xmlc_upstream.path("src/xml.h"), "xml.h");

    b.installArtifact(xmlc);

    // ----

    const xml_mod = b.addModule("xml", .{
        .root_source_file = b.path("lib.zig"),
        .target = target,
        .optimize = optimize,
    });
    xml_mod.linkLibrary(xmlc);
}
