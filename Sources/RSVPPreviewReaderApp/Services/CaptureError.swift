import Foundation

enum CaptureError: LocalizedError {
    case previewNotFocused
    case accessibilityPermissionDenied
    case noSelectionTextFound
    case noActiveDocumentFound
    case unreadablePDF(URL)
    case emptyDocumentText
    case copyFallbackFailed
    case extractionFailed(String)

    var errorDescription: String? {
        switch self {
        case .previewNotFocused:
            return "Preview must be the frontmost app."
        case .accessibilityPermissionDenied:
            return "Accessibility permission is required. Enable it in System Settings > Privacy & Security > Accessibility."
        case .noSelectionTextFound:
            return "No selected text found in Preview."
        case .noActiveDocumentFound:
            return "Could not resolve the active Preview document path."
        case .unreadablePDF(let url):
            return "Unable to open PDF at \(url.path)."
        case .emptyDocumentText:
            return "No readable text found in this document."
        case .copyFallbackFailed:
            return "Copy fallback did not return readable text."
        case .extractionFailed(let message):
            return message
        }
    }
}
