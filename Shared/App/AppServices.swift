import Foundation
import Observation

/// App-wide singletons shared by every window.
@MainActor
@Observable
final class AppServices {
    let settings = BrowserSettings()
    let policyStore = SitePolicyStore()
    let blocking: BlockingEngine
    let downloads = DownloadManager()
    let library = BrowsingLibrary.persistent()
    #if DIRECT_DISTRIBUTION
    /// Sparkle updates from GitHub (the App Store edition is updated by the App Store).
    let updates = Updates()
    #endif
    private var sessionRestoreClaimed = false

    func claimSessionRestore() -> Bool {
        defer { sessionRestoreClaimed = true }
        return !sessionRestoreClaimed
    }
    /// The focused window's model, so menu commands act on the right window.
    weak var activeBrowser: BrowserViewModel?
    private var windows: [WeakBrowser] = []

    private struct WeakBrowser { weak var model: BrowserViewModel? }

    /// macOS says memory is running low: free background tabs right away
    /// instead of waiting for their idle timers.
    private var memoryPressure: DispatchSourceMemoryPressure?

    private func watchMemoryPressure() {
        let source = DispatchSource.makeMemoryPressureSource(eventMask: [.warning, .critical], queue: .main)
        source.setEventHandler { [weak self] in
            MainActor.assumeIsolated { self?.relieveMemoryPressure() }
        }
        source.resume()
        memoryPressure = source
    }

    func relieveMemoryPressure() {
        windows.compactMap(\.model).forEach { $0.relieveMemoryPressure() }
    }

    func register(_ browser: BrowserViewModel) {
        windows.removeAll { $0.model == nil || $0.model === browser }
        windows.append(WeakBrowser(model: browser))
    }

    /// A global setting changed: every open window's tabs must pick it up, not
    /// just the frontmost one.
    func reapplyEverywhere() {
        windows.removeAll { $0.model == nil }
        windows.forEach { $0.model?.reapplyGlobalPolicy() }
    }

    static weak var shared: AppServices?

    init() {
        blocking = BlockingEngine(settings: settings)
        Self.shared = self
        settings.applyAppearance()
        watchMemoryPressure()
        Task { await blocking.start() }
    }
}
