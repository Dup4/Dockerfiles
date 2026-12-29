#!/bin/sh
set -eu

# Export the packaged platform binaries to a directory that can be mounted
# from the host (or served by the application's /binaries endpoint).
binaries_dir="${XCPC_TOOLS_BINARIES_DIR:-/app/binaries}"
mkdir -p "$binaries_dir"

for source in /app/xcpc-tools-linux /app/xcpc-tools-macos /app/xcpc-tools-win.exe; do
    [ -f "$source" ] || continue
    name="${source##*/}"
    target="${binaries_dir}/${name}"
    if [ -f "$target" ]; then
        source_sum="$(sha256sum "$source" | cut -d ' ' -f 1)"
        target_sum="$(sha256sum "$target" | cut -d ' ' -f 1)"
        if [ "$source_sum" = "$target_sum" ]; then
            continue
        fi
    fi
    tmp="${binaries_dir}/.${name}.tmp.$$"
    if ! cp "$source" "$tmp"; then
        rm -f "$tmp"
        exit 1
    fi
    mv -f "$tmp" "$target"
done

exec /app/xcpc-tools-linux "$@"
