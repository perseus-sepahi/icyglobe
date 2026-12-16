#if os(macOS)
import AppKit
typealias PlatformImage = NSImage
typealias PlatformWindow = NSWindow
#else
import UIKit
typealias PlatformImage = UIImage
typealias PlatformWindow = UIWindow
#endif
import WebKit

/// What a tab needs from the screen it is on: page dialogs, sign-in prompts,
/// opening another app, printing and file pickers. Each app supplies its own
/// (`Sources/Platform/TabPrompts+Mac.swift`, `iOS version/…/TabPrompts.swift`), so
/// `Tab` itself stays the same on every platform.
///
/// Every method that shows something returns `false` when the web view has no
/// window to show it in; the caller then resolves the request as dismissed.
@MainActor
protocol TabPromptPresenter {
    /// A page's `alert()`. `offerSuppress` adds "Don't show more dialogs from this page".
    func alert(title: String, message: String, in webView: WKWebView, offerSuppress: Bool,
               completion: @escaping (_ suppress: Bool) -> Void) -> Bool
    /// A page's `confirm()`.
    func confirm(title: String, message: String, in webView: WKWebView, offerSuppress: Bool,
                 completion: @escaping (_ ok: Bool, _ suppress: Bool) -> Void) -> Bool
    /// A page's `prompt()`.
    func prompt(title: String, message: String, defaultText: String?, in webView: WKWebView, offerSuppress: Bool,
                completion: @escaping (_ text: String?, _ suppress: Bool) -> Void) -> Bool
    /// HTTP Basic/Digest sign-in for the site in the tab.
    func credentials(host: String, secure: Bool, in webView: WKWebView,
                     completion: @escaping (_ login: (user: String, password: String)?) -> Void) -> Bool
    /// Asks before another app opens `url` (mailto:, tel:, an app's own scheme), and opens it on yes.
    func confirmExternalOpen(_ url: URL, scheme: String, pageHost: String?, in webView: WKWebView)
    func print(_ webView: WKWebView)
}

@MainActor
enum TabPrompts {
    /// Set once at launch by the app; tabs without it resolve every dialog as dismissed.
    static var presenter: TabPromptPresenter?
}

/// The device's own name for user-facing text: "on this Mac", "on this iPhone".
@MainActor
enum Device {
    static var name: String {
        #if os(macOS)
        "Mac"
        #else
        UIDevice.current.userInterfaceIdiom == .pad ? "iPad" : "iPhone"
        #endif
    }

    static var systemName: String {
        #if os(macOS)
        "macOS"
        #else
        UIDevice.current.userInterfaceIdiom == .pad ? "iPadOS" : "iOS"
        #endif
    }
}
