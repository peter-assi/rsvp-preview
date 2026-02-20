import XCTest
@testable import RSVPPreviewReaderCore

final class ReaderCoreTests: XCTestCase {
    func testNormalizeTextCollapsesWhitespace() {
        let input = "  hello\n\n   world\tfrom   reader "
        XCTAssertEqual(ReaderCore.normalizeText(input), "hello world from reader")
    }

    func testTokenizeWordsReturnsEmptyForBlankContent() {
        XCTAssertEqual(ReaderCore.tokenizeWords("   "), [])
    }

    func testCreateChunksGroupsTokensByChunkSize() {
        let chunks = ReaderCore.createChunks(tokens: ["one", "two", "three", "four", "five"], chunkSize: 2)
        XCTAssertEqual(chunks, ["one two", "three four", "five"])
    }

    func testGetPivotIndexThresholds() {
        XCTAssertEqual(ReaderCore.getPivotIndex("a"), 0)
        XCTAssertEqual(ReaderCore.getPivotIndex("hello"), 1)
        XCTAssertEqual(ReaderCore.getPivotIndex("reading"), 2)
        XCTAssertEqual(ReaderCore.getPivotIndex("performance"), 3)
        XCTAssertEqual(ReaderCore.getPivotIndex("internationalization"), 4)
    }

    func testFormatChunkHTMLWrapsPivotLetters() {
        let html = ReaderCore.formatChunkHTML("fast read")
        XCTAssertTrue(html.contains("<span class=\"rsvp-reader-pivot\">a</span>"))
        XCTAssertTrue(html.contains("<span class=\"rsvp-reader-pivot\">e</span>"))
    }

    func testCalculateDelaySlowsDownPunctuationAndLongTokens() {
        let base = ReaderCore.calculateDelayMs(chunk: "fast", wpm: 300)
        let comma = ReaderCore.calculateDelayMs(chunk: "fast,", wpm: 300)
        let sentence = ReaderCore.calculateDelayMs(chunk: "focus.", wpm: 300)

        XCTAssertGreaterThan(comma, base)
        XCTAssertGreaterThan(sentence, comma)
    }

    func testCreatePivotSegmentsBuildsExpectedParts() {
        let segments = ReaderCore.createPivotSegments(for: "orbit start")
        XCTAssertEqual(segments.count, 2)
        XCTAssertEqual(segments[0], PivotWordSegment(before: "o", pivot: "r", after: "bit"))
        XCTAssertEqual(segments[1], PivotWordSegment(before: "s", pivot: "t", after: "art"))
    }
}
