import SwiftUI
import WebKit

/// Hosts whichever tab's web view is current.
///
/// One stable container swaps its single child, so switching tabs moves the
/// live `WKWebView` instead of rebuilding it: no reload, no flash. It is also
/// where the window learns to notice real taps (`UserInput`).
struct WebViewContainer: UIViewRepresentable {
    let tab: Tab

    func makeUIView(context: Context) -> ContainerView {
        let view = ContainerView()
        view.show(tab.wake())
        return view
    }

    func updateUIView(_ view: ContainerView, context: Context) {
        view.show(tab.wake())
    }

    final class ContainerView: UIView {
        private weak var current: WKWebView?

        func show(_ webView: WKWebView) {
            if current === webView, webView.superview === self { return }
            // While WebKit has the view in its own full-screen presentation, leave it.
            if current === webView, webView.superview != nil { return }
            if current?.superview === self { current?.removeFromSuperview() }
            webView.frame = bounds
            webView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            addSubview(webView)
            current = webView
        }

        override func didMoveToWindow() {
            super.didMoveToWindow()
            if let window { UserInput.install(on: window) }
        }
    }
}
