import SwiftUI

/// One window's browsers. Like the Mac's private windows, private browsing is a
/// separate browser with its own throwaway data store and history, so nothing
/// private ever mixes with the normal tabs. It is created the first time you
/// switch to it and thrown away, with everything in it, by "Close All Private Tabs".
struct BrowserScene: View {
    @Environment(AppServices.self) private var services
    @State private var normal: BrowserViewModel?
    @State private var privateBrowser: BrowserViewModel?
    @State private var showingPrivate = false

    var body: some View {
        Group {
            if let current = showingPrivate ? privateBrowser : normal {
                BrowserScreen(model: current, isShowingPrivate: $showingPrivate, endPrivateBrowsing: endPrivateBrowsing)
                    .id(ObjectIdentifier(current))
            } else {
                IceBackdrop().ignoresSafeArea()
            }
        }
        .onAppear {
            guard normal == nil else { return }
            normal = makeBrowser(isPrivate: false)
        }
        .onChange(of: showingPrivate) { _, wantsPrivate in
            if wantsPrivate, privateBrowser == nil { privateBrowser = makeBrowser(isPrivate: true) }
            services.activeBrowser = wantsPrivate ? privateBrowser : normal
        }
    }

    /// Closes every private tab and forgets the private browser: its cookies,
    /// cache and history were only ever in memory.
    private func endPrivateBrowsing() {
        guard let browser = privateBrowser else { return }
        browser.reader.stop()
        browser.tabs.forEach { $0.discard() }
        showingPrivate = false
        privateBrowser = nil
    }

    private func makeBrowser(isPrivate: Bool) -> BrowserViewModel {
        let browser = BrowserViewModel(
            settings: services.settings,
            policyStore: services.policyStore,
            blocking: services.blocking,
            downloads: services.downloads,
            isPrivate: isPrivate,
            library: services.library,
            // Only the first window restores last time's tabs; later ones start fresh.
            restoreSession: !isPrivate && services.claimSessionRestore()
        )
        services.register(browser)
        services.activeBrowser = browser
        return browser
    }
}
