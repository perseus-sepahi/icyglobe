import SwiftUI

struct HistoryList: View {
    let model: BrowserViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var query = ""
    @State private var confirmClear = false

    var body: some View {
        let entries = model.library.history.filter {
            query.isEmpty || $0.title.localizedCaseInsensitiveContains(query)
                || $0.url.absoluteString.localizedCaseInsensitiveContains(query)
        }
        NavigationStack {
            List {
                ForEach(entries.prefix(500)) { entry in
                    Button { model.openTab(url: entry.url, inBackground: false); dismiss() } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(entry.title.isEmpty ? entry.url.absoluteString : entry.title).lineLimit(1)
                            Text("\(entry.url.host() ?? "") · \(entry.lastVisit.formatted(.relative(presentation: .named)))")
                                .font(.caption).foregroundStyle(.secondary).lineLimit(1)
                        }
                    }
                    .foregroundStyle(.primary)
                    .swipeActions { Button("Delete", role: .destructive) { model.library.removeHistory(entry) } }
                }
            }
            .overlay {
                if entries.isEmpty {
                    ContentUnavailableView(query.isEmpty ? "No History" : "No Matches", systemImage: "clock",
                                           description: Text(query.isEmpty ? "Private browsing never records any." : ""))
                }
            }
            .searchable(text: $query, prompt: "Search history")
            .navigationTitle("History")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Clear", role: .destructive) { confirmClear = true }.disabled(model.library.history.isEmpty)
                }
                ToolbarItem(placement: .topBarTrailing) { Button("Done") { dismiss() }.bold() }
            }
            .confirmationDialog("Clear all history?", isPresented: $confirmClear, titleVisibility: .visible) {
                Button("Clear History", role: .destructive) { model.library.clearHistory() }
            }
        }
    }
}

struct BookmarksList: View {
    let model: BrowserViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                ForEach(model.library.bookmarks) { bookmark in
                    Button { model.openTab(url: bookmark.url, inBackground: false); dismiss() } label: {
                        Label {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(bookmark.title.isEmpty ? bookmark.url.absoluteString : bookmark.title).lineLimit(1)
                                Text(bookmark.url.host() ?? "").font(.caption).foregroundStyle(.secondary).lineLimit(1)
                            }
                        } icon: {
                            Image(systemName: "star.fill").foregroundStyle(Theme.warning)
                        }
                    }
                    .foregroundStyle(.primary)
                    .swipeActions { Button("Delete", role: .destructive) { model.library.removeBookmark(bookmark) } }
                }
            }
            .overlay {
                if model.library.bookmarks.isEmpty {
                    ContentUnavailableView("No Bookmarks", systemImage: "star",
                                           description: Text("Choose Add Bookmark in the More menu to save a page here."))
                }
            }
            .navigationTitle("Bookmarks")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Done") { dismiss() }.bold() } }
        }
    }
}

/// Downloads go to IcyGlobe's folder in the Files app. Nothing is ever opened automatically.
struct DownloadsList: View {
    let downloads: DownloadManager
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL

    var body: some View {
        NavigationStack {
            List {
                ForEach(downloads.items) { item in
                    HStack(spacing: 12) {
                        Image(systemName: icon(item)).foregroundStyle(item.state == .finished ? Theme.iceAccent : .secondary)
                            .frame(width: 22)
                        VStack(alignment: .leading, spacing: 3) {
                            Text(item.filename).lineLimit(1)
                            status(item)
                        }
                        Spacer(minLength: 0)
                        if item.state == .running {
                            Button { downloads.cancel(item) } label: { Image(systemName: "xmark.circle.fill") }
                                .buttonStyle(.plain).foregroundStyle(.secondary)
                                .accessibilityLabel("Cancel download")
                        } else if item.state == .finished, let file = item.destination {
                            ShareLink(item: file) { Image(systemName: "square.and.arrow.up") }
                                .buttonStyle(.plain).foregroundStyle(Theme.iceAccent)
                                .accessibilityLabel("Share \(item.filename)")
                        }
                    }
                }
            }
            .overlay {
                if downloads.items.isEmpty {
                    ContentUnavailableView("No Downloads", systemImage: "arrow.down.circle",
                                           description: Text("Downloaded files are saved in the IcyGlobe folder in the Files app."))
                }
            }
            .navigationTitle("Downloads")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Show in Files") { openFilesFolder() }
                }
                ToolbarItem(placement: .topBarTrailing) { Button("Done") { dismiss() }.bold() }
                ToolbarItem(placement: .bottomBar) {
                    Button("Clear Finished") { downloads.clearFinished() }
                        .disabled(!downloads.items.contains { $0.state != .running })
                }
            }
        }
    }

    private func icon(_ item: DownloadManager.Item) -> String {
        switch item.state {
        case .running: "arrow.down.circle"
        case .finished: "doc.fill"
        case .failed: "exclamationmark.triangle"
        case .cancelled: "xmark.circle"
        }
    }

    @ViewBuilder
    private func status(_ item: DownloadManager.Item) -> some View {
        switch item.state {
        case .running:
            ProgressView(value: item.fractionCompleted).tint(Theme.iceAccent)
        case .finished:
            Text(ByteCountFormatter.string(fromByteCount: item.totalBytes, countStyle: .file))
                .font(.caption).foregroundStyle(.secondary)
        case .failed(let reason):
            Text(reason).font(.caption).foregroundStyle(Theme.danger).lineLimit(2)
        case .cancelled:
            Text("Cancelled").font(.caption).foregroundStyle(.secondary)
        }
    }

    /// Opens the Files app at IcyGlobe's own folder.
    private func openFilesFolder() {
        let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        guard let url = URL(string: "shareddocuments://" + documents.path(percentEncoded: true)) else { return }
        openURL(url)
    }
}
