import XCTest
import WebKit
@testable import IcyGlobe

/// Which of IcyGlobe's defaults costs the Speedometer 3 score: the same benchmark
/// in a stock web view, with only the JIT removed, with every protection but the
/// JIT left on, and with the app's defaults.
/// Network-dependent and several minutes long: `TEST_RUNNER_IW_SPEEDOMETER=1`.
@MainActor
final class SpeedometerProbe: XCTestCase {

    override func setUpWithError() throws {
        try XCTSkipUnless(ProcessInfo.processInfo.environment["IW_SPEEDOMETER"] == "1")
    }

    private func policy(_ hardening: JavaScriptHardening) -> ResolvedSitePolicy {
        ResolvedSitePolicy(blockAds: true, httpsOnly: true, javaScript: true, resistFingerprinting: true,
                           blockThirdPartyCookies: true, javaScriptHardening: hardening, isCustomised: false)
    }

    private func score(_ name: String, _ configuration: WKWebViewConfiguration) async throws -> Double {
        // Speedometer paces itself with animation frames, so the view must be on screen.
        let window = NSWindow(contentRect: NSRect(x: 40, y: 40, width: 1100, height: 800),
                              styleMask: [.titled], backing: .buffered, defer: false)
        window.title = "Speedometer probe: \(name)"
        window.level = .floating
        let webView = WebViewFactory.makeWebView(configuration: configuration)
        window.contentView = webView
        window.orderFrontRegardless()
        defer { window.orderOut(nil) }

        let iterations = ProcessInfo.processInfo.environment["IW_SPEEDOMETER_ITERATIONS"] ?? "4"
        let url = URL(string: "https://browserbench.org/Speedometer3.0/?startAutomatically=true&iterationCount=\(iterations)")!
        webView.load(URLRequest(url: url))
        let deadline = Date().addingTimeInterval(900)
        while Date() < deadline {
            try await Task.sleep(for: .seconds(3))
            let text = try? await webView.evaluateJavaScript(
                "location.hash === '#summary' ? document.getElementById('result-number').textContent : ''") as? String
            if let text, let value = Double(text), value > 0 {
                print("SPEEDOMETER \(name): \(value)")
                return value
            }
        }
        throw XCTSkip("Speedometer did not finish for \(name)")
    }

    func testWhereTheScoreGoes() async throws {
        let engine = BlockingEngine(settings: BrowserSettings())
        await engine.start()
        guard case .ready = engine.state else { throw XCTSkip("engine not ready: \(engine.state)") }

        let stock = WKWebViewConfiguration()
        stock.websiteDataStore = .nonPersistent()

        let noJIT = WKWebViewConfiguration()
        noJIT.websiteDataStore = .nonPersistent()
        var onlyHardened = ResolvedSitePolicy.permissive
        onlyHardened.javaScriptHardening = .hardened
        WebViewFactory.apply(onlyHardened, to: noJIT.defaultWebpagePreferences)

        func app(_ hardening: JavaScriptHardening) -> WKWebViewConfiguration {
            let p = policy(hardening)
            return WebViewFactory.makeConfiguration(profile: .makePrivate(), policy: p, ruleLists: engine.lists(for: p),
                                                    messageHandler: nil, topLevelURL: URL(string: "https://browserbench.org/"))
        }

        var results: [(String, Double)] = []
        for (name, configuration) in [("stock WebKit", stock), ("stock, JIT off", noJIT),
                                      ("IcyGlobe, Full speed", app(.standard)), ("IcyGlobe default", app(.hardened))] {
            results.append((name, try await score(name, configuration)))
        }
        print("SPEEDOMETER SUMMARY " + results.map { "\($0.0)=\($0.1)" }.joined(separator: "; "))
    }
}
