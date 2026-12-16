# App Store listing — IcyGlobe for iPhone and iPad 1.1.0

Same app record as the Mac app (Apple ID 6824114825, bundle ID `com.icyweasel.browser`):
the iOS platform was added to it, so one purchase covers Mac, iPhone and iPad. Name,
subtitle, category, age rating and privacy answers are shared with the Mac.

| Field | Value |
|---|---|
| Version | 1.1.0 (build 8) |
| Support URL | https://perseus-sepahi.github.io/icy-weasel/support.html (forwards to /icyglobe/) |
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
By default IcyGlobe runs pages without the JavaScript JIT compiler, the part of a browser most often used in real attacks. Reading sites feel the same. For a heavy web app you trust, switch that one site to Full speed from the shield.

EVERYTHING ELSE
• Saves passwords in this device's keychain and fills them when you tap the key in the address bar
• Private browsing that keeps nothing: its own throwaway storage, gone when you close it
• Reads pages aloud with a natural on-device voice, in the page's own language; nothing is sent anywhere
• An optional page assistant that answers questions about the page, using a cloud model with your own API key; it asks before a page is sent
• Tab overview, session restore and tab sleeping
• On iPad: a tab strip, several windows and keyboard shortcuts
• Eleven search engines to choose from, or your own
• Per-site controls for every protection
• History and bookmarks with suggestions that never leave your device

PRIVATE BY DESIGN
No account, no analytics, no crash reporting, no advertising. History, bookmarks and settings stay on your device.

Also on the Mac: the same browser, included with this one.

## Keywords (100)

ad blocker,privacy,browser,tracker,adblock,secure,web,private,popup,fingerprint,https,anti tracking

## Notes for App Review

IcyGlobe 1.1.0 adds the iPhone and iPad version of the IcyGlobe browser (the Mac version is on the same record). It is a WebKit browser; no sign-in is needed. To see blocking, open any news site: the shield at the left of the address bar shows the estimated number of blocked items, and tapping it opens per-site switches. The More menu (…) has Private Browsing, Bookmarks, History, Downloads, Find on Page, Ask About This Page and Settings. Read Page Aloud is the speaker in the address bar.

Usage descriptions: Face ID is used only to show a saved password (Settings > Passwords). Camera and microphone are requested only when a website you are visiting asks for them, and WebKit asks the user as well. NSAllowsArbitraryLoadsInWebContent is set because users can visit any website; the app's own requests use HTTPS. Downloads are saved in the app's Documents folder, visible in the Files app.

External services: Apple WebKit; filter lists downloaded about every three days from easylist.to, ublockorigin.github.io, pgl.yoyo.org, secure.fanboy.co.nz and, if enabled, filters.adtidy.org; the user's chosen search engine (DuckDuckGo by default); a cloud AI provider only if the user adds one with their own key, and the app asks before the first page is sent. No accounts, analytics or developer servers.

The Read Aloud voice model (Phonon 31m by Gradium) is open source under Apache 2.0 and its licence ships inside the app. Source code (MPL 2.0): https://github.com/perseus-sepahi/icyglobe
