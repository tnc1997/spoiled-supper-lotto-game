#!/usr/bin/env bash
#
# Renders the app icon (app/assets/icon/icon.svg) to the web app's favicon
# and PWA icons in app/web.
#
# The icon's background is full bleed and its content sits within the
# maskable safe zone, so the regular and maskable icons are the same image.
#
# Usage:
#   ./tools/generate-icons.sh

set -euo pipefail

if ! command -v magick >/dev/null 2>&1; then
    echo "Could not find 'magick' on PATH. Install ImageMagick or open a new terminal so PATH picks it up." >&2
    exit 1
fi

tools_dir=$(dirname "$0")
source_path="$tools_dir/../app/assets/icon/icon.svg"
web_dir="$tools_dir/../app/web"

render() {
    local size=$1
    local output_path=$2

    magick -background none -density 384 "MSVG:$source_path" -resize "${size}x${size}" -depth 8 -define png:exclude-chunks=date,time "$output_path"
    echo "$source_path -> $output_path"
}

render 16 "$web_dir/favicon.png"
render 192 "$web_dir/icons/Icon-192.png"
render 512 "$web_dir/icons/Icon-512.png"
render 192 "$web_dir/icons/Icon-maskable-192.png"
render 512 "$web_dir/icons/Icon-maskable-512.png"
