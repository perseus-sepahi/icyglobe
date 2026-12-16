import SwiftUI
import WebKit

@main
struct IcyGlobeApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @State private var services = AppServices()

    var body: some Scene {
        WindowGroup("IcyGlobe", id: "browser") {
            BrowserWindow(isPrivate: false)
                .environment(services)
                .frame(minWidth: 640, minHeight: 420)
                // Links from other apps open as a tab here, not in a new window.
                .handlesExternalEvents(preferring: ["*"], allowing: ["*"])
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 1320, height: 860)
        .commands {
            BrowserCommands(services: services)
            #if DIRECT_DISTRIBUTION
            UpdateCommands(updates: services.updates)
            #endif
        }

        WindowGroup("Private Window", id: "private") {
            BrowserWindow(isPrivate: true)
                .environment(services)
                .frame(minWidth: 640, minHeight: 420)
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 1320, height: 860)

        Settings {
            SettingsView()
                .environment(services)
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        // Private windows share nothing with disk; standard windows keep
        // cookies but nothing that would outlive a "clear on quit".
        NSWindow.allowsAutomaticWindowTabbing = false
        // Lets navigation code tell a real click from a script's synthetic one.
        MainActor.assumeIsolated {
            UserInput.install()
            TabPrompts.presenter = MacTabPrompts()
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        MainActor.assumeIsolated { AppServices.shared?.library.flush() }
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }
}
