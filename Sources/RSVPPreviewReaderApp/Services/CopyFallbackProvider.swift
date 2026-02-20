import AppKit
import Carbon
import Foundation
import RSVPPreviewReaderCore

final class CopyFallbackProvider {
    private struct PasteboardSnapshot {
        let items: [[NSPasteboard.PasteboardType: Data]]
    }

    private let previewBundleIdentifier = "com.apple.Preview"

    func selectedTextViaCopyFallback() throws -> String {
        guard let frontmostApp = NSWorkspace.shared.frontmostApplication,
              frontmostApp.bundleIdentifier == previewBundleIdentifier
        else {
            throw CaptureError.previewNotFocused
        }

        let pasteboard = NSPasteboard.general
        let snapshot = snapshotPasteboard(pasteboard)
        let originalChangeCount = pasteboard.changeCount

        defer {
            restorePasteboard(snapshot, pasteboard: pasteboard)
        }

        try postCopyShortcut()

        let copySucceeded = waitForPasteboardChange(pasteboard, originalChangeCount: originalChangeCount)
        guard copySucceeded else {
            throw CaptureError.copyFallbackFailed
        }

        let copiedText = ReaderCore.normalizeText(pasteboard.string(forType: .string))
        guard !copiedText.isEmpty else {
            throw CaptureError.noSelectionTextFound
        }

        return copiedText
    }

    private func snapshotPasteboard(_ pasteboard: NSPasteboard) -> PasteboardSnapshot {
        let itemMaps: [[NSPasteboard.PasteboardType: Data]] = (pasteboard.pasteboardItems ?? []).map { item in
            var map: [NSPasteboard.PasteboardType: Data] = [:]
            for type in item.types {
                if let data = item.data(forType: type) {
                    map[type] = data
                }
            }
            return map
        }

        return PasteboardSnapshot(items: itemMaps)
    }

    private func restorePasteboard(_ snapshot: PasteboardSnapshot, pasteboard: NSPasteboard) {
        pasteboard.clearContents()

        guard !snapshot.items.isEmpty else {
            return
        }

        let restoredItems: [NSPasteboardItem] = snapshot.items.map { map in
            let item = NSPasteboardItem()
            for (type, data) in map {
                item.setData(data, forType: type)
            }
            return item
        }

        pasteboard.writeObjects(restoredItems)
    }

    private func postCopyShortcut() throws {
        guard let source = CGEventSource(stateID: .combinedSessionState),
              let keyDown = CGEvent(keyboardEventSource: source, virtualKey: CGKeyCode(kVK_ANSI_C), keyDown: true),
              let keyUp = CGEvent(keyboardEventSource: source, virtualKey: CGKeyCode(kVK_ANSI_C), keyDown: false)
        else {
            throw CaptureError.copyFallbackFailed
        }

        keyDown.flags = .maskCommand
        keyUp.flags = .maskCommand
        keyDown.post(tap: .cghidEventTap)
        keyUp.post(tap: .cghidEventTap)
    }

    private func waitForPasteboardChange(_ pasteboard: NSPasteboard, originalChangeCount: Int) -> Bool {
        let deadline = Date().addingTimeInterval(0.9)

        while Date() < deadline {
            if pasteboard.changeCount != originalChangeCount {
                return true
            }

            Thread.sleep(forTimeInterval: 0.03)
        }

        return false
    }
}
