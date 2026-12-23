import Foundation

/// Loads and saves the reminder collection as a single versioned JSON value in UserDefaults.
final class ReminderStore {
    static let shared = ReminderStore()

    private let defaults: UserDefaults
    private let storageKey = "reminderStore.reminders.v1"
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    private init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    /// Returns saved reminders, or starter data when this is the first launch.
    func load() -> [Reminder] {
        guard let data = defaults.data(forKey: storageKey),
              let reminders = try? decoder.decode([Reminder].self, from: data) else {
            return Reminder.sampleData
        }

        return reminders
    }

    /// Replaces the saved collection after a create, edit, or completion change.
    func save(_ reminders: [Reminder]) throws {
        let data = try encoder.encode(reminders)
        defaults.set(data, forKey: storageKey)
    }
}
