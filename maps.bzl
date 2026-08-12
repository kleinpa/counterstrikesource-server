"""Flattens the maps repository's checkout into a root-relative tree for image_layer and mapcycle_file.

counterstrikesource-maps groups files by map (e.g. `aim_deagle7k/maps/aim_deagle7k.bsp`,
`aim_deagle7k/LICENSE`), one directory per map. Its own build.sh drops each map's
README.md/LICENSE and merges the rest flat into a single tree -- `maps/`, `materials/`,
`sound/`, etc. all at the root. maps_files() reproduces that merge with zero-copy symlinks.
"""

load("@bazel_skylib//lib:paths.bzl", "paths")

_EXCLUDED_FILENAMES = ["README.md", "LICENSE"]

def _maps_files_impl(ctx):
    staged_files = []
    seen = {}
    for f in ctx.files.srcs:
        # short_path for a file in an external repo is "../<repo>/<map dir>/<rest>";
        # the map dir groups files by map but is not part of the game's directory
        # layout, so it is dropped along with the leading "../<repo>/".
        rest = f.short_path.split("/")[3:]
        if len(rest) < 2 or rest[-1] in _EXCLUDED_FILENAMES:
            continue
        rel = paths.join(*rest)
        if rel in seen:
            continue
        seen[rel] = True
        staged = ctx.actions.declare_file(rel)
        ctx.actions.symlink(output = staged, target_file = f)
        staged_files.append(staged)
    return [DefaultInfo(files = depset(staged_files))]

maps_files = rule(
    implementation = _maps_files_impl,
    doc = "Flattens a counterstrikesource-maps checkout into a single tree, one symlink per file.",
    attrs = {
        "srcs": attr.label_list(
            allow_files = True,
            mandatory = True,
            doc = "Files from a counterstrikesource-maps checkout, one directory per map.",
        ),
    },
)
