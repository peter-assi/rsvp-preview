import AppKit
import Combine
import Foundation
import RSVPPreviewReaderCore

@MainActor
final class PlaybackEngine: ObservableObject {
    @Published private(set) var status: PlaybackStatus = .idle
    @Published private(set) var currentSegments: [PivotWordSegment] = []
    @Published private(set) var progressLabel: String = "0 / 0"
    @Published private(set) var wpmLabel: String = "350 WPM"

    var isRunning: Bool { status == .running }
    var isPaused: Bool { status == .paused }
    var isActive: Bool { status.isActive }

    private var queue: [String] = []
    private var queueIndex: Int = 0
    private var timer: Timer?
    private var settings: ReaderSettings = .default

        func start(text: String, settings: ReaderSettings) throws {
        clearScheduledTick()

        let words = ReaderCore.tokenizeWords(text)
        let chunks = ReaderCore.createChunks(tokens: words, chunkSize: settings.chunkSize)
        guard !chunks.isEmpty else {
            throw PlaybackError.noWordsFound
        }

        self.settings = settings.normalized()
        queue = chunks
        queueIndex = 0
        status = .running

        renderCurrentChunk()
        scheduleNextTick()
    }

    func pause() {
        guard status == .running else {
            return
        }

        clearScheduledTick()
        status = .paused
    }

    func resume() {
        guard status == .paused else {
            return
        }

        status = .running
        renderCurrentChunk()
        scheduleNextTick()
    }

    func stop() {
        clearScheduledTick()
        queue = []
        queueIndex = 0
        currentSegments = []
        progressLabel = "0 / 0"
        status = .stopped
    }

    private func scheduleNextTick() {
        clearScheduledTick()

        guard status == .running else {
            return
        }

        guard let currentChunk = queue[safe: queueIndex] else {
            stop()
            return
        }

        let delayMs = ReaderCore.calculateDelayMs(chunk: currentChunk, wpm: settings.wpm)
        let interval = TimeInterval(delayMs) / 1_000.0

        timer = Timer.scheduledTimer(withTimeInterval: interval, repeats: false) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.advanceQueue()
            }
        }

        if let timer {
            RunLoop.main.add(timer, forMode: .common)
        }
    }

    private func advanceQueue() {
        queueIndex += 1
        if queueIndex >= queue.count {
            stop()
            return
        }

        renderCurrentChunk()
        scheduleNextTick()
    }

    private func renderCurrentChunk() {
        guard let currentChunk = queue[safe: queueIndex] else {
            return
        }

        currentSegments = ReaderCore.createPivotSegments(for: currentChunk)
        progressLabel = "\(queueIndex + 1) / \(queue.count)"
        wpmLabel = "\(settings.wpm) WPM"
    }

    private func clearScheduledTick() {
        timer?.invalidate()
        timer = nil
    }
}

private extension Array {
    subscript(safe index: Int) -> Element? {
        guard indices.contains(index) else {
            return nil
        }
        return self[index]
    }
}
