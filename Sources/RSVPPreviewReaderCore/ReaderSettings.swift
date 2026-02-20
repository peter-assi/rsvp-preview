public struct ReaderSettings: Codable, Equatable, Sendable {
    public var mode: ReaderMode
    public var wpm: Int
    public var chunkSize: Int
    public var ocrEnabled: Bool

    public init(
        mode: ReaderMode = .selection,
        wpm: Int = 350,
        chunkSize: Int = 1,
        ocrEnabled: Bool = false
    ) {
        self.mode = mode
        self.wpm = Self.clamp(wpm, min: 60, max: 1200)
        self.chunkSize = Self.clamp(chunkSize, min: 1, max: 6)
        self.ocrEnabled = ocrEnabled
    }

    public static let `default` = ReaderSettings()

    public func normalized() -> ReaderSettings {
        ReaderSettings(
            mode: mode,
            wpm: Self.clamp(wpm, min: 60, max: 1200),
            chunkSize: Self.clamp(chunkSize, min: 1, max: 6),
            ocrEnabled: ocrEnabled
        )
    }

    private static func clamp(_ value: Int, min: Int, max: Int) -> Int {
        Swift.min(max, Swift.max(min, value))
    }
}
