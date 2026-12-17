#if os(iOS)
import UIKit
import WebKit
import os

/// Keeps a web video going when you leave IcyGlobe, as Safari does: in Picture
/// in Picture when you go to the Home Screen or another app, and as sound alone
/// when the screen locks.
///
/// WebKit pauses page media when its app leaves the screen, and gives apps no
/// automatic Picture in Picture. So each tab's `background-media.js` reports
/// which frames are playing a video with sound, and this moves that video to
/// Picture in Picture as the app starts to leave (it must start while the app
/// is still on screen), and restarts it if WebKit pauses it in the background.
/// Needs the `audio` background mode, and the `.playback` audio session the
/// app sets at launch.
@MainActor
final class BackgroundMedia {
    static let shared = BackgroundMedia()
    private let log = Logger(subsystem: "com.icyweasel.browser", category: "media")

    /// Read when the app leaves the screen. Set by the app at launch.
    weak var settings: BrowserSettings?

    private struct Source {
        weak var tab: Tab?
        let frame: WKFrameInfo
        let key: String
    }

    /// Frames that last said they are playing a video, most recent last.
    private var sources: [Source] = []
    /// Tabs whose video this moved to Picture in Picture.
    private var movedToPiP: [Source] = []
    /// Frames that were playing as the app began to leave the screen.
    private var leavingSources: [Source] = []
    private var leftAt: Date?
    private var observers: [NSObjectProtocol] = []

    private init() {
        let center = NotificationCenter.default
        func on(_ name: Notification.Name, _ action: @escaping @MainActor (BackgroundMedia) -> Void) {
            observers.append(center.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated { if let self { action(self) } }
            })
        }
        on(UIApplication.willResignActiveNotification) { $0.appWillLeaveScreen() }
        on(UIApplication.didEnterBackgroundNotification) { $0.appDidEnterBackground() }
        on(UIApplication.didBecomeActiveNotification) { $0.appDidReturn() }
    }

    /// Starts watching. Called once at launch.
    func start(settings: BrowserSettings) {
        self.settings = settings
    }

    func update(_ tab: Tab, frame: WKFrameInfo, playing: Bool) {
        let key = Self.key(tab, frame)
        log.debug("Media in \(key, privacy: .private): playing \(playing)")
        sources.removeAll { $0.key == key || $0.tab == nil }
        if playing { sources.append(Source(tab: tab, frame: frame, key: key)) }
    }

    func forget(_ tab: Tab) {
        sources.removeAll { $0.tab == nil || $0.tab === tab }
        movedToPiP.removeAll { $0.tab == nil || $0.tab === tab }
        leavingSources.removeAll { $0.tab == nil || $0.tab === tab }
    }

    var isPlaying: Bool { sources.contains { $0.tab?.webView != nil } }

    // MARK: Leaving and returning

    /// Leaving for the Home Screen, another app, the app switcher or the lock
    /// screen. Only a video on screen moves: one in a background tab has
    /// nowhere to float from.
    private func appWillLeaveScreen() {
        guard let settings else { return }
        // Locking can make the app inactive, active and inactive again in a
        // moment, and by the second time WebKit may have paused the video.
        if let leftAt, Date().timeIntervalSince(leftAt) < 3 {
            leavingSources += sources.filter { s in !leavingSources.contains { $0.key == s.key } }
        } else {
            leavingSources = sources
        }
        leftAt = Date()
        if settings.backgroundAudio {
            for source in sources {
                guard let webView = source.tab?.webView else { continue }
                call("markLeaving", in: webView, frame: source.frame)
            }
        }
        guard settings.pictureInPictureOnLeave,
              let source = sources.last(where: { $0.tab?.webView?.window != nil }) else { return }
        movedToPiP.append(source)
        requestPictureInPicture(source, attemptsLeft: 1)
    }

    /// iOS refuses to start Picture in Picture while the app is half way out,
    /// and WebKit then sets up the video's player so that the system starts it
    /// as the app reaches the background. A second request while still leaving
    /// is what arms that, so the first time already works.
    private func requestPictureInPicture(_ source: Source, attemptsLeft: Int, first: Bool = true) {
        // While this notice is delivered the app still reports itself active;
        // a retry only makes sense while it is still on its way out.
        guard attemptsLeft > 0, let webView = source.tab?.webView,
              first || UIApplication.shared.applicationState == .inactive else { return }
        call("pictureInPicture", in: webView, frame: source.frame)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { [weak self] in
            self?.requestPictureInPicture(source, attemptsLeft: attemptsLeft - 1, first: false)
        }
    }

    /// Really in the background now: Home Screen, another app or the lock
    /// screen, not just Control Center. WebKit has paused any video that is not
    /// in Picture in Picture; each frame starts its own again, for its sound.
    private func appDidEnterBackground() {
        guard settings?.backgroundAudio == true else { return }
        for source in leavingSources {
            guard let webView = source.tab?.webView else { continue }
            call("resumeAfterLeaving", in: webView, frame: source.frame)
        }
        leavingSources.removeAll()
    }

    /// Back in IcyGlobe, including after Control Center or a notification: a
    /// video this moved out returns to its page, as Safari's does.
    private func appDidReturn() {
        returnInline(attemptsLeft: 3)
    }

    /// The system can still be animating the floating window back when the app
    /// becomes active, so ask again until the page has its video back.
    private func returnInline(attemptsLeft: Int) {
        guard attemptsLeft > 0 else { movedToPiP.removeAll(); return }
        guard !movedToPiP.isEmpty, UIApplication.shared.applicationState == .active else { return }
        let moved = movedToPiP
        for source in moved {
            guard let webView = source.tab?.webView else { continue }
            call("returnInline", in: webView, frame: source.frame) { [weak self] back in
                if back as? Bool == true { self?.movedToPiP.removeAll { $0.key == source.key } }
            }
        }
        movedToPiP.removeAll { $0.tab?.webView == nil }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            self?.returnInline(attemptsLeft: attemptsLeft - 1)
        }
    }

    private func call(_ function: String, in webView: WKWebView, frame: WKFrameInfo,
                      completion: ((Any?) -> Void)? = nil) {
        webView.evaluateJavaScript("window.__icyGlobeMedia ? window.__icyGlobeMedia.\(function)() : false",
                                   in: frame, in: ScriptInjector.isolatedWorld) { [log] result in
            log.debug("Media \(function): \(String(describing: result))")
            if case .success(let value) = result { completion?(value) } else { completion?(nil) }
        }
    }

    private static func key(_ tab: Tab, _ frame: WKFrameInfo) -> String {
        let origin = frame.securityOrigin
        return "\(ObjectIdentifier(tab).hashValue)|\(frame.isMainFrame)|\(origin.protocol)://\(origin.host):\(origin.port)"
    }
}
#endif
