import SwiftUI

/// Opens the app's settings: the Settings window on the Mac, the settings sheet
/// on iPhone and iPad (which supplies `openAppSettings`).
struct AppSettingsLink<Label: View>: View {
    @ViewBuilder var label: Label

    #if os(macOS)
    var body: some View { SettingsLink { label } }
    #else
    @Environment(\.openAppSettings) private var openAppSettings
    var body: some View { Button { openAppSettings() } label: { label } }
    #endif
}

extension EnvironmentValues {
    /// Shows the settings sheet. Set by the iOS browser screen.
    @Entry var openAppSettings: @MainActor () -> Void = {}
}
