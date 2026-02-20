import Foundation

struct DocumentTextPayload {
    let text: String
    let pageCount: Int
    let extractedCharacterCount: Int
    let ocrPagesUsed: Int
    let sourceURL: URL
}
