import Foundation
import Observation

@MainActor @Observable
final class ReminderStore {
    var settings: ReminderSettings {
        didSet {
            defaults.set(try? JSONEncoder().encode(settings), forKey: Self.key)
            onChange()
        }
    }
    var isDenied = false

    @ObservationIgnored var onChange: () -> Void = {}
    @ObservationIgnored private let defaults: UserDefaults
    private static let key = "reminderSettings"

    init(defaults: UserDefaults) {
        self.defaults = defaults
        settings = defaults.data(forKey: Self.key)
            .flatMap { try? JSONDecoder().decode(ReminderSettings.self, from: $0) } ?? ReminderSettings()
    }
}
