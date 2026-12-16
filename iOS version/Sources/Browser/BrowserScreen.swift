import SwiftUI

/// The browser for one window: on iPhone the address bar and toolbar sit at
/// the bottom, like Safari on iPhone; on iPad (and wide windows) a tab strip
/// and toolbar run along the top.
struct BrowserScreen: View {
    @Bindable var model: BrowserViewModel
    @Binding var isShowingPrivate: Bool
    let endPrivateBrowsing: () -> Void

    @Environment(\.horizontalSizeClass) private var sizeClass
    @FocusState private var addressFocused: Bool
    @State private var sheet: BrowserSheet?
    @State private var showTabs = false

    private var compact: Bool { sizeClass == .compact }

    var body: some View {
        VStack(spacing: 0) {
            if !compact {
                PadTabStrip(model: model, showTabs: $showTabs)
                PadToolbar(model: model, addressFocused: $addressFocused, sheet: $sheet, showTabs: $showTabs,
                           isShowingPrivate: $isShowingPrivate)
                if addressFocused { SuggestionsList(model: model).padding(.bottom, 6) }
            }
            if let tab = model.selectedTab, let offer = tab.passwordOffer {
                PasswordSaveBar(tab: tab, offer: offer)
            }
            ZStack(alignment: .bottom) {
                page
                if compact, addressFocused { SuggestionsList(model: model).padding(.bottom, 8) }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            if compact {
                VStack(spacing: 8) {
                    AddressBar(model: model, focus: $addressFocused)
                        .padding(.horizontal, 12)
                    if !addressFocused {
                        PhoneToolbar(model: model, sheet: $sheet, showTabs: $showTabs, isShowingPrivate: $isShowingPrivate)
                    }
                }
                .padding(.top, 8).padding(.bottom, addressFocused ? 8 : 0)
                .background(chrome.ignoresSafeArea(edges: .bottom))
            }
        }
        .background(alignment: .top) { if !compact { chrome.ignoresSafeArea(edges: .top) } }
        // Behind the status bar and the New Tab page: the same glacier.
        .background(IceBackdrop(privateTint: model.isPrivateWindow).ignoresSafeArea())
        .environment(\.openAppSettings) { sheet = .settings }
        .environment(\.focusAddressBar) { addressFocused = true }
        .sheet(item: $sheet) { which in
            BrowserSheetContent(which: which, model: model)
                .environment(\.openAppSettings) { sheet = .settings }
        }
        .fullScreenCover(isPresented: $showTabs) {
            TabOverview(model: model, isShowingPrivate: $isShowingPrivate,
                        endPrivateBrowsing: endPrivateBrowsing, focusAddress: { addressFocused = true })
        }
        .onChange(of: model.showAssistant) { _, show in if show { sheet = .assistant; model.showAssistant = false } }
        .onChange(of: model.isOmniboxFocused) { _, focused in if focused != addressFocused { addressFocused = focused } }
        // Choosing another tab ends editing the address, as in Safari.
        .onChange(of: model.selectedTabID) { _, _ in
            if model.selectedTab?.url != nil { addressFocused = false }
        }
    }

    @ViewBuilder
    private var page: some View {
        if let tab = model.selectedTab {
            if let issue = tab.securityIssue {
                SecurityInterstitial(issue: issue, tab: tab, model: model)
            } else if tab.url == nil {
                NewTabPage(model: model)
                    .contentShape(Rectangle())
                    .onTapGesture { addressFocused = false }
            } else {
                WebViewContainer(tab: tab)
                    .id(tab.id)
                    .ignoresSafeArea(.container, edges: compact ? [] : .bottom)
            }
        }
    }

    /// The glass behind the bars. Private browsing runs a violet frost, as on the Mac.
    private var chrome: some View {
        ZStack {
            Rectangle().fill(.bar)
            LinearGradient(colors: [(model.isPrivateWindow ? Color.purple : Theme.chromeTint).opacity(0.35),
                                    (model.isPrivateWindow ? Color.indigo : Theme.chromeTintLow).opacity(0.25)],
                           startPoint: .top, endPoint: .bottom)
        }
    }
}

// MARK: - Sheets

enum BrowserSheet: String, Identifiable {
    case settings, history, bookmarks, downloads, assistant
    var id: String { rawValue }
}

private struct BrowserSheetContent: View {
    let which: BrowserSheet
    let model: BrowserViewModel

    var body: some View {
        switch which {
        case .settings: SettingsSheet()
        case .history: HistoryList(model: model)
        case .bookmarks: BookmarksList(model: model)
        case .downloads: DownloadsList(downloads: model.downloads)
        case .assistant:
            AssistantPanel(model: model)
                .presentationDetents([.medium, .large])
                .presentationBackgroundInteraction(.enabled(upThrough: .medium))
        }
    }
}

// MARK: - The "More" menu, shared by both layouts

struct MoreMenu<MenuLabel: View>: View {
    @Bindable var model: BrowserViewModel
    @Environment(\.focusAddressBar) private var focusAddressBar
    @Binding var sheet: BrowserSheet?
    @Binding var isShowingPrivate: Bool
    @ViewBuilder var label: MenuLabel

    var body: some View {
        let tab = model.selectedTab
        Menu {
            Section {
                Button("New Tab", systemImage: "plus.square.on.square") {
                    model.openTab(url: nil, inBackground: false)
                    focusAddressBar()
                }
                    .keyboardShortcut("t", modifiers: .command)
                Button(isShowingPrivate ? "Leave Private Browsing" : "Private Browsing", systemImage: "hand.raised") {
                    isShowingPrivate.toggle()
                }
                .keyboardShortcut("n", modifiers: [.command, .shift])
                Button("Reopen Closed Tab", systemImage: "arrow.uturn.backward") { model.reopenClosedTab() }
                    .keyboardShortcut("t", modifiers: [.command, .shift])
            }
            if let tab, let url = tab.url {
                Section {
                    if !model.isPrivateWindow {
                        let saved = model.library.isBookmarked(url)
                        Button(saved ? "Remove Bookmark" : "Add Bookmark", systemImage: saved ? "star.slash" : "star") {
                            model.toggleBookmark()
                        }
                        .keyboardShortcut("d", modifiers: .command)
                    }
                    Button("Find on Page", systemImage: "doc.text.magnifyingglass") {
                        tab.webView?.findInteraction?.presentFindNavigator(showingReplace: false)
                    }
                    .keyboardShortcut("f", modifiers: .command)
                    Button("Ask About This Page", systemImage: "sparkles") { sheet = .assistant }
                        .keyboardShortcut("a", modifiers: [.command, .option])
                    Button("Print", systemImage: "printer") { tab.printPage() }
                        .keyboardShortcut("p", modifiers: .command)
                    ShareLink(item: url) { Label("Share", systemImage: "square.and.arrow.up") }
                }
            }
            Section {
                Button("Bookmarks", systemImage: "book") { sheet = .bookmarks }
                if !model.isPrivateWindow {
                    Button("History", systemImage: "clock") { sheet = .history }
                        .keyboardShortcut("y", modifiers: .command)
                }
                Button("Downloads", systemImage: "arrow.down.circle") { sheet = .downloads }
                Button("Settings", systemImage: "gearshape") { sheet = .settings }
                    .keyboardShortcut(",", modifiers: .command)
            }
        } label: {
            label
        }
        .accessibilityLabel("More")
    }
}

extension EnvironmentValues {
    /// Puts the cursor in the address bar, as Safari does for a new tab.
    @Entry var focusAddressBar: @MainActor () -> Void = {}
}
