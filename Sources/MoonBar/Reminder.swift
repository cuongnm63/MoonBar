import Foundation

struct ReminderSettings: Codable, Equatable {
    var leadDays: Set<Int> = [1]
    var hour = 9
    var minute = 0
}

struct Reminder: Equatable {
    let fireDate: Date
    let title: String
    let body: String

    static func upcoming(after now: Date, settings: ReminderSettings, calendar: Calendar) -> [Reminder] {
        let today = calendar.startOfDay(for: now)
        // One year ahead is at most 52 reminders; the system keeps only 64 pending per app
        return (0...365).flatMap { offset -> [Reminder] in
            let date = calendar.date(byAdding: .day, value: offset, to: today)!
            let lunar = LunarDate(date, timeZone: calendar.timeZone)
            guard lunar.isFirstOrFifteenth else { return [] }

            return settings.leadDays.sorted(by: >).compactMap { lead in
                let fireDay = calendar.date(byAdding: .day, value: -lead, to: date)!
                guard
                    let fireDate = calendar.date(
                        bySettingHour: settings.hour, minute: settings.minute, second: 0, of: fireDay),
                    fireDate > now
                else { return nil }

                let solar = calendar.dateComponents([.year, .month, .day, .weekday], from: date)
                let weekday = calendar.weekdaySymbols[solar.weekday! - 1]
                return Reminder(
                    fireDate: fireDate,
                    title: lead == 1 ? "Tomorrow is \(lunar.menuBarTitle)" : "In \(lead) days: \(lunar.menuBarTitle)",
                    body: "\(weekday), \(solar.day!)/\(solar.month!)/\(solar.year!)"
                )
            }
        }
    }
}
