import SwiftUI
import Sparkle

/// Updates for the GitHub edition, with Sparkle. Once a day IcyGlobe downloads the list of
/// releases (appcast.xml) from its GitHub releases and sends nothing about the Mac or the
/// browsing. A new version is downloaded in the background and installed when IcyGlobe quits,
/// replacing the old copy. It is installed only when it carries a valid signature from
/// IcyGlobe's signing key (SUPublicEDKey) and passes Sparkle's code-signature check.
///
/// The App Store edition does not contain this file: the App Store updates that one.
@MainActor
@Observable
final class Updates {
    @ObservationIgnored private let controller: SPUStandardUpdaterController?
    @ObservationIgnored private var observation: NSKeyValueObservation?
    /// Check for Updates… is possible now (not while a check is running).
    var canCheck = false

    init() {
        let info = Bundle.main.infoDictionary ?? [:]
        // Tests and builds without a feed or key have no updater.
        guard info["SUFeedURL"] != nil, info["SUPublicEDKey"] != nil,
              ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] == nil else {
            controller = nil
            return
        }
        let c = SPUStandardUpdaterController(startingUpdater: true, updaterDelegate: nil, userDriverDelegate: nil)
        controller = c
        observation = c.updater.observe(\.canCheckForUpdates, options: [.initial, .new]) { [weak self] updater, _ in
            let can = updater.canCheckForUpdates
            DispatchQueue.main.async { self?.canCheck = can }
        }
    }

    var isAvailable: Bool { controller != nil }

    func checkForUpdates() { controller?.checkForUpdates(nil) }

    var automaticallyChecks: Bool {
        get { controller?.updater.automaticallyChecksForUpdates ?? false }
        set { controller?.updater.automaticallyChecksForUpdates = newValue }
    }

    var automaticallyDownloads: Bool {
        get { controller?.updater.automaticallyDownloadsUpdates ?? false }
        set { controller?.updater.automaticallyDownloadsUpdates = newValue }
    }

    var lastCheck: Date? { controller?.updater.lastUpdateCheckDate }
}

/// IcyGlobe › Check for Updates…
struct UpdateCommands: Commands {
    let updates: Updates

    var body: some Commands {
        CommandGroup(after: .appInfo) {
            Button("Check for Updates…") { updates.checkForUpdates() }
                .disabled(!updates.canCheck)
        }
    }
}

/// Settings › General › Updates.
struct UpdateSettingsSection: View {
    let updates: Updates
    @State private var automatic = false
    @State private var download = false
    @State private var last: Date?

    var body: some View {
        Section {
            if updates.isAvailable {
                Toggle("Check for updates automatically", isOn: $automatic)
                    .onChange(of: automatic) { _, v in updates.automaticallyChecks = v }
                Toggle("Download and install updates automatically", isOn: $download)
                    .onChange(of: download) { _, v in updates.automaticallyDownloads = v }
                    .disabled(!automatic)
                HStack {
                    Text(last.map { "Last checked \($0.formatted(date: .abbreviated, time: .shortened))" } ?? "Not checked yet")
                        .font(.caption).foregroundStyle(.secondary)
                    Spacer()
                    Button("Check Now") { updates.checkForUpdates(); refreshSoon() }
                        .disabled(!updates.canCheck)
                }
            } else {
                Text("This copy of IcyGlobe was built without update checks; new versions are on GitHub.")
                    .font(.caption).foregroundStyle(.secondary)
            }
        } header: {
            Text("Updates")
        } footer: {
            Text("A check downloads the list of IcyGlobe releases from GitHub about once a day and sends nothing about this Mac or your browsing. A new version installs when you quit IcyGlobe, replacing the old one, and only if it carries IcyGlobe's signature.")
        }
        .onAppear(perform: refresh)
    }

    private func refresh() {
        automatic = updates.automaticallyChecks
        download = updates.automaticallyDownloads
        last = updates.lastCheck
    }

    private func refreshSoon() { DispatchQueue.main.asyncAfter(deadline: .now() + 3) { refresh() } }
}
