import Foundation
import Testing
@testable import MoonBar

private let calendar: Calendar = {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "Asia/Ho_Chi_Minh")!
    return calendar
}()

private func date(_ year: Int, _ month: Int, _ day: Int, _ hour: Int, _ minute: Int = 0) -> Date {
    calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute))!
}

private func upcoming(after now: Date, _ settings: ReminderSettings) -> [Reminder] {
    Reminder.upcoming(after: now, settings: settings, calendar: calendar)
}

// Around these dates, lunar 15/11 is December 23, 2026 and lunar 1/12 is January 8, 2027

@Test func remindsOneDayBeforeTheFirstAndFifteenth() {
    let reminders = upcoming(after: date(2026, 12, 16, 12), ReminderSettings(leadDays: [1], hour: 9, minute: 30))
    #expect(reminders.prefix(2) == [
        Reminder(fireDate: date(2026, 12, 22, 9, 30), title: "Tomorrow is 15/11 ÂL", body: "Wednesday, 23/12/2026"),
        Reminder(fireDate: date(2027, 1, 7, 9, 30), title: "Tomorrow is 1/12 ÂL", body: "Friday, 8/1/2027"),
    ])
}

@Test func remindsTwiceWhenBothLeadDaysAreOn() {
    let reminders = upcoming(after: date(2026, 12, 16, 12), ReminderSettings(leadDays: [1, 2], hour: 9, minute: 0))
    #expect(reminders.prefix(2).map(\.fireDate) == [date(2026, 12, 21, 9), date(2026, 12, 22, 9)])
    #expect(reminders.prefix(2).map(\.title) == ["In 2 days: 15/11 ÂL", "Tomorrow is 15/11 ÂL"])
}

@Test func skipsRemindersWhoseTimeHasPassed() {
    let settings = ReminderSettings(leadDays: [1], hour: 9, minute: 0)
    #expect(upcoming(after: date(2026, 12, 22, 8, 59), settings).first?.fireDate == date(2026, 12, 22, 9))
    #expect(upcoming(after: date(2026, 12, 22, 9), settings).first?.fireDate == date(2027, 1, 7, 9))
}

@Test func sendsNothingWhenAllLeadDaysAreOff() {
    #expect(upcoming(after: date(2026, 12, 16, 12), ReminderSettings(leadDays: [])).isEmpty)
}

@Test func coversAYearWithinTheSystemLimit() throws {
    let reminders = upcoming(after: date(2026, 12, 16, 12), ReminderSettings(leadDays: [1, 2]))
    // The system keeps at most 64 pending notifications per app
    #expect(reminders.count <= 64)
    #expect(try #require(reminders.last).fireDate > date(2027, 11, 25, 0))
}

@MainActor @Test func settingsPersistAndReportChanges() throws {
    let suite = "MoonBarTests.\(UUID().uuidString)"
    let defaults = try #require(UserDefaults(suiteName: suite))
    defer { defaults.removePersistentDomain(forName: suite) }

    let store = ReminderStore(defaults: defaults)
    #expect(store.settings == ReminderSettings())
    var changes = 0
    store.onChange = { changes += 1 }
    store.settings = ReminderSettings(leadDays: [2], hour: 20, minute: 15)

    #expect(changes == 1)
    #expect(ReminderStore(defaults: defaults).settings == ReminderSettings(leadDays: [2], hour: 20, minute: 15))
}
