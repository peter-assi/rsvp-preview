import Foundation

enum PlaybackStatus: String {
    case idle
    case running
    case paused
    case stopped

    var isActive: Bool {
        self == .running || self == .paused
    }
}
