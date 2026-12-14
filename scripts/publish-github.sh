#!/bin/zsh
# Builds the notarized Developer ID release and publishes it on GitHub, with the
# update feed (appcast.xml) that copies already installed read to update themselves.
# Refuses to publish anything Apple hasn't notarized: an un-notarized app is
# blocked by Gatekeeper on other Macs.
set -euo pipefail
cd "${0:A:h}/.."
VERSION=$(awk -F'"' '/MARKETING_VERSION/ {print $2; exit}' project.yml)
TAG="v$VERSION"
OUT=build/release

scripts/release.sh direct
xcrun stapler validate "$OUT/IcyGlobe.dmg" >/dev/null 2>&1 || {
  echo "The disk image is not notarized. Save notary credentials first (see scripts/release.sh)."; exit 1; }

NOTES=distribution/release-notes-$VERSION.md
if ! gh release view "$TAG" >/dev/null 2>&1; then
  # A draft made earlier has no tag yet; find it by title.
  DRAFT=$(gh release list --json tagName,name,isDraft --jq ".[] | select(.isDraft and .name == \"IcyGlobe ${VERSION%.0}\") | .tagName" | head -1)
  if [[ -n "$DRAFT" ]]; then gh release edit "$DRAFT" --tag "$TAG"; else
    gh release create "$TAG" --draft --title "IcyGlobe ${VERSION%.0}" --notes-file "$NOTES"; fi
fi
gh release upload "$TAG" --clobber "$OUT/IcyGlobe.dmg" "$OUT/IcyGlobe-$VERSION.dmg" "$OUT/IcyGlobe-$VERSION.zip" "$OUT/SHA256SUMS.txt" "$OUT/appcast.xml"
# Old links (Icy Weasel 1.0, other sites) ask for releases/latest/download/IcyWeasel.dmg.
cp "$OUT/IcyGlobe.dmg" "$OUT/IcyWeasel.dmg"
gh release upload "$TAG" --clobber "$OUT/IcyWeasel.dmg"
gh release edit "$TAG" --draft=false --latest
echo "Published: $(gh release view "$TAG" --json url --jq .url)"
