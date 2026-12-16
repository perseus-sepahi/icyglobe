#!/bin/zsh
# Draws the app icon (scripts/make-icon.swift) and writes every size the asset
# catalog and the website use.
set -euo pipefail
cd "${0:A:h}/.."
tmp=$(mktemp -d)
swift scripts/make-icon.swift "$tmp/icon-1024.png" >/dev/null
set_dir=Resources/Assets.xcassets/AppIcon.appiconset
for s in 16 32 128 256 512; do
  sips -z $s $s "$tmp/icon-1024.png" --out "$set_dir/icon_${s}x${s}.png" >/dev/null
  sips -z $((s*2)) $((s*2)) "$tmp/icon-1024.png" --out "$set_dir/icon_${s}x${s}@2x.png" >/dev/null
done
sips -z 256 256 "$tmp/icon-1024.png" --out site/assets/icon-256.png >/dev/null
sips -z 64 64 "$tmp/icon-1024.png" --out site/assets/favicon-64.png >/dev/null
cp "$tmp/icon-1024.png" distribution/icon-1024.png
# iPhone and iPad: opaque and full-bleed (iOS rounds the corners).
swift scripts/make-icon.swift --ios "iOS version/Resources/Assets.xcassets/AppIcon.appiconset/icon-1024.png" >/dev/null
rm -rf "$tmp"
echo "Icon written to $set_dir, the iOS asset catalog, site/assets and distribution/icon-1024.png"
