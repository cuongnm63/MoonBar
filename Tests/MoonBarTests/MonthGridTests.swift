import Foundation
import Testing
@testable import MoonBar

private let monday = 2
private let sunday = 1

private func makeCalendar(firstWeekday: Int = monday) -> Calendar {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "Asia/Ho_Chi_Minh")!
    calendar.firstWeekday = firstWeekday
    return calendar
}

private func grid(
    today: (year: Int, month: Int, day: Int),
    monthOffset: Int = 0,
    calendar: Calendar = makeCalendar()
) throws -> MonthGrid {
    let components = DateComponents(year: today.year, month: today.month, day: today.day, hour: 12)
    return MonthGrid(today: try #require(calendar.date(from: components)), monthOffset: monthOffset, calendar: calendar)
}

@Test func alwaysFillsSixWeeks() throws {
    #expect(try grid(today: (2026, 12, 16)).days.count == 42)
    #expect(try grid(today: (2027, 2, 1)).days.count == 42)
}

@Test func padsWithNeighboringMonths() throws {
    let days = try grid(today: (2026, 12, 16)).days
    #expect(days.map(\.solarDay) == [30] + Array(1...31) + Array(1...10))
    #expect(days.map(\.isInMonth) == [false] + Array(repeating: true, count: 31) + Array(repeating: false, count: 10))
}

@Test func startsOnTheCalendarsFirstWeekday() throws {
    let mondayFirst = try grid(today: (2026, 12, 16))
    #expect(mondayFirst.weekdaySymbols == ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"])

    let sundayFirst = try grid(today: (2026, 12, 16), calendar: makeCalendar(firstWeekday: sunday))
    #expect(sundayFirst.weekdaySymbols == ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"])
    #expect(sundayFirst.days.prefix(3).map(\.solarDay) == [29, 30, 1])
}

@Test func pairsEachSolarDayWithItsLunarDay() throws {
    let days = try grid(today: (2026, 12, 16)).days.filter(\.isInMonth)
    #expect(days.count == 31)
    #expect(days.first { $0.solarDay == 8 }?.lunar.cellLabel == "30")
    #expect(days.first { $0.solarDay == 9 }?.lunar.cellLabel == "1/11")
    #expect(days.first { $0.solarDay == 16 }?.lunar.cellLabel == "8")
}

@Test func marksOnlyToday() throws {
    #expect(try grid(today: (2026, 12, 16)).days.filter(\.isToday).map(\.solarDay) == [16])
    #expect(try grid(today: (2026, 12, 16), monthOffset: 2).days.filter(\.isToday).isEmpty)
}

@Test func movesByWholeMonths() throws {
    #expect(try grid(today: (2026, 12, 16)).title == "December 2026")
    #expect(try grid(today: (2026, 12, 16), monthOffset: 1).title == "January 2027")
    #expect(try grid(today: (2026, 1, 31), monthOffset: 1).title == "February 2026")
    #expect(try grid(today: (2026, 1, 31), monthOffset: -2).title == "November 2025")
}
