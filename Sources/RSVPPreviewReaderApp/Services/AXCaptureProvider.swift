import AppKit
import ApplicationServices
import Foundation
import RSVPPreviewReaderCore

@MainActor
final class AXCaptureProvider {
    private let previewBundleIdentifier = "com.apple.Preview"

    func isAccessibilityTrusted(prompt: Bool) -> Bool {
        let options = ["AXTrustedCheckOptionPrompt": prompt] as CFDictionary
        return AXIsProcessTrustedWithOptions(options)
    }

    func selectedText(promptIfNeeded: Bool) throws -> String {
        let app = try requireFrontmostPreview(promptIfNeeded: promptIfNeeded)
        let appElement = AXUIElementCreateApplication(app.processIdentifier)

        guard let focusedValue = copyAttribute(appElement, attribute: kAXFocusedUIElementAttribute as String) else {
            throw CaptureError.noSelectionTextFound
        }
        let focusedElement = focusedValue as! AXUIElement

        if let selectedText = copyAttribute(focusedElement, attribute: kAXSelectedTextAttribute as String) as? String {
            let normalized = ReaderCore.normalizeText(selectedText)
            if !normalized.isEmpty {
                return normalized
            }
        }

        throw CaptureError.noSelectionTextFound
    }

    func activeDocumentURL(promptIfNeeded: Bool) throws -> URL {
        let app = try requireFrontmostPreview(promptIfNeeded: promptIfNeeded)
        let appElement = AXUIElementCreateApplication(app.processIdentifier)

        guard let focusedWindowValue = copyAttribute(appElement, attribute: kAXFocusedWindowAttribute as String) else {
            throw CaptureError.noActiveDocumentFound
        }
        let focusedWindow = focusedWindowValue as! AXUIElement

        guard let rawDocument = copyAttribute(focusedWindow, attribute: kAXDocumentAttribute as String) as? String else {
            throw CaptureError.noActiveDocumentFound
        }

        if let url = URL(string: rawDocument), url.isFileURL {
            return url
        }

        if rawDocument.hasPrefix("/") {
            return URL(fileURLWithPath: rawDocument)
        }

        throw CaptureError.noActiveDocumentFound
    }

    private func requireFrontmostPreview(promptIfNeeded: Bool) throws -> NSRunningApplication {
        guard isAccessibilityTrusted(prompt: promptIfNeeded) else {
            throw CaptureError.accessibilityPermissionDenied
        }

        guard let app = NSWorkspace.shared.frontmostApplication,
              app.bundleIdentifier == previewBundleIdentifier
        else {
            throw CaptureError.previewNotFocused
        }

        return app
    }

    private func copyAttribute(_ element: AXUIElement, attribute: String) -> CFTypeRef? {
        var value: CFTypeRef?
        let result = AXUIElementCopyAttributeValue(element, attribute as CFString, &value)
        guard result == .success else {
            return nil
        }
        return value
    }
}
