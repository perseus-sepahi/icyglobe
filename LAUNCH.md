# IcyGlobe launch record

## 1.1.0 (build 8): the rename from Icy Weasel, with automatic updates — December 2026

### Name check (2026-12-14)
- `name_check.py "IcyGlobe" --countries us,ca`: no App Store (iPhone, iPad, Mac) or GitHub match.
- Rejected on the way: Hush (25+ App Store apps, including Mac content blockers, plus Hushmail),
  SnowGlobe (an app called exactly "Snowglobe" and six "Snow Globe …" apps), Ermine, Rime,
  Lull, Boreal, Stillwater, Stillglobe, Hushfall.
- Still to do by hand: trademark searches (USPTO, CIPO, WIPO; classes 9 and 42) and a web search.
  App Store Connect accepting the name is the final check.

### What stays the old name, on purpose
Bundle ID `com.icyweasel.browser` (the App Store record, sandbox container and keychain items),
the SKU, the password marker "Saved by Icy Weasel", the `IcyWeasel/` data folders, the keychain
service `com.icyweasel.browser.ai` and the notary profile name `icyweasel-notary`. Users keep their
history, settings and passwords.

### Editions
| Edition | Target | Updates | Status |
|---|---|---|---|
| Mac App Store | `IcyGlobe` | App Store | 1.1.0 (build 8) submitted for review 2026-12-14 as IcyGlobe (App Store Connect accepted the name). Screenshots: the old New Tab one (showing Icy Weasel) was removed; three remain. Add `distribution/screenshots/1-new-tab.png` back as the first screenshot in the next version |
| GitHub / website | `IcyGlobeDirect` | Sparkle, from `releases/latest/download/appcast.xml` | Built and signed; waiting for notarization, then the v1.1.0 release |

Sparkle key: Ed25519, login keychain account `icyglobe`, public key in
`macOS/Direct/sparkle-public-key.txt`. Export a backup: the Sparkle tool
`generate_keys --account icyglobe -x <file>`, stored somewhere safe.

### Still to do
1. Notarization credentials: `xcrun notarytool store-credentials icyweasel-notary --apple-id <Apple ID> --team-id ZY74XX7D42`.
2. `scripts/publish-github.sh` (rebuilds, notarizes, uploads the DMG, zip, checksums and appcast.xml).
   It also attaches the DMG as `IcyWeasel.dmg`, so old download links keep working.
3. Rename the GitHub repo `icy-weasel` → `icyglobe`, push, and set the homepage to
   https://perseus-sepahi.github.io/icyglobe/.
4. Personal website: commit and push the renamed entry and the redirects from the old addresses.
5. App Store Connect: done (submitted). Next version: support and marketing URLs to /icyglobe/,
   and the new New Tab screenshot as the first screenshot.
6. GitHub release v1.0.0 (Icy Weasel 1.0): the owner approved deleting it (2026-12-14). Do it right after
   v1.1.0 is live, so releases/latest never points at nothing. Keep the git tag.
