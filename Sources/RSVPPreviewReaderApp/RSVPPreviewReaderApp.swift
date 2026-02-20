import SwiftUI

@main
struct RSVPPreviewReaderApp: App {
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup("RSVP Reader Controller") {
            ControllerView(appState: appState)
        }
        .windowResizability(.contentSize)
        .defaultSize(width: 360, height: 360)
    }
}
