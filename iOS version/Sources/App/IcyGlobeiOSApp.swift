import SwiftUI

@main
struct IcyGlobeiOSApp: App {
    @State private var services = AppServices()

    init() {
        TabPrompts.presenter = IOSTabPrompts()
    }

    var body: some Scene {
        WindowGroup {
            Text("IcyGlobe")
                .environment(services)
        }
    }
}
