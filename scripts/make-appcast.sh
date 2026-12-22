#!/bin/zsh
# Writes the update feed for a release: build/release/appcast.xml, one item describing the disk
# image (version, size, EdDSA signature) with the release notes. publish-github.sh uploads it next
# to IcyGlobe.dmg, and the GitHub edition reads it from .../releases/latest/download/appcast.xml.
#
#   scripts/make-appcast.sh <IcyGlobe.dmg> <version> <build>
#
# The signature is made with Sparkle's private key, kept in the login keychain under the account
# "icyglobe" (generate_keys --account icyglobe; the public key is in
# macOS/Direct/sparkle-public-key.txt and in project.yml as SUPublicEDKey). Keep an exported copy
# (generate_keys --account icyglobe -x <file>) somewhere safe: it signs every later update.
# SPARKLE_KEY_FILE signs with a key file instead; APPCAST_OUT writes the feed somewhere else.
set -euo pipefail
cd "${0:A:h}/.."

DMG="${1:?usage: make-appcast.sh <IcyGlobe.dmg> <version> <build>}"
VERSION="${2:?version}"
BUILD="${3:?build}"
URL="https://github.com/perseus-sepahi/icyglobe/releases/download/v$VERSION/IcyGlobe.dmg"
OUT="${APPCAST_OUT:-build/release/appcast.xml}"
NOTES="distribution/release-notes-$VERSION.md"
SIGN=build/SourcePackages/artifacts/sparkle/Sparkle/bin/sign_update
[[ -x "$SIGN" ]] || { echo "error: Sparkle's sign_update is missing (run scripts/release.sh direct)" >&2; exit 1; }
[[ -f "$NOTES" ]] || { echo "error: write $NOTES first" >&2; exit 1; }

if [[ -n "${SPARKLE_KEY_FILE:-}" ]]; then
  ATTRS="$("$SIGN" --ed-key-file "$SPARKLE_KEY_FILE" "$DMG")"
else
  ATTRS="$("$SIGN" --account icyglobe "$DMG")"
fi
[[ "$ATTRS" == *sparkle:edSignature=*length=* ]] || { echo "error: sign_update gave no signature: $ATTRS" >&2; exit 1; }

# The release notes as HTML for the update window (install steps left out: an update needs none).
NOTES_HTML="$(python3 -I - "$NOTES" <<'PY'
import html, re, sys
text = open(sys.argv[1], encoding="utf-8").read()
def inline(s):
    s = html.escape(s, quote=False)
    s = re.sub(r"\*\*(.+?)\*\*", r"<strong>\1</strong>", s)
    s = re.sub(r"`(.+?)`", r"<code>\1</code>", s)
    s = re.sub(r"\[(.+?)\]\((https?://[^)]+)\)", r'<a href="\2">\1</a>', s)
    return s
out, skip = [], False
for block in re.split(r"\n\s*\n", text.strip()):
    lines = block.strip().splitlines()
    if lines[0].startswith("#"):
        title = lines[0].lstrip("#").strip()
        skip = title.lower() in ("install", "download")
        if not skip and not lines[0].startswith("# "):
            out.append("<h3>%s</h3>" % inline(title))
        lines = lines[1:]
        if not lines:
            continue
    if skip:
        continue
    if all(re.match(r"(- |\d+\. )", l) for l in lines):
        tag = "ul" if lines[0].startswith("- ") else "ol"
        items = "".join("<li>%s</li>" % inline(re.sub(r"^(- |\d+\. )", "", l)) for l in lines)
        out.append("<%s>%s</%s>" % (tag, items, tag))
    else:
        out.append("<p>%s</p>" % inline(" ".join(l.strip() for l in lines)))
print("\n".join(out).replace("]]>", "]]&gt;"))
PY
)"

PUBDATE="$(LC_ALL=C date -u "+%a, %d %b %Y %H:%M:%S +0000")"
mkdir -p "${OUT:h}"
cat > "$OUT" <<XML
<?xml version="1.0" encoding="utf-8"?>
<rss version="2.0" xmlns:sparkle="http://www.andymatuschak.org/xml-namespaces/sparkle">
  <channel>
    <title>IcyGlobe</title>
    <link>https://github.com/perseus-sepahi/icyglobe</link>
    <description>IcyGlobe releases</description>
    <language>en</language>
    <item>
      <title>IcyGlobe $VERSION</title>
      <pubDate>$PUBDATE</pubDate>
      <sparkle:version>$BUILD</sparkle:version>
      <sparkle:shortVersionString>$VERSION</sparkle:shortVersionString>
      <sparkle:minimumSystemVersion>14.0</sparkle:minimumSystemVersion>
      <sparkle:hardwareRequirements>arm64</sparkle:hardwareRequirements>
      <sparkle:fullReleaseNotesLink>https://github.com/perseus-sepahi/icyglobe/releases</sparkle:fullReleaseNotesLink>
      <description><![CDATA[
$NOTES_HTML
      ]]></description>
      <enclosure url="$URL" type="application/octet-stream" $ATTRS />
    </item>
  </channel>
</rss>
XML
xmllint --noout "$OUT"
echo "Wrote $OUT ($VERSION, build $BUILD)"
