import SwiftUI

/// The Mac's Settings tabs as a list, with the same sections inside.
struct SettingsSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section {
                    link("Protection", "shield.lefthalf.filled") { ProtectionSettings() }
                    link("Filter Lists", "list.bullet.rectangle") { FilterListSettings() }
                    link("General", "gearshape") { GeneralSettings() }
                    link("AI", "sparkles") { AISettingsView() }
                    link("Passwords", "key") { PasswordSettingsView() }
                    link("Data", "externaldrive.badge.xmark") { PrivacyDataSettings() }
                }
                Section {
                    LabeledContent("Version", value: version)
                    Link(destination: URL(string: "https://perseus-sepahi.github.io/icyglobe/privacy.html")!) {
                        Label("Privacy Policy", systemImage: "hand.raised")
                    }
                    Link(destination: URL(string: "https://perseus-sepahi.github.io/icyglobe/support.html")!) {
                        Label("Help and Support", systemImage: "questionmark.circle")
                    }
                    Link(destination: URL(string: "https://github.com/perseus-sepahi/icyglobe")!) {
                        Label("Source Code", systemImage: "chevron.left.forwardslash.chevron.right")
                    }
                } header: {
                    Text("About")
                } footer: {
                    Text("IcyGlobe has no account and no telemetry. © 2026 Mohammadreza Sepahi.")
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Done") { dismiss() }.bold() } }
        }
    }

    private func link<Destination: View>(_ title: String, _ symbol: String,
                                         @ViewBuilder destination: () -> Destination) -> some View {
        NavigationLink {
            destination()
                .navigationTitle(title)
                .navigationBarTitleDisplayMode(.inline)
        } label: {
            Label(title, systemImage: symbol)
        }
    }

    private var version: String {
        let info = Bundle.main.infoDictionary
        return "\(info?["CFBundleShortVersionString"] as? String ?? "") (\(info?["CFBundleVersion"] as? String ?? ""))"
    }
}
