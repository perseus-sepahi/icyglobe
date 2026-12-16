import AppKit
import WebKit

/// The Mac's tab prompts: sheets on the tab's own window, so a dialog is
/// visibly attached to the page that asked.
@MainActor
struct MacTabPrompts: TabPromptPresenter {

    private func sheet(_ alert: NSAlert, in webView: WKWebView, offerSuppress: Bool,
                       completion: @escaping (NSApplication.ModalResponse, Bool) -> Void) -> Bool {
        guard let window = webView.window else { return false }
        if offerSuppress {
            alert.showsSuppressionButton = true
            alert.suppressionButton?.title = "Don't show more dialogs from this page"
        }
        alert.beginSheetModal(for: window) { response in
            completion(response, alert.suppressionButton?.state == .on)
        }
        return true
    }

    func alert(title: String, message: String, in webView: WKWebView, offerSuppress: Bool,
               completion: @escaping (Bool) -> Void) -> Bool {
        let alert = NSAlert(); alert.messageText = title; alert.informativeText = message
        alert.addButton(withTitle: "OK")
        return sheet(alert, in: webView, offerSuppress: offerSuppress) { completion($1) }
    }

    func confirm(title: String, message: String, in webView: WKWebView, offerSuppress: Bool,
                 completion: @escaping (Bool, Bool) -> Void) -> Bool {
        let alert = NSAlert(); alert.messageText = title; alert.informativeText = message
        alert.addButton(withTitle: "OK"); alert.addButton(withTitle: "Cancel")
        return sheet(alert, in: webView, offerSuppress: offerSuppress) { completion($0 == .alertFirstButtonReturn, $1) }
    }

    func prompt(title: String, message: String, defaultText: String?, in webView: WKWebView, offerSuppress: Bool,
                completion: @escaping (String?, Bool) -> Void) -> Bool {
        let alert = NSAlert(); alert.messageText = title; alert.informativeText = message
        let field = NSTextField(frame: NSRect(x: 0, y: 0, width: 280, height: 24)); field.stringValue = defaultText ?? ""
        alert.accessoryView = field; alert.addButton(withTitle: "OK"); alert.addButton(withTitle: "Cancel")
        alert.window.initialFirstResponder = field
        return sheet(alert, in: webView, offerSuppress: offerSuppress) {
            completion($0 == .alertFirstButtonReturn ? field.stringValue : nil, $1)
        }
    }

    func credentials(host: String, secure: Bool, in webView: WKWebView,
                     completion: @escaping ((user: String, password: String)?) -> Void) -> Bool {
        guard let window = webView.window else { return false }
        let alert = NSAlert()
        alert.messageText = "Sign in to \(host)"
        alert.informativeText = secure
            ? "This site is asking for a username and password."
            : "This site is asking for a username and password over a connection that does not protect them."
        let user = NSTextField(frame: NSRect(x: 0, y: 30, width: 260, height: 24)); user.placeholderString = "Username"
        let pass = NSSecureTextField(frame: NSRect(x: 0, y: 0, width: 260, height: 24)); pass.placeholderString = "Password"
        let stack = NSView(frame: NSRect(x: 0, y: 0, width: 260, height: 54)); stack.addSubview(user); stack.addSubview(pass)
        alert.accessoryView = stack
        alert.addButton(withTitle: "Sign In"); alert.addButton(withTitle: "Cancel")
        alert.window.initialFirstResponder = user
        alert.beginSheetModal(for: window) { response in
            completion(response == .alertFirstButtonReturn ? (user.stringValue, pass.stringValue) : nil)
        }
        return true
    }

    func confirmExternalOpen(_ url: URL, scheme: String, pageHost: String?, in webView: WKWebView) {
        let appName = NSWorkspace.shared.urlForApplication(toOpen: url)
            .map { FileManager.default.displayName(atPath: $0.path) }
        guard let appName else { return } // nothing handles it; nothing to ask
        let alert = NSAlert()
        alert.messageText = "Open \(appName)?"
        alert.informativeText = "\(pageHost ?? "This page") wants to open a \(scheme): link in \(appName)."
        alert.addButton(withTitle: "Open")
        alert.addButton(withTitle: "Cancel")
        alert.alertStyle = .warning
        // Cancel is the default: a stray Return must not launch another app.
        alert.buttons[0].keyEquivalent = ""
        alert.buttons[1].keyEquivalent = "\r"
        if alert.runModal() == .alertFirstButtonReturn {
            NSWorkspace.shared.open(url)
        }
    }

    func print(_ webView: WKWebView) {
        guard let window = webView.window else { return }
        let operation = webView.printOperation(with: NSPrintInfo.shared)
        operation.view?.frame = webView.bounds
        operation.runModal(for: window, delegate: nil, didRun: nil, contextInfo: nil)
    }
}
