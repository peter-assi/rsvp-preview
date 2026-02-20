import Foundation
import RSVPPreviewReaderCore

final class SettingsStore {
    private let defaults: UserDefaults
    private let settingsKey = "rsvpPreviewReader.settings.v1"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func loadSettings() -> ReaderSettings {
        guard let data = defaults.data(forKey: settingsKey) else {
            return .default
        }

        do {
            return try JSONDecoder().decode(ReaderSettings.self, from: data).normalized()
        } catch {
            return .default
        }
    }

    func saveSettings(_ settings: ReaderSettings) {
        do {
            let encoded = try JSONEncoder().encode(settings.normalized())
            defaults.set(encoded, forKey: settingsKey)
        } catch {
            assertionFailure("Failed to persist reader settings: \(error)")
        }
    }
}
