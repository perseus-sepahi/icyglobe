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

## iPhone and iPad, 1.1.0 (build 8) — 2026-12-16

- Source in `iOS version/`, built from the same `Shared/` code as the Mac app; pushed to GitHub.
- Tested on the iOS 27.2 simulator (iPhone 18 Pro Max, iPad Pro 13-inch M5): browsing, shield
  panel, private browsing, tab overview, suggestions, Settings, session restore, Read Page Aloud
  with Phonon. 89 shared tests pass on iOS; the Mac suite still passes all 189.
  Not tried on a real device: Face ID, memory pressure and Phonon on the Neural Engine.
- Minimum iOS 18.0. Hardened JavaScript (no JIT) needs iOS 26.4; engine-level HTTPS-only 18.2.
- Build 8 uploaded to App Store Connect 2026-12-16 (`scripts/release.sh ios-upload`).
- Listing text and screenshots: `iOS version/AppStore/Listing.md`, `iOS version/AppStore/Screenshots/`.
- App Store Connect, 2026-12-16: iOS platform added to the IcyGlobe record (universal purchase),
  version 1.1.0 filled from Listing.md, 4 iPhone screenshots (the default slot is 6.3-inch, 1206×2622:
  `Screenshots/iphone-6.3/`) and 4 iPad 13-inch screenshots, build 8 attached, submitted for review.
- Approved and released 2026-12-17 (iPhone, iPad and Mac 1.1.0 all live):
  https://apps.apple.com/app/icyglobe/id6824114825
- Websites updated 2026-12-17: the IcyGlobe site (home page with an iPhone and iPad section and
  App Store buttons, privacy policy and support page now cover iPhone and iPad) and the
  perseus-sepahi.github.io entry (platforms macOS and iOS, Mac App Store, App Store for iPhone
  and iPad, and the GitHub download). Both deployed and checked live.

## iPhone and iPad, 1.2.0 (build 9) — 2026-12-17

- A Search Engine row at the top of Settings (a list with checkmarks, private engines first).
- Video keeps going when you leave the app: `Shared/Browser/BackgroundMedia.swift`,
  `Resources/JS/background-media.js`, `UIBackgroundModes: audio`. Full screen video floats in
  Picture in Picture (the system does it); a video in the page keeps its sound the first time
  you leave and floats from then on (iOS refuses the first Picture in Picture request while the
  app is half way out); locking keeps the sound with lock-screen controls. Switches in Settings,
  General, Video.
