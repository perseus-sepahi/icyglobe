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
| GitHub / website | `IcyGlobeDirect` | Sparkle, from `releases/latest/download/appcast.xml` | v1.1.0 published 2026-12-14, notarized and stapled; live feed checked: build 8, EdDSA signature valid for the downloaded DMG |

Sparkle key: Ed25519, login keychain account `icyglobe`, public key in
`macOS/Direct/sparkle-public-key.txt`. Export a backup: the Sparkle tool
`generate_keys --account icyglobe -x <file>`, stored somewhere safe.

### Done 2026-12-14
- Notary profile `icyweasel-notary` saved (Apple ID william.sepahi@gmail.com).
- Repo renamed `icy-weasel` → `icyglobe` (GitHub redirects the old address); homepage and description updated.
- Release v1.1.0: IcyGlobe.dmg, IcyGlobe-1.1.0.dmg/.zip, SHA256SUMS.txt, appcast.xml, and IcyWeasel.dmg for old links.
- Release v1.0.0 (Icy Weasel 1.0) deleted with the owner's approval; the git tag is kept.
- Project site at https://perseus-sepahi.github.io/icyglobe/; personal website entry at /software/icyglobe/;
  /icy-weasel/ (index, privacy, support) and /software/icy-weasel/ forward to the new pages.
- App Store 1.1.0 (build 8) submitted for review.

### Next version
- App Store: add `distribution/screenshots/1-new-tab.png` back as the first screenshot; point support and
  marketing URLs at /icyglobe/.
- Trademark searches for "IcyGlobe" (USPTO, CIPO, WIPO; classes 9 and 42).
- Revoke and replace the app-specific password saved in `icyweasel-notary` (it was pasted in a chat),
  then rerun `store-credentials` with the new one.
