import UIKit

/// Remembers the last real tap (or pointer click) the app received.
///
/// WebKit reports a script's synthetic `element.click()` as a `.linkActivated`
/// navigation. Touches that reach the window can only come from the user, so
/// actions that need a real gesture (opening a link in a new tab, a pop-up the
/// user asked for) check this first, exactly as the Mac app does with mouse
/// clicks and key presses.
@MainActor
enum UserInput {
    struct Activation: Equatable {
        let time: TimeInterval
        let window: ObjectIdentifier
        let modifiers: UIKeyModifierFlags
    }

    private(set) static var last: Activation?

    /// Called for each window as it appears. A recognizer that never fires and
    /// never cancels touches: it only notes when a touch ends.
    static func install(on window: UIWindow) {
        guard !(window.gestureRecognizers ?? []).contains(where: { $0 is TouchRecorder }) else { return }
        window.addGestureRecognizer(TouchRecorder())
    }

    static func record(window: UIWindow, event: UIEvent?) {
        last = Activation(time: ProcessInfo.processInfo.systemUptime, window: ObjectIdentifier(window),
                          modifiers: event?.modifierFlags ?? [])
    }

    /// The real activation behind a navigation, if the user tapped in `window`
    /// within the last second.
    static func recentActivation(in window: UIWindow?, within seconds: TimeInterval = 1.0,
                                 now: TimeInterval = ProcessInfo.processInfo.systemUptime) -> Activation? {
        guard let last, let window, last.window == ObjectIdentifier(window),
              now - last.time >= 0, now - last.time <= seconds else { return nil }
        return last
    }
}

/// Watches touches on a window without taking part in gesture handling.
private final class TouchRecorder: UIGestureRecognizer, UIGestureRecognizerDelegate {
    init() {
        super.init(target: nil, action: nil)
        cancelsTouchesInView = false
        delaysTouchesBegan = false
        delaysTouchesEnded = false
        delegate = self
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent) {
        if let window = view as? UIWindow { UserInput.record(window: window, event: event) }
        state = .failed
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent) {}
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent) { state = .failed }

    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer,
                           shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer) -> Bool { true }
}
