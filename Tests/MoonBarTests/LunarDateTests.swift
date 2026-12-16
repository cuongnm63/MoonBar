import Foundation
import Testing
@testable import MoonBar

private func lunarDate(_ localTime: String, in timeZone: String = "Asia/Ho_Chi_Minh") throws -> LunarDate {
    let timeZone = try #require(TimeZone(identifier: timeZone))
    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.timeZone = timeZone
    formatter.dateFormat = "yyyy-MM-dd HH:mm"
    let date = try #require(formatter.date(from: localTime))
    return LunarDate(date, timeZone: timeZone)
}

private func title(_ localTime: String, in timeZone: String = "Asia/Ho_Chi_Minh") throws -> String {
    try lunarDate(localTime, in: timeZone).menuBarTitle
}

@Test func showsLunarDayAndMonth() throws {
    #expect(try title("2026-12-13 12:00") == "5/11 ÂL")
}

@Test func marksLeapMonth() throws {
    #expect(try title("2025-07-25 12:00") == "1/6N ÂL")
}

@Test func followsVietnameseRatherThanChineseCalendar() throws {
    // Tet 2007 fell one day earlier in Vietnam than in China
    #expect(try title("2007-02-17 12:00") == "1/1 ÂL")
}

@Test func changesAtLocalMidnight() throws {
    #expect(try title("2026-02-16 23:59") == "29/12 ÂL")
    #expect(try title("2026-02-17 00:00") == "1/1 ÂL")
}

@Test func usesTheLocalDateOutsideVietnam() throws {
    #expect(try title("2007-02-17 00:00", in: "America/Los_Angeles") == "1/1 ÂL")
    #expect(try title("2007-02-17 23:59", in: "America/Los_Angeles") == "1/1 ÂL")
}

@Test func cellShowsOnlyTheLunarDay() throws {
    #expect(try lunarDate("2026-12-16 12:00").cellLabel == "8")
}

@Test func cellShowsTheMonthOnTheFirstLunarDay() throws {
    #expect(try lunarDate("2026-12-09 12:00").cellLabel == "1/11")
    #expect(try lunarDate("2025-07-25 12:00").cellLabel == "1/6N")
}

@Test func onlyTheFirstAndFifteenthAreSpecial() throws {
    // Lunar month 11 of 2026 runs from December 9 to January 7
    let special = try (9...31).filter { try lunarDate("2026-12-\($0) 12:00").isFirstOrFifteenth }
    #expect(special == [9, 23])
}
