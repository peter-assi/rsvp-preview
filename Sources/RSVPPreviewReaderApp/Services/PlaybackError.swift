import Foundation

enum PlaybackError: LocalizedError {
    case noWordsFound

    var errorDescription: String? {
        switch self {
        case .noWordsFound:
            return "No words found to read."
        }
    }
}