- Tested on the iOS 27.2 simulators: Picture in Picture on the iPad (the iPhone Simulator has
  none, Safari's neither), sound through the lock screen on both, the search engine choice
  reaching search.brave.com. 89 iOS and 189 Mac tests pass; the GitHub edition builds.
  Not tried on a real device yet.
- iOS only: `MARKETING_VERSION` 1.2.0 and build 9 are set on the IcyGlobeiOS target; the Mac
  stays 1.1.0 (build 8).
- App Store Connect: version 1.2.0 created with What's New, the description and review notes
  from Listing.md; Support and Marketing URLs now point at /icyglobe/. Build 9 attached and
  submitted for review 2026-12-17 ("1 Item Submitted", Waiting for Review); releases
  automatically once approved.

## Mac, iPhone and iPad, 1.2.0 (build 10) — 2026-12-19

- JavaScript runs at Full speed by default; Hardened (no JIT) is a choice in Settings › Protection
  or per site from the shield. A mode someone chose is kept. Reason: Speedometer 3 on the same Mac
  scored 54.2 in stock WebKit, 21.1 with only the JIT off, 46.1 in IcyGlobe at Full speed and 19.0
  in IcyGlobe Hardened (`Tests/IcyGlobeTests/SpeedometerProbe.swift`, one run of four iterations).
  The new tab page shows the "JIT disabled" pill only when the JIT is off.
- 190 Mac tests (29 skipped) and 89 iOS tests (9 skipped) pass.
- The Mac moves from 1.1.0 (8) to 1.2.0 (10); iPhone and iPad build 10 replaces build 9, which
  never went live (it was still Waiting for Review and was removed from review).
- GitHub: release v1.2.0, notarized, with `appcast.xml` (build 10) so 1.1 copies update themselves:
  https://github.com/perseus-sepahi/icyglobe/releases/tag/v1.2.0
  Not checked: an installed 1.1 copy finding and installing the update by itself.
- App Store Connect: macOS 1.2.0 created (What's New, description, review notes, Support and
  Marketing URLs now /icyglobe/), build 10 attached, submitted 2026-12-19. iOS 1.2.0: description,
  What's New and review notes updated, build 10 attached, resubmitted 2026-12-19. Both Waiting for
  Review; both release automatically once approved.
- Websites: the IcyGlobe site and the perseus-sepahi.github.io entry describe Full speed as the
  default and Hardened as a choice; both deployed and checked live.
- Still open: `distribution/screenshots/1-new-tab.png` was not added back as the first Mac screenshot.
- GitHub release v1.1.0 deleted 2026-12-19 with the owner's approval; the git tag is kept. v1.2.0 was then the only release.

## Mac direct download, 1.2.1 (build 11): Apple silicon only — 2026-12-22

- At the owner's request, Mac builds from now on are arm64 only; 1.2.0 is the last version with an Intel
  build. Nothing else changes. The update feed asks for arm64, so 1.2.0 on an Intel Mac stays on 1.2.0
  (read in Sparkle's code, not tried on an Intel Mac).
- GitHub: https://github.com/perseus-sepahi/icyglobe/releases/tag/v1.2.1 (marked latest). IcyGlobe.dmg
  sha256 f86d2c91095a338ec0c332504f4d0bf1d59f04f9f5efc78eb9440cb6fb9b73b7. Live feed checked: build 11,
  EdDSA signature valid for the downloaded DMG; app and DMG notarized and stapled.
- 190 Mac tests (29 skipped) pass. Not checked: an installed 1.2.0 copy updating itself.
- App Store: not changed. 1.2.0 (build 10), with both chips, stays as submitted 2026-12-19; the next Mac
  version there will be arm64 only. iPhone and iPad stay at 1.2.0 (build 10).
- Website: the direct download's note on /software/icyglobe/ says Apple silicon.
- Publishing: the notary login can't be read while the Mac's screen is locked, so the build then comes out
  without notarization. GitHub also timed out (HTTP 408) receiving all files in one command; uploading them
  one at a time to the draft worked.

## Mac, 1.2.2 (build 12): Splash in the page assistant — 2026-12-27

- The assistant lists Splash's models under its name, offers Open Splash when it is installed with no
  model running, and asks it to skip silent reasoning. Waiting for one AI app to start no longer
  interrupts models that already work.
- Tested with a real model in Splash's server (found while it was still loading, answered correctly) and by
  opening Splash through the button's code. 193 Mac tests (30 skipped) and 92 iOS tests (10 skipped) pass.
- GitHub: https://github.com/perseus-sepahi/icyglobe/releases/tag/v1.2.2 (marked latest). IcyGlobe.dmg
  sha256 02f395e3e42bb06d0b75c7add4c0eec9d3100b8cd3c9745e2981aa4c4a3eaccc. Live feed checked: build 12,
  EdDSA signature valid for the downloaded DMG; app and DMG notarized and stapled. Not checked: an
  installed 1.2.0 or 1.2.1 copy updating itself.
- App Store Connect: macOS 1.2.2 created (What's New and review notes from `distribution/AppStore.md`),
  build 12 (Apple silicon only) attached and submitted 2026-12-27 ("1 Item Submitted", Waiting for
  Review); releases automatically once approved. 1.2.0 is live for Mac, iPhone and iPad until then.
- Once 1.2.2 is live there, change "Apple silicon and Intel" in the Mac App Store note on
  /software/icyglobe/ to "Apple silicon".
- App Store Connect notices to answer: new age rating questions by 2027-01-15; a security assessment and
  an AI content declaration by 2027-01-31 to stay on sale in mainland China.
- iPhone and iPad stay at 1.2.0 (build 10): they can't run local model servers, so nothing changes there.
- Websites: the IcyGlobe site and the perseus-sepahi.github.io entry name Splash.
