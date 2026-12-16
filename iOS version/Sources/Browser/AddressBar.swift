import SwiftUI

/// The address bar: the site's name while you browse, the full address while
/// you edit, with the shield, saved-password key and Read Page Aloud beside it.
struct AddressBar: View {
    @Bindable var model: BrowserViewModel
    var focus: FocusState<Bool>.Binding
    @State private var selection: TextSelection?

    var body: some View {
        let tab = model.selectedTab
        let editing = focus.wrappedValue

        HStack(spacing: 6) {
            if !editing { ShieldButton(model: model) }

            ZStack(alignment: .leading) {
                TextField("Search or enter website", text: $model.omniboxText, selection: $selection)
                    .focused(focus)
                    .keyboardType(.webSearch)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .submitLabel(.go)
                    .onSubmit { model.submitOmnibox(); focus.wrappedValue = false }
                    .onChange(of: model.omniboxText) { _, _ in model.suggestionIndex = nil }
                    .opacity(editing ? 1 : 0)
                    .accessibilityLabel("Address")

                if !editing {
                    // At rest, like Safari: the site's name, centred; a tap edits the address.
                    Button { focus.wrappedValue = true } label: {
                        HStack(spacing: 5) {
                            transportIcon(tab: tab)
                            Text(restingTitle(tab))
                                .lineLimit(1).truncationMode(.middle)
                                .foregroundStyle(tab?.url == nil ? .secondary : .primary)
                        }
                        .frame(maxWidth: .infinity)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(tab?.url == nil ? "Search or enter website" : "Address, \(restingTitle(tab))")
                }
            }
            .font(.system(size: 16))

            if editing {
                if !model.omniboxText.isEmpty {
                    Button { model.omniboxText = "" } label: {
                        Image(systemName: "xmark.circle.fill").foregroundStyle(.tertiary)
                    }
                    .buttonStyle(.plain).accessibilityLabel("Clear")
                }
            } else if let tab {
                if !tab.blockedPopups.isEmpty { PopupMenu(tab: tab, model: model) }
                if !tab.availableLogins.isEmpty { KeyMenu(tab: tab) }
                ReadAloudButton(model: model, reader: model.reader)
                if tab.url != nil {
                    Button { tab.isLoading ? tab.stop() : tab.reload() } label: {
                        Image(systemName: tab.isLoading ? "xmark" : "arrow.clockwise")
                            .font(.system(size: 15, weight: .medium))
                            .frame(width: 30, height: 30).contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(tab.isLoading ? "Stop" : "Reload")
                    .keyboardShortcut("r", modifiers: .command)
                }
            }
        }
        .padding(.leading, 6).padding(.trailing, 8)
        .frame(height: 44)
        .iceGlass(Capsule(), tint: model.isPrivateWindow ? .purple : Theme.ice, strength: editing ? 1.6 : 0.9)
        .overlay(
            Capsule().strokeBorder(
                LinearGradient(colors: [Theme.aurora, Theme.ice, Theme.iceDeep], startPoint: .leading, endPoint: .trailing),
                lineWidth: editing ? 1.5 : 0)
        )
        .overlay(alignment: .bottom) { LoadingLine(tab: tab).padding(.horizontal, 18) }
        .onChange(of: editing) { _, nowEditing in
            model.isOmniboxFocused = nowEditing
            if nowEditing {
                // Like every browser: editing selects the whole address, so typing replaces it.
                model.omniboxText = tab?.url?.absoluteString ?? model.omniboxText
                let text = model.omniboxText
                DispatchQueue.main.async { selection = TextSelection(range: text.startIndex..<text.endIndex) }
            } else {
                model.cancelOmniboxEdit()
            }
        }
        .animation(.easeOut(duration: 0.18), value: editing)
    }

    private func restingTitle(_ tab: Tab?) -> String {
        guard let url = tab?.url else { return "Search or enter website" }
        let host = url.host() ?? url.absoluteString
        return host.hasPrefix("www.") ? String(host.dropFirst(4)) : host
    }

    @ViewBuilder
    private func transportIcon(tab: Tab?) -> some View {
        switch tab?.url?.scheme?.lowercased() {
        case "https":
            Image(systemName: "lock.fill").font(.system(size: 11)).foregroundStyle(Theme.iceAccent)
                .accessibilityLabel("Encrypted connection")
        case "http":
            Image(systemName: "lock.open.fill").font(.system(size: 11)).foregroundStyle(Theme.warning)
                .accessibilityLabel("Not encrypted")
        default:
            Image(systemName: "magnifyingglass").font(.system(size: 13)).foregroundStyle(.tertiary)
        }
    }
}

/// A thin progress line along the bottom of the address bar.
private struct LoadingLine: View {
    let tab: Tab?

    var body: some View {
        if let tab, tab.isLoading {
            GeometryReader { proxy in
                Capsule()
                    .fill(LinearGradient(colors: [Theme.iceDeep, Theme.ice, Theme.aurora], startPoint: .leading, endPoint: .trailing))
                    .frame(width: proxy.size.width * max(0.08, tab.estimatedProgress), height: 2)
                    .animation(.easeOut(duration: 0.25), value: tab.estimatedProgress)
            }
            .frame(height: 2)
            .allowsHitTesting(false)
        }
    }
}

/// The shield: how much was blocked here, and the way into the per-site switches.
private struct ShieldButton: View {
    @Bindable var model: BrowserViewModel

    var body: some View {
        let relaxed = model.isSiteRelaxed
        let count = model.selectedTab?.blockedEstimate ?? 0
        Button { model.showSitePanel = true } label: {
            HStack(spacing: 3) {
                Image(systemName: relaxed ? "shield.slash.fill" : "shield.lefthalf.filled")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(relaxed ? Theme.warning : Theme.iceAccent)
                if count > 0 {
                    Text("\(count)")
                        .font(.system(size: 12, weight: .semibold, design: .rounded)).monospacedDigit()
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, 6)
            .frame(minWidth: 34, minHeight: 34)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(relaxed ? "Protections relaxed on this site" : "Protections, \(count) blocked")
        .keyboardShortcut("p", modifiers: [.command, .option])
        .popover(isPresented: $model.showSitePanel) {
            ScrollView { SitePanel(model: model) }
                .presentationDetents([.medium, .large])
                .presentationCompactAdaptation(.sheet)
        }
    }
}

/// Read Page Aloud: start, pause and resume in one button; hold it to stop.
private struct ReadAloudButton: View {
    let model: BrowserViewModel
    let reader: PageReader

    var body: some View {
        Button { model.toggleReadAloud() } label: {
            Group {
                if reader.state == .starting {
                    ProgressView()
                } else {
                    Image(systemName: symbol)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(reader.isActive ? AnyShapeStyle(Theme.iceGradient) : AnyShapeStyle(.secondary))
                }
            }
            .frame(width: 30, height: 30).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(reader.state == .starting || (!reader.isActive && model.selectedTab?.url == nil))
        .contextMenu {
            if reader.isActive { Button("Stop Reading", systemImage: "stop.fill") { reader.stop() } }
        }
        .accessibilityLabel(label)
        .keyboardShortcut("r", modifiers: [.command, .option])
    }

    private var symbol: String {
        switch reader.state {
        case .reading: "pause.fill"
        case .paused: "play.fill"
        case .idle, .starting: "speaker.wave.2"
        }
    }

    private var label: String {
        switch reader.state {
        case .reading: "Pause reading"
        case .paused: "Resume reading"
        case .starting: "Getting ready to read"
        case .idle: "Read page aloud"
        }
    }
}

/// The key: fills a saved sign-in for this site, only when you choose one.
private struct KeyMenu: View {
    let tab: Tab
    @Environment(\.openAppSettings) private var openAppSettings

    var body: some View {
        Menu {
            ForEach(tab.availableLogins) { login in
                Button("Fill \(login.username.isEmpty ? "Password" : login.username)", systemImage: "key.fill") {
                    Task { await tab.fill(login) }
                }
            }
            Divider()
            Button("Manage Passwords…", systemImage: "gearshape") { openAppSettings() }
        } label: {
            Image(systemName: "key.fill")
                .font(.system(size: 14))
                .foregroundStyle(Theme.iceAccent)
                .frame(width: 30, height: 30).contentShape(Rectangle())
        }
        .accessibilityLabel("Fill a saved password")
    }
}

/// Pop-ups the site opened without asking, offered back one by one.
private struct PopupMenu: View {
    let tab: Tab
    let model: BrowserViewModel

    var body: some View {
        Menu {
            Section("Blocked pop-ups") {
                ForEach(tab.blockedPopups, id: \.self) { url in
                    Button(url.host() ?? url.absoluteString) {
                        tab.blockedPopups.removeAll { $0 == url }
                        model.openTab(url: url, inBackground: false, isPrivate: tab.isPrivate)
                    }
                }
            }
            Button("Dismiss", role: .destructive) { tab.blockedPopups.removeAll() }
        } label: {
            Image(systemName: "rectangle.stack.badge.minus")
                .font(.system(size: 14))
                .foregroundStyle(Theme.warning)
                .frame(width: 30, height: 30).contentShape(Rectangle())
        }
        .accessibilityLabel("\(tab.blockedPopups.count) pop-ups blocked")
    }
}

/// Address suggestions from your own history and bookmarks.
struct SuggestionsList: View {
    let model: BrowserViewModel

    var body: some View {
        let suggestions = model.suggestions
        if !suggestions.isEmpty {
            VStack(spacing: 0) {
                ForEach(suggestions) { suggestion in
                    Button { model.open(suggestion) } label: {
                        HStack(spacing: 10) {
                            Image(systemName: suggestion.isBookmark ? "star.fill" : "clock")
                                .foregroundStyle(suggestion.isBookmark ? Theme.warning : .secondary)
                                .frame(width: 20)
                            VStack(alignment: .leading, spacing: 1) {
                                Text(suggestion.title.isEmpty ? suggestion.url.absoluteString : suggestion.title).lineLimit(1)
                                Text(suggestion.url.host() ?? suggestion.url.absoluteString)
                                    .font(.caption).foregroundStyle(.secondary).lineLimit(1)
                            }
                            Spacer(minLength: 0)
                        }
                        .padding(.horizontal, 14).padding(.vertical, 9)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    if suggestion.id != suggestions.last?.id { Divider().padding(.leading, 44) }
                }
            }
            // Opaque enough that the page behind never shows through the text.
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
            .iceGlass(RoundedRectangle(cornerRadius: 16), tint: Theme.ice, strength: 0.8)
            .padding(.horizontal, 10)
        }
    }
}
