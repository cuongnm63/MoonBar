import UserNotifications

@MainActor
final class ReminderScheduler: NSObject, UNUserNotificationCenterDelegate {
    private let store: ReminderStore
    private let center = UNUserNotificationCenter.current()
    private var task: Task<Void, Never>?

    init(store: ReminderStore) {
        self.store = store
        super.init()
        center.delegate = self
        store.onChange = { [weak self] in self?.reschedule() }
    }

    func reschedule() {
        task?.cancel()
        task = Task {
            guard !store.settings.leadDays.isEmpty else {
                store.isDenied = false
                return center.removeAllPendingNotificationRequests()
            }

            let isGranted = (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
            guard !Task.isCancelled else { return }
            store.isDenied = !isGranted

            if isGranted { replacePendingRequests() }
        }
    }

    // Not async, so a newer reschedule cannot interleave with the loop
    private func replacePendingRequests() {
        center.removeAllPendingNotificationRequests()
        let calendar = Calendar.moonBar
        for reminder in Reminder.upcoming(after: .now, settings: store.settings, calendar: calendar) {
            let content = UNMutableNotificationContent()
            content.title = reminder.title
            content.body = reminder.body
            content.sound = .default
            let components = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: reminder.fireDate)
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
            center.add(UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger))
        }
    }

    // Without this, macOS hides the banner while MoonBar is the active app
    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter, willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .list, .sound]
    }
}
