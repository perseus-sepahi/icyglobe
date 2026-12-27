# Mac App Store listing — IcyGlobe 1.2 (formerly Icy Weasel)

Paste these into App Store Connect. Character limits are Apple's.
The public text names no other company or product (trademark-safe for App Review).

## App information

| Field | Value |
|---|---|
| Name (30) | IcyGlobe (was Icy Weasel until 1.1) |
| Subtitle (30) | Private browser, no ads |
| Bundle ID | com.icyweasel.browser |
| SKU | ICYWEASEL-MAC-1 (fixed: an SKU never changes) |
| Primary category | Productivity |
| Secondary category | Utilities |
| Price | Free |
| Copyright | © 2026 Mohammadreza Sepahi |
| Privacy policy URL | https://perseus-sepahi.github.io/icyglobe/privacy.html |
| Support URL | https://perseus-sepahi.github.io/icyglobe/support.html |
| Marketing URL | https://perseus-sepahi.github.io/icyglobe/ |

## Promotional text (170)

Blocks ads, trackers, pop-ups and video ads before they load. No account, no telemetry, nothing to sell.

## Description (4,000)

IcyGlobe is a web browser for Mac that stops ads and trackers before they load, hides you from fingerprinting, and refuses insecure connections by default.

WHAT IT BLOCKS
• Ads and trackers, using nearly 250,000 rules from popular open-source filter lists, compiled into the browser's native content blocker
• Video ads, including the pre-roll ads many blockers miss
• Pop-ups that a page opens without your click
• Tracking parameters in links
• Third-party cookies
• Canvas and audio fingerprinting, with a different result for every site
• Plain HTTP: every site loads over HTTPS, with a clear warning if it can't

SAFER JAVASCRIPT
IcyGlobe can run pages without the JavaScript JIT compiler, the part of a browser most often used in real attacks. Turn on Hardened JavaScript for every site in Settings, or for one site from the shield. Reading sites feel the same; heavy web apps run slower, so it is off until you choose it.

EVERYTHING ELSE
• Saves passwords in your Mac's keychain and fills them when you click the key in the address bar; imports passwords exported from other browsers
• Tab groups, tab sleeping and session restore
• Private windows that keep nothing
• A page assistant that finds the open-source AI models running on your Mac, so pages never leave it, with optional cloud models using your own API key
• Reads pages aloud with a natural on-device voice, in the page's own language; nothing is sent anywhere
• Eleven search engines to choose from, or your own
• Per-site controls for every protection
• History and bookmarks with suggestions that never leave your Mac

PRIVATE BY DESIGN
No account, no analytics, no crash reporting, no advertising. History, bookmarks and settings stay on your Mac.

Browser extensions are not supported.

## Keywords (100)

ad blocker,privacy,browser,tracker,adblock,secure,web,private,popup,fingerprint,https,anti tracking

## What's new (version 1.2.2)

The page assistant now recognises one more local AI app by name, can open it for you when no model is running, and shows its answers sooner. Models you already use stay available while the assistant waits for another one to start.

This version is for Macs with Apple silicon.

## Notes for App Review (1.2.2)

A small update to the optional page assistant (sparkle button): it recognises the local AI app Splash when that app is running on the same Mac, and offers to open it when it is installed. No new permissions or entitlements. The app is now built for Apple silicon only. No sign-in is needed.

## What's new (version 1.2.0)

Pages now run JavaScript at full speed, as fast as Safari. Before, IcyGlobe turned off the JavaScript speed compiler for every site, which made web apps much slower. That extra hardening is still there: turn on Hardened JavaScript in Settings, Protection, or for one site from the shield. If you had already chosen a mode, it stays as you set it.

## Notes for App Review (1.2.0)

1.2.0 changes one default: the JavaScript engine setting (Settings > Protection > JavaScript engine) now starts at Full speed instead of Hardened (no JIT). Nothing else is new. No sign-in is needed.

## What's new (version 1.1)

Icy Weasel is now IcyGlobe, with a new snow globe icon. Same browser, same protections: your history, settings and saved passwords carry over.

## What's new (version 1.0)

First release.

## Age rating

Answer "Unrestricted web access": Yes. Everything else: None. This gives the browser rating Apple requires for unrestricted web access.

## App privacy ("nutrition label")

Data Not Collected. The developer collects no data from this app.

## Export compliance

Already answered in the build (ITSAppUsesNonExemptEncryption = NO): the app only uses Apple's HTTPS and CryptoKit hashing.

## Notes for App Review

IcyGlobe is a WebKit browser. No sign-in is needed. To see blocking, open any news site; the shield in the toolbar shows the estimated number of blocked items, and its panel turns each protection off for one site.

The page assistant (sparkle button) is optional and only works with Ollama installed on the same Mac; without it, the panel explains how to set it up. It connects to localhost only, which is why NSAllowsLocalNetworking is set. NSAllowsArbitraryLoadsInWebContent is set because users can visit any website; the app's own requests use HTTPS.

Saved passwords are stored only in the user's login keychain and filled only when the user clicks the key in the address bar. Optional cloud AI providers use the user's own API key, and the app asks before the first page is sent to one.

The app sandbox entitlements are network client (browsing), downloads folder (saving downloads), user-selected files (uploads, password import, choosing a local AI start script), security-scoped bookmarks (remembering that script) and printing.

## Screenshots

Mac: 2880×1800. Uploaded for 1.0 (in `distribution/screenshots/`):
1. New Tab page with blocked count and protections
2. Protection settings
3. Filter lists
4. Search engine and local AI settings

Compose new ones with `swift scripts/compose-screenshot.swift <capture.png> <out.png> "caption"`.
Web pages only render while the browser window is on a visible desktop, so capture
page screenshots (shield panel, tab groups) from a regular desktop, not a full-screen Space.
