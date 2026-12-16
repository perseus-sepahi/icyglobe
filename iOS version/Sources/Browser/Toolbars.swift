import SwiftUI

/// iPhone: Back, Forward, Share, More, Tabs, under the address bar.
struct PhoneToolbar: View {
    @Bindable var model: BrowserViewModel
    @Binding var sheet: BrowserSheet?
    @Binding var showTabs: Bool
    @Binding var isShowingPrivate: Bool

    var body: some View {
        let tab = model.selectedTab
        HStack {
            barButton("chevron.backward", "Back", enabled: tab?.canGoBack == true) { tab?.goBack() }
            Spacer()
            barButton("chevron.forward", "Forward", enabled: tab?.canGoForward == true) { tab?.goForward() }
            Spacer()
            if let url = tab?.url {
                ShareLink(item: url) { icon("square.and.arrow.up") }.accessibilityLabel("Share")
            } else {
                icon("square.and.arrow.up").foregroundStyle(.tertiary)
            }
            Spacer()
            MoreMenu(model: model, sheet: $sheet, isShowingPrivate: $isShowingPrivate) { icon("ellipsis.circle") }
            Spacer()
            TabsButton(model: model) { showTabs = true }
        }
        .padding(.horizontal, 22)
        .frame(height: 44)
    }

    private func barButton(_ symbol: String, _ label: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) { icon(symbol) }
            .disabled(!enabled)
            .accessibilityLabel(label)
    }

    private func icon(_ symbol: String) -> some View {
        Image(systemName: symbol)
            .font(.system(size: 19, weight: .regular))
            .frame(width: 44, height: 44)
            .contentShape(Rectangle())
    }
}

/// The tab count in a rounded square, like Safari's tab button.
struct TabsButton: View {
    let model: BrowserViewModel
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text("\(model.tabs.count)")
                .font(.system(size: 12, weight: .semibold, design: .rounded)).monospacedDigit()
                .frame(width: 22, height: 22)
                .overlay(RoundedRectangle(cornerRadius: 5).strokeBorder(.primary, lineWidth: 1.6))
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .accessibilityLabel("Tabs, \(model.tabs.count) open")
        .keyboardShortcut("\\", modifiers: [.command, .shift])
    }
}

/// iPad: Back, Forward, the address bar, the assistant, More and Tabs.
struct PadToolbar: View {
    @Bindable var model: BrowserViewModel
    var addressFocused: FocusState<Bool>.Binding
    @Binding var sheet: BrowserSheet?
    @Binding var showTabs: Bool
    @Binding var isShowingPrivate: Bool

    var body: some View {
        let tab = model.selectedTab
        HStack(spacing: 4) {
            barButton("chevron.backward", "Back", enabled: tab?.canGoBack == true) { tab?.goBack() }
                .keyboardShortcut("[", modifiers: .command)
            barButton("chevron.forward", "Forward", enabled: tab?.canGoForward == true) { tab?.goForward() }
                .keyboardShortcut("]", modifiers: .command)
            AddressBar(model: model, focus: addressFocused)
                .frame(maxWidth: 760)
                .padding(.horizontal, 8)
            barButton("sparkles", "Ask about this page", enabled: tab?.url != nil) { sheet = .assistant }
            if let url = tab?.url {
                ShareLink(item: url) { icon("square.and.arrow.up") }.accessibilityLabel("Share")
            }
            MoreMenu(model: model, sheet: $sheet, isShowingPrivate: $isShowingPrivate) { icon("ellipsis.circle") }
            TabsButton(model: model) { showTabs = true }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        // ⌘L focuses the address bar, as on the Mac.
        .background {
            Button("") { addressFocused.wrappedValue = true }
                .keyboardShortcut("l", modifiers: .command).hidden()
        }
    }

    private func barButton(_ symbol: String, _ label: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) { icon(symbol) }
            .disabled(!enabled)
            .accessibilityLabel(label)
    }

    private func icon(_ symbol: String) -> some View {
        Image(systemName: symbol)
            .font(.system(size: 18))
            .frame(width: 40, height: 40)
            .contentShape(Rectangle())
    }
}

/// iPad: a strip of tabs along the top, with a + at the end.
struct PadTabStrip: View {
    @Bindable var model: BrowserViewModel
    @Binding var showTabs: Bool
    @Environment(\.focusAddressBar) private var focusAddressBar

    var body: some View {
        HStack(spacing: 6) {
            ScrollViewReader { proxy in
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(model.tabs) { tab in
                            chip(tab).id(tab.id)
                        }
                    }
                    .padding(.horizontal, 8)
                }
                .onChange(of: model.selectedTabID) { _, id in withAnimation { proxy.scrollTo(id) } }
            }
            Button { model.openTab(url: nil, inBackground: false); focusAddressBar() } label: {
                Image(systemName: "plus").font(.system(size: 16, weight: .medium))
                    .frame(width: 36, height: 32).contentShape(Rectangle())
            }
            .accessibilityLabel("New tab")
            .padding(.trailing, 8)
        }
        .frame(height: 40)
        // ⌘W closes the tab; ⌘⇧] and ⌘⇧[ move between tabs, as on the Mac.
        .background {
            Group {
                Button("") { model.closeSelectedTab() }.keyboardShortcut("w", modifiers: .command)
                Button("") { model.selectTab(offset: 1) }.keyboardShortcut("]", modifiers: [.command, .shift])
                Button("") { model.selectTab(offset: -1) }.keyboardShortcut("[", modifiers: [.command, .shift])
            }
            .hidden()
        }
    }

    private func chip(_ tab: Tab) -> some View {
        let selected = tab.id == model.selectedTabID
        return HStack(spacing: 6) {
            Text(tab.displayTitle)
                .font(.system(size: 13, weight: selected ? .semibold : .regular))
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button { model.close(tab) } label: {
                Image(systemName: "xmark").font(.system(size: 10, weight: .bold))
                    .frame(width: 22, height: 22).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .foregroundStyle(.secondary)
            .accessibilityLabel("Close \(tab.displayTitle)")
        }
        .padding(.leading, 12).padding(.trailing, 4)
        .frame(width: 200, height: 32)
        .background(selected ? AnyShapeStyle(.thinMaterial) : AnyShapeStyle(.clear), in: RoundedRectangle(cornerRadius: 9))
        .overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(selected ? Theme.rim.opacity(0.5) : .clear, lineWidth: 0.8))
        .contentShape(Rectangle())
        .onTapGesture { model.select(tab) }
        .contextMenu {
            Button("Duplicate", systemImage: "plus.square.on.square") { model.duplicate(tab) }
            Button("Close Other Tabs", systemImage: "xmark.square") { model.closeOthers(keeping: tab) }
            Button("Close Tab", systemImage: "xmark", role: .destructive) { model.close(tab) }
        }
        .accessibilityAddTraits(selected ? [.isSelected, .isButton] : .isButton)
    }
}
