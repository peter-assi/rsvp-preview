import AppKit
import Foundation
import PDFKit
import RSVPPreviewReaderCore
import Vision

final class PDFTextExtractor {
    private let maxOCRPages: Int

    init(maxOCRPages: Int = 30) {
        self.maxOCRPages = maxOCRPages
    }

    func extract(from url: URL, ocrEnabled: Bool) throws -> DocumentTextPayload {
        guard let document = PDFDocument(url: url) else {
            throw CaptureError.unreadablePDF(url)
        }

        let pageCount = document.pageCount
        var pageTexts: [String] = []
        pageTexts.reserveCapacity(pageCount)

        var ocrPagesUsed = 0

        for pageIndex in 0..<pageCount {
            guard let page = document.page(at: pageIndex) else {
                continue
            }

            let directText = ReaderCore.normalizeText(page.string)
            if !directText.isEmpty {
                pageTexts.append(directText)
                continue
            }

            if ocrEnabled, ocrPagesUsed < maxOCRPages {
                let ocrText = try ReaderCore.normalizeText(extractTextViaOCR(from: page))
                if !ocrText.isEmpty {
                    pageTexts.append(ocrText)
                    ocrPagesUsed += 1
                }
            }
        }

        let joined = ReaderCore.normalizeText(pageTexts.joined(separator: " "))
        guard !joined.isEmpty else {
            throw CaptureError.emptyDocumentText
        }

        return DocumentTextPayload(
            text: joined,
            pageCount: pageCount,
            extractedCharacterCount: joined.count,
            ocrPagesUsed: ocrPagesUsed,
            sourceURL: url
        )
    }

    private func extractTextViaOCR(from page: PDFPage) throws -> String {
        let cgImage = try renderPageImage(page)

        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = true

        let handler = VNImageRequestHandler(cgImage: cgImage)
        do {
            try handler.perform([request])
        } catch {
            throw CaptureError.extractionFailed("OCR failed: \(error.localizedDescription)")
        }

        let observations = request.results ?? []
        let sorted = observations.sorted { lhs, rhs in
            if abs(lhs.boundingBox.minY - rhs.boundingBox.minY) > 0.02 {
                return lhs.boundingBox.minY > rhs.boundingBox.minY
            }
            return lhs.boundingBox.minX < rhs.boundingBox.minX
        }

        let textParts = sorted.compactMap { observation in
            observation.topCandidates(1).first?.string
        }

        return textParts.joined(separator: " ")
    }

    private func renderPageImage(_ page: PDFPage) throws -> CGImage {
        let bounds = page.bounds(for: .mediaBox)
        let scale: CGFloat = 2
        let width = Int(max(1, bounds.width * scale))
        let height = Int(max(1, bounds.height * scale))

        guard let context = CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else {
            throw CaptureError.extractionFailed("Failed to create OCR graphics context.")
        }

        context.setFillColor(NSColor.white.cgColor)
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))

        context.saveGState()
        context.scaleBy(x: scale, y: scale)
        page.draw(with: .mediaBox, to: context)
        context.restoreGState()

        guard let image = context.makeImage() else {
            throw CaptureError.extractionFailed("Failed to render PDF page image for OCR.")
        }

        return image
    }
}
