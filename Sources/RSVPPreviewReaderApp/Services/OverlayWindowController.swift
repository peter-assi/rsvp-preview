import AppKit
import SwiftUI

@MainActor
final class OverlayWindowController {
    private let panel: NSPanel

    init(playbackEngine: PlaybackEngine) {
        panel = NonInteractivePanel(
            contentRect: NSRect(x: 0, y: 0, width: 980, height: 300),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )

        panel.level = .statusBar
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.backgroundColor = .clear
        panel.isOpaque = false
        panel.hasShadow = false
        panel.ignoresMouseEvents = true

        panel.contentView = NSHostingView(rootView: OverlayView(engine: playbackEngine))
        centerPanel()
    }

    func show() {
        centerPanel()
        panel.orderFrontRegardless()
    }

    func hide() {
        panel.orderOut(nil)
    }

    private func centerPanel() {
        guard let screen = NSScreen.main else {
            return
        }

        let frame = panel.frame
        let x = screen.frame.midX - frame.width / 2
        let y = screen.frame.midY - frame.height / 2 + 40
        panel.setFrameOrigin(NSPoint(x: x, y: y))
    }
}

private final class NonInteractivePanel: NSPanel {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}
