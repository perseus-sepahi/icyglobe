import SwiftUI
import WebKit

/// All open tabs as a grid, like Safari's. Private and normal tabs are separate
/// browsers; the switch at the bottom moves between them.
struct TabOverview: View {
    @Bindable var model: BrowserViewModel
    @Binding var isShowingPrivate: Bool
    let endPrivateBrowsing: () -> Void
    let focusAddress: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var snapshots: [Tab.ID: UIImage] = [:]

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 150, maximum: 260), spacing: 14)], spacing: 16) {
                    ForEach(model.tabs) { tab in
                        card(tab)
                    }
                }
                .padding(16)
            }
            .background(IceBackdrop(privateTint: model.isPrivateWindow).ignoresSafeArea())
            .navigationTitle(model.isPrivateWindow ? "Private" : "Tabs")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    if model.isPrivateWindow {
                        Button("Close All", role: .destructive) { endPrivateBrowsing(); dismiss() }
                            .accessibilityLabel("Close All Private Tabs")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }.bold()
                }
                ToolbarItemGroup(placement: .bottomBar) {
                    Picker("Browsing", selection: $isShowingPrivate) {
                        Text("Tabs").tag(false)
                        Text("Private").tag(true)
                    }
                    .pickerStyle(.segmented)
                    .frame(maxWidth: 240)
                    Spacer()
                    Button {
                        model.openTab(url: nil, inBackground: false)
                        dismiss()
                        focusAddress()
                    } label: { Image(systemName: "plus") }
                    .accessibilityLabel("New tab")
                }
            }
        }
        .task { await takeSnapshots() }
    }

    private func card(_ tab: Tab) -> some View {
        let selected = tab.id == model.selectedTabID
        return VStack(spacing: 0) {
            ZStack {
                if let image = snapshots[tab.id] {
                    Image(uiImage: image).resizable().scaledToFill()
                } else {
                    Rectangle().fill(.thinMaterial)
                    Image(systemName: tab.url == nil ? "snowflake" : "globe")
                        .font(.system(size: 30)).foregroundStyle(Theme.iceAccent.opacity(0.7))
                }
            }
            .frame(height: 170)
            .frame(maxWidth: .infinity)
            .clipped()
            HStack(spacing: 6) {
                Text(tab.displayTitle).font(.system(size: 13, weight: .medium)).lineLimit(1)
                Spacer(minLength: 0)
                Button { withAnimation { model.close(tab) } } label: {
                    Image(systemName: "xmark.circle.fill").font(.system(size: 17))
                        .symbolRenderingMode(.hierarchical)
                        .frame(width: 30, height: 30).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Close \(tab.displayTitle)")
            }
            .padding(.leading, 10).padding(.trailing, 2)
            .frame(height: 36)
            .background(.regularMaterial)
        }
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14)
            .strokeBorder(selected ? Theme.iceAccent : Theme.rim.opacity(0.3), lineWidth: selected ? 2.5 : 0.8))
        .contentShape(RoundedRectangle(cornerRadius: 14))
        .onTapGesture { model.select(tab); dismiss() }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(selected ? [.isSelected, .isButton] : .isButton)
    }

    /// Pictures of the tabs that are awake. Sleeping tabs have no page in
    /// memory and show a placeholder rather than being woken for a picture.
    private func takeSnapshots() async {
        for tab in model.tabs where !tab.isHibernated && tab.url != nil {
            guard let webView = tab.webView, webView.bounds.width > 0 else { continue }
            let configuration = WKSnapshotConfiguration()
            configuration.snapshotWidth = 300
            if let image = try? await webView.takeSnapshot(configuration: configuration) {
                snapshots[tab.id] = image
            }
        }
    }
}
