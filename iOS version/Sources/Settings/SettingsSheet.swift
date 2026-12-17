import SwiftUI

/// The Mac's Settings tabs as a list, with the same sections inside.
struct SettingsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AppServices.self) private var services

    var body: some View {
        NavigationStack {
            List {
                Section {
                    NavigationLink {
                        SearchEngineSettings()
                            .navigationTitle("Search Engine")
                            .navigationBarTitleDisplayMode(.inline)
                    } label: {
                        LabeledContent {
                            Text(services.settings.searchEngine.shortTitle)
                        } label: {
                            Label("Search Engine", systemImage: "magnifyingglass")
                        }
                    }
                }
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

/// The address bar's search engine, picked from a list as in Safari's settings.
struct SearchEngineSettings: View {
    @Environment(AppServices.self) private var services

    var body: some View {
        @Bindable var settings = services.settings
        List {
            Section {
                ForEach(SearchEngine.allCases.filter(\.isPrivate)) { row($0) }
            } header: {
                Text("Private")
            } footer: {
                Text("These engines do not build a profile from your searches.")
            }
            Section {
                ForEach(SearchEngine.allCases.filter { !$0.isPrivate && $0 != .custom }) { row($0) }
            } header: {
                Text("Track searches")
            } footer: {
                Text("These engines can keep your searches and use them for ads.")
            }
            Section {
                row(.custom)
                if settings.searchEngine == .custom {
                    TextField("https://example.com/search?q=%s", text: $settings.customSearchTemplate)
                        .font(.system(.footnote, design: .monospaced))
                        .keyboardType(.URL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    let t = settings.customSearchTemplate
                    if !(t.lowercased().hasPrefix("https://") && t.contains("%s")) {
                        Text("Needs an https:// address containing %s where the search goes. Until then, searches use DuckDuckGo.")
                            .font(.footnote).foregroundStyle(Theme.warning)
                    }
                }
            } footer: {
                Text("What you type in the address bar goes to the search engine only when you search. Suggestions while you type come from your own history and bookmarks.")
            }
        }
    }

    private func row(_ engine: SearchEngine) -> some View {
        Button {
            services.settings.searchEngine = engine
        } label: {
            HStack {
                Text(engine.title)
                Spacer()
                if services.settings.searchEngine == engine {
                    Image(systemName: "checkmark").foregroundStyle(Color.accentColor).fontWeight(.semibold)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(services.settings.searchEngine == engine ? .isSelected : [])
    }
}
