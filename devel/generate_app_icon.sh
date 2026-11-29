#!/bin/bash

set -eu

REPO_ROOT="$(git rev-parse --show-toplevel)"
SVG_PATH="$REPO_ROOT/AppIcon.svg"
ICONSET_PATH="$REPO_ROOT/AppIcon.iconset"

render_icon() {
	local dimension="$1"
	local output_path="$2"
	magick -background none "MSVG:$SVG_PATH" -resize "${dimension}x${dimension}" -depth 8 "$output_path"
}

render_icon 1024 "$REPO_ROOT/icon.png"
render_icon 16 "$ICONSET_PATH/icon_16x16.png"
render_icon 32 "$ICONSET_PATH/icon_16x16@2x.png"
render_icon 32 "$ICONSET_PATH/icon_32x32.png"
render_icon 64 "$ICONSET_PATH/icon_32x32@2x.png"
render_icon 128 "$ICONSET_PATH/icon_128x128.png"
render_icon 256 "$ICONSET_PATH/icon_128x128@2x.png"
render_icon 256 "$ICONSET_PATH/icon_256x256.png"
render_icon 512 "$ICONSET_PATH/icon_256x256@2x.png"
render_icon 512 "$ICONSET_PATH/icon_512x512.png"
render_icon 1024 "$ICONSET_PATH/icon_512x512@2x.png"

iconutil -c icns "$ICONSET_PATH" -o "$REPO_ROOT/AppIcon.icns"
