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

    func captureText(mode: ReaderMode, settings: ReaderSettings) throws -> CaptureResult {
        switch mode {
        case .selection:
            do {
                let text = try axCaptureProvider.selectedText(promptIfNeeded: true)
                return CaptureResult(text: text, sourceDescription: "Source: Selection (Accessibility)")
            } catch CaptureError.noSelectionTextFound {
                let text = try copyFallbackProvider.selectedTextViaCopyFallback()
                return CaptureResult(text: text, sourceDescription: "Source: Selection (Copy fallback)")
            }

        case .document:
            let documentURL = try axCaptureProvider.activeDocumentURL(promptIfNeeded: true)
            let payload = try pdfTextExtractor.extract(from: documentURL, ocrEnabled: settings.ocrEnabled)
            let source = "Source: Document (\(payload.pageCount) pages, OCR pages: \(payload.ocrPagesUsed))"
            return CaptureResult(text: payload.text, sourceDescription: source)
        }
    }
}
