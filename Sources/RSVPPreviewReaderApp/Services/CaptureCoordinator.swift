import Foundation
import RSVPPreviewReaderCore

@MainActor
final class CaptureCoordinator {
    private let axCaptureProvider: AXCaptureProvider
    private let copyFallbackProvider: CopyFallbackProvider
    private let pdfTextExtractor: PDFTextExtractor

    init(
        axCaptureProvider: AXCaptureProvider = AXCaptureProvider(),
        copyFallbackProvider: CopyFallbackProvider = CopyFallbackProvider(),
        pdfTextExtractor: PDFTextExtractor = PDFTextExtractor()
    ) {
        self.axCaptureProvider = axCaptureProvider
        self.copyFallbackProvider = copyFallbackProvider
        self.pdfTextExtractor = pdfTextExtractor
    }

    func captureText(mode: ReaderMode, settings: ReaderSettings) throws -> String {
        switch mode {
        case .selection:
            do {
                return try axCaptureProvider.selectedText(promptIfNeeded: true)
            } catch CaptureError.noSelectionTextFound {
                return try copyFallbackProvider.selectedTextViaCopyFallback()
            }

        case .document:
            let documentURL = try axCaptureProvider.activeDocumentURL(promptIfNeeded: true)
            let payload = try pdfTextExtractor.extract(from: documentURL, ocrEnabled: settings.ocrEnabled)
            return payload.text
        }
    }
}
