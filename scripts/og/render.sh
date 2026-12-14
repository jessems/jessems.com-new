#!/usr/bin/env bash
# Render an OG image template (1200x630 HTML) to PNG with headless Chromium.
# Usage: scripts/og/render.sh scripts/og/law-in-lean.html public/images/posts/law-in-lean-og.png
set -euo pipefail
src="$(realpath "$1")"; out="$2"
repo="$(cd "$(dirname "$0")/../.." && pwd)"
# Snap Chromium can't read hidden dirs, so render from a temp copy under $HOME.
tmp="$(mktemp -d "$HOME/og-render.XXXX")"; trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/scripts/og" "$tmp/public/fonts"
cp "$src" "$tmp/scripts/og/page.html"; cp "$repo"/public/fonts/*.woff2 "$tmp/public/fonts/"
"${CHROME:-chromium}" --headless --disable-gpu ${CHROME_FLAGS:-} --hide-scrollbars --force-device-scale-factor=1 \
  --window-size=1200,630 --virtual-time-budget=3000 \
  --screenshot="$tmp/out.png" "file://$tmp/scripts/og/page.html" >/dev/null 2>&1
cp "$tmp/out.png" "$out"
