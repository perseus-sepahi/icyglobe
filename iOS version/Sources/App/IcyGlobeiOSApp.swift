import SwiftUI
import AVFoundation

@main
struct IcyGlobeiOSApp: App {
    @State private var services = AppServices()
    @Environment(\.scenePhase) private var scenePhase

    init() {
        TabPrompts.presenter = IOSTabPrompts()
        // Read Page Aloud and web audio play like Safari's: through the speaker
        // even with the silent switch on, and spoken audio ducks other apps.
        // `.playback` is also what lets a video's sound go on in the background.
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio)
    }

    var body: some Scene {
        WindowGroup {
            BrowserScene()
                .environment(services)
                // Videos float in Picture in Picture when you leave, and keep
                // their sound when the screen locks.
                .onAppear { BackgroundMedia.shared.start(settings: services.settings) }
        }
        .onChange(of: scenePhase) { _, phase in
            // iOS may end a background app without warning: write history,
            // bookmarks and the session now.
            if phase == .background { services.library.flush() }
        }
    }
}
