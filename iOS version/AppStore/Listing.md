# App Store listing — IcyGlobe for iPhone and iPad 1.2.0

Same app record as the Mac app (Apple ID 6824114825, bundle ID `com.icyweasel.browser`):
the iOS platform was added to it, so one purchase covers Mac, iPhone and iPad. Name,
subtitle, category, age rating and privacy answers are shared with the Mac.

| Field | Value |
|---|---|
| Version | 1.2.0 (build 10, replacing build 9); 1.1.0 (build 8) released 2026-12-17 |
| Support URL | https://perseus-sepahi.github.io/icy-weasel/support.html (forwards to /icyglobe/) |
| App Store | https://apps.apple.com/app/icyglobe/id6824114825 |
| Marketing URL | https://perseus-sepahi.github.io/icy-weasel/ (forwards to /icyglobe/) |
| Copyright | 2026 Mohammadreza Sepahi |
| Screenshots | `Screenshots/iphone-*.png` (6.9", 1320×2868), `Screenshots/ipad-*.png` (13", 2064×2752) |

## Promotional text (170)

Blocks ads, trackers, pop-ups and video ads before they load. No account, no telemetry, nothing to sell.

## Description

IcyGlobe is a web browser for iPhone and iPad that stops ads and trackers before they load, hides you from fingerprinting, and refuses insecure connections by default.

WHAT IT BLOCKS
• Ads and trackers, using over 250,000 rules from popular open-source filter lists, compiled into the browser's native content blocker
• Video ads, including the pre-roll ads many blockers miss
• Pop-ups that a page opens without your tap
• Tracking parameters in links
• Third-party cookies
• Canvas and audio fingerprinting, with a different result for every site
• Plain HTTP: every site loads over HTTPS, with a clear warning if it can't

SAFER JAVASCRIPT
IcyGlobe can run pages without the JavaScript JIT compiler, the part of a browser most often used in real attacks. Turn on Hardened JavaScript for every site in Settings, or for one site from the shield. Reading sites feel the same; heavy web apps run slower, so it is off until you choose it.

EVERYTHING ELSE
• Saves passwords in this device's keychain and fills them when you tap the key in the address bar
• Private browsing that keeps nothing: its own throwaway storage, gone when you close it
• Reads pages aloud with a natural on-device voice, in the page's own language; nothing is sent anywhere
• An optional page assistant that answers questions about the page, using a cloud model with your own API key; it asks before a page is sent
• Tab overview, session restore and tab sleeping
• On iPad: a tab strip, several windows and keyboard shortcuts
• Eleven search engines to choose from, or your own, from the first row of Settings
• Videos keep playing in Picture in Picture when you leave the app, and as sound when you lock the screen
• Per-site controls for every protection
• History and bookmarks with suggestions that never leave your device

PRIVATE BY DESIGN
No account, no analytics, no crash reporting, no advertising. History, bookmarks and settings stay on your device.

Also on the Mac: the same browser, included with this one.

## What's New in 1.2.0

• Choose your search engine from a new row at the top of Settings: DuckDuckGo, Startpage, Brave, Kagi, Ecosia and more, or your own.
• Videos keep playing in a small Picture in Picture window when you go to the Home Screen or another app.
• A video's sound keeps playing when you lock your iPhone or iPad.
You can turn either off in Settings, General, Video.
• Pages now run JavaScript at full speed, as fast as Safari. The extra hardening that turns off the JavaScript speed compiler is now a choice: Settings, Protection, or one site from the shield. A mode you had already chosen stays as you set it.

## Keywords (100)

ad blocker,privacy,browser,tracker,adblock,secure,web,private,popup,fingerprint,https,anti tracking

## Notes for App Review (1.2.0)

1.2.0 adds a Search Engine row at the top of Settings (… menu > Settings), and keeps web video playing when you leave the app. To try it: play any video on a web page, then go to the Home Screen; a video in full screen floats in Picture in Picture, and a video in the page keeps its sound (from the second time you leave, it floats too). Lock the device while a video plays and its sound continues, with the usual lock-screen controls. Both are switches in Settings > General > Video. The audio background mode (UIBackgroundModes: audio) is used only for this: web audio and video the user started, and Read Page Aloud. Build 10 replaces build 9: the only difference is that the JavaScript engine setting (Settings > Protection) now starts at Full speed instead of Hardened (no JIT).

## Notes for App Review (1.1.0)

IcyGlobe 1.1.0 adds the iPhone and iPad version of the IcyGlobe browser (the Mac version is on the same record). It is a WebKit browser; no sign-in is needed. To see blocking, open any news site: the shield at the left of the address bar shows the estimated number of blocked items, and tapping it opens per-site switches. The More menu (…) has Private Browsing, Bookmarks, History, Downloads, Find on Page, Ask About This Page and Settings. Read Page Aloud is the speaker in the address bar.

Usage descriptions: Face ID is used only to show a saved password (Settings > Passwords). Camera and microphone are requested only when a website you are visiting asks for them, and WebKit asks the user as well. NSAllowsArbitraryLoadsInWebContent is set because users can visit any website; the app's own requests use HTTPS. Downloads are saved in the app's Documents folder, visible in the Files app.

External services: Apple WebKit; filter lists downloaded about every three days from easylist.to, ublockorigin.github.io, pgl.yoyo.org, secure.fanboy.co.nz and, if enabled, filters.adtidy.org; the user's chosen search engine (DuckDuckGo by default); a cloud AI provider only if the user adds one with their own key, and the app asks before the first page is sent. No accounts, analytics or developer servers.

The Read Aloud voice model (Phonon 31m by Gradium) is open source under Apache 2.0 and its licence ships inside the app. Source code (MPL 2.0): https://github.com/perseus-sepahi/icyglobe
