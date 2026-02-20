import Foundation

public struct PivotWordSegment: Equatable, Sendable {
    public let before: String
    public let pivot: String
    public let after: String

    public init(before: String, pivot: String, after: String) {
        self.before = before
        self.pivot = pivot
        self.after = after
    }
}

public enum ReaderCore {
    public static func normalizeText(_ rawText: String?) -> String {
        guard let rawText, !rawText.isEmpty else {
            return ""
        }

        return rawText
            .replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    public static func tokenizeWords(_ rawText: String) -> [String] {
        let text = normalizeText(rawText)
        guard !text.isEmpty else {
            return []
        }

        return text.split(separator: " ").map(String.init)
    }

    public static func createChunks(tokens: [String], chunkSize: Int) -> [String] {
        let normalizedChunkSize = max(1, chunkSize)
        guard normalizedChunkSize > 1 else {
            return tokens
        }

        var chunks: [String] = []
        chunks.reserveCapacity((tokens.count + normalizedChunkSize - 1) / normalizedChunkSize)

        var index = 0
        while index < tokens.count {
            let end = min(tokens.count, index + normalizedChunkSize)
            chunks.append(tokens[index..<end].joined(separator: " "))
            index += normalizedChunkSize
        }

        return chunks
    }

    public static func getPivotIndex(_ word: String) -> Int {
        let length = word.count
        if length <= 1 {
            return 0
        }
        if length <= 5 {
            return 1
        }
        if length <= 9 {
            return 2
        }
        if length <= 13 {
            return 3
        }
        return 4
    }

    public static func formatChunkHTML(_ chunk: String) -> String {
        chunk
            .split(separator: " ", omittingEmptySubsequences: false)
            .map { token -> String in
                let word = String(token)
                guard !word.isEmpty else {
                    return ""
                }

                let cleanWord = escapeHTML(word)
                let pivotIndex = min(getPivotIndex(word), max(0, word.count - 1))
                let before = String(cleanWord.prefix(pivotIndex))
                let pivotStart = cleanWord.index(cleanWord.startIndex, offsetBy: pivotIndex)
                let pivot = String(cleanWord[pivotStart])
                let afterStart = cleanWord.index(after: pivotStart)
                let after = String(cleanWord[afterStart...])

                return "\(before)<span class=\"rsvp-reader-pivot\">\(pivot)</span>\(after)"
            }
            .joined(separator: " ")
    }

    public static func createPivotSegments(for chunk: String) -> [PivotWordSegment] {
        chunk
            .split(separator: " ", omittingEmptySubsequences: true)
            .map { token in
                let word = String(token)
                let pivotIndex = min(getPivotIndex(word), max(0, word.count - 1))

                let index = word.index(word.startIndex, offsetBy: pivotIndex)
                let before = String(word[..<index])
                let pivot = String(word[index])
                let after = String(word[word.index(after: index)...])

                return PivotWordSegment(before: before, pivot: pivot, after: after)
            }
    }

    public static func calculateDelayMs(chunk: String, wpm: Int) -> Int {
        let normalizedWpm = max(60, wpm)
        let baseDelay = 60_000.0 / Double(normalizedWpm)

        var multiplier = 1.0
        if chunk.range(of: #"[.?!]$"#, options: .regularExpression) != nil {
            multiplier += 0.9
        } else if chunk.range(of: #"[,:;]$"#, options: .regularExpression) != nil {
            multiplier += 0.35
        }

        if chunk.count >= 10 {
            multiplier += 0.2
        }

        return Int((baseDelay * multiplier).rounded())
    }

    private static func escapeHTML(_ text: String) -> String {
        text
            .replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;")
            .replacingOccurrences(of: "\"", with: "&quot;")
            .replacingOccurrences(of: "'", with: "&#39;")
    }
}
