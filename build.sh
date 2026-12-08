#!/usr/bin/env bash
# Usage:
#   ./build.sh          compile schemas (needed when running from this folder)
#   ./build.sh pack     build the zip for extensions.gnome.org and GitHub releases
set -euo pipefail
cd "$(dirname "$0")"
UUID="glass-windows@himuraw"

case "${1:-schemas}" in
schemas)
    glib-compile-schemas --strict schemas
    ;;
pack)
    # The same zip either way; without GNOME's tools (in CI) it is put together by hand.
    sources=(metadata.json stylesheet.css LICENSE themes schemas/*.gschema.xml)
    for js in *.js; do [[ "$js" == eslint.config.js ]] || sources+=("$js"); done
    if command -v gnome-extensions >/dev/null; then
        extra=()
        for f in "${sources[@]}"; do
            case "$f" in
            metadata.json|stylesheet.css|extension.js|schemas/*) ;;
            *) extra+=("--extra-source=$f") ;;
            esac
        done
        gnome-extensions pack --force --schema=schemas/org.gnome.shell.extensions.glass-windows.gschema.xml "${extra[@]}" .
    else
        rm -f "$UUID.shell-extension.zip"
        zip -qr "$UUID.shell-extension.zip" "${sources[@]}"
    fi
    ;;
esac
