"""Builds the server's mapcycle from the maps that are actually installed."""

# Valve's test maps ship with the game but are not playable levels.
_EXCLUDED_MAPS = {
    "test_hardware": True,
    "test_speakers": True,
}

def _mapcycle_file(ctx):
    # Maps are shipped twice: `foo.bsp` for the server to load and `foo.bsp.bz2`
    # for clients to pull over sv_downloadurl. Checking `.bsp` keeps the
    # compressed copy from producing a second, identical entry, and matching the
    # parent segment `maps` avoids false positives such as `textmaps/`.
    maps = {}
    for f in ctx.files.srcs:
        path = f.short_path
        if not path.endswith(".bsp"):
            continue
        parts = path.split("/")
        if len(parts) >= 2 and parts[-2] == "maps":
            name = parts[-1][:-4]
            if name and name not in _EXCLUDED_MAPS:
                maps[name] = True

    if not maps:
        fail("No maps/*.bsp entries found in srcs of {}".format(ctx.label))

    output_file = ctx.actions.declare_file("{}.txt".format(ctx.label.name))
    ctx.actions.write(output_file, "\n".join(sorted(maps)) + "\n")
    return [DefaultInfo(files = depset([output_file]))]

mapcycle_file = rule(
    implementation = _mapcycle_file,
    doc = "Writes a mapcycle.txt naming every map found under maps/ in `srcs`.",
    attrs = {
        "srcs": attr.label_list(
            allow_files = True,
            mandatory = True,
            doc = "File targets to scan for `maps/*.bsp` entries.",
        ),
    },
)
