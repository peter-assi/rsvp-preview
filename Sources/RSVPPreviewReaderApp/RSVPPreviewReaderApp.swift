import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }
}

@main
struct RSVPPreviewReaderApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup("RSVP Reader Controller") {
            ControllerView(appState: appState)
        }
        .windowResizability(.contentSize)
        .defaultSize(width: 360, height: 360)
    }
}
