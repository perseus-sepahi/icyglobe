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
| Mac App Store | `IcyGlobe` | App Store | Build 8 uploaded 2026-12-14. Version 1.1.0 created with build 8, description, What's New and review notes; App Store Connect accepted the name IcyGlobe. Not yet submitted: the first screenshot still shows Icy Weasel |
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
5. App Store Connect: new version 1.1, name IcyGlobe, What's New from `distribution/AppStore.md`,
   URLs to /icyglobe/, the new first screenshot, build 8, then Submit for Review.
6. GitHub release v1.0.0 (Icy Weasel 1.0): the owner approved deleting it (2026-12-14). Do it right after
   v1.1.0 is live, so releases/latest never points at nothing. Keep the git tag.
