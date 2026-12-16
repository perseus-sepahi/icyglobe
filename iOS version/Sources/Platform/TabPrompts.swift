import UIKit
import WebKit

/// The iPhone and iPad tab prompts: standard alerts over the tab's own window.
@MainActor
struct IOSTabPrompts: TabPromptPresenter {

    /// The view controller on top of the web view's window, which can present.
    private func presenter(for webView: WKWebView) -> UIViewController? {
        var top = webView.window?.rootViewController
        while let next = top?.presentedViewController, !next.isBeingDismissed { top = next }
        return top
    }

    private func show(_ alert: UIAlertController, in webView: WKWebView, offerSuppress: Bool,
                      suppressed: @escaping () -> Void) -> Bool {
        guard let host = presenter(for: webView) else { return false }
        if offerSuppress {
            alert.addAction(UIAlertAction(title: "Don't Show More from This Page", style: .destructive) { _ in suppressed() })
        }
        host.present(alert, animated: true)
        return true
    }

    func alert(title: String, message: String, in webView: WKWebView, offerSuppress: Bool,
               completion: @escaping (Bool) -> Void) -> Bool {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in completion(false) })
        return show(alert, in: webView, offerSuppress: offerSuppress) { completion(true) }
    }

    func confirm(title: String, message: String, in webView: WKWebView, offerSuppress: Bool,
                 completion: @escaping (Bool, Bool) -> Void) -> Bool {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel) { _ in completion(false, false) })
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in completion(true, false) })
        return show(alert, in: webView, offerSuppress: offerSuppress) { completion(false, true) }
    }

    func prompt(title: String, message: String, defaultText: String?, in webView: WKWebView, offerSuppress: Bool,
                completion: @escaping (String?, Bool) -> Void) -> Bool {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addTextField { $0.text = defaultText }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel) { _ in completion(nil, false) })
        alert.addAction(UIAlertAction(title: "OK", style: .default) { [weak alert] _ in
            completion(alert?.textFields?.first?.text ?? "", false)
        })
        return show(alert, in: webView, offerSuppress: offerSuppress) { completion(nil, true) }
    }

    func credentials(host: String, secure: Bool, in webView: WKWebView,
                     completion: @escaping ((user: String, password: String)?) -> Void) -> Bool {
        let alert = UIAlertController(
            title: "Sign in to \(host)",
            message: secure ? "This site is asking for a username and password."
                            : "This site is asking for a username and password over a connection that does not protect them.",
            preferredStyle: .alert)
        alert.addTextField { $0.placeholder = "Username"; $0.textContentType = .username; $0.autocapitalizationType = .none }
        alert.addTextField { $0.placeholder = "Password"; $0.textContentType = .password; $0.isSecureTextEntry = true }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel) { _ in completion(nil) })
        alert.addAction(UIAlertAction(title: "Sign In", style: .default) { [weak alert] _ in
            completion((alert?.textFields?[0].text ?? "", alert?.textFields?[1].text ?? ""))
        })
        guard let presenter = presenter(for: webView) else { return false }
        presenter.present(alert, animated: true)
        return true
    }

    func confirmExternalOpen(_ url: URL, scheme: String, pageHost: String?, in webView: WKWebView) {
        let alert = UIAlertController(
            title: "Open in Another App?",
            message: "\(pageHost ?? "This page") wants to open a \(scheme): link in another app.",
            preferredStyle: .alert)
        // Cancel first and bold: a stray tap must not launch another app.
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Open", style: .default) { _ in UIApplication.shared.open(url) })
        presenter(for: webView)?.present(alert, animated: true)
    }

    func print(_ webView: WKWebView) {
        let controller = UIPrintInteractionController.shared
        let info = UIPrintInfo(dictionary: nil)
        info.outputType = .general
        info.jobName = webView.title ?? "IcyGlobe"
        controller.printInfo = info
        controller.printFormatter = webView.viewPrintFormatter()
        controller.present(animated: true)
    }
}
