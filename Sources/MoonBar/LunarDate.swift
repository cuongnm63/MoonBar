import Foundation

struct LunarDate {
    let day: Int
    let month: Int
    let isLeapMonth: Bool

    init(_ date: Date, timeZone: TimeZone) {
        var calendar = Calendar(identifier: .vietnamese)
        calendar.timeZone = timeZone
        let components = calendar.dateComponents([.month, .day], from: date)
        day = components.day!
        month = components.month!
        isLeapMonth = components.isLeapMonth ?? false
    }

    // "ÂL" = "âm lịch" (lunar calendar)
    var menuBarTitle: String { "\(dayAndMonth) ÂL" }

    var cellLabel: String { day == 1 ? dayAndMonth : "\(day)" }

    var isFirstOrFifteenth: Bool { day == 1 || day == 15 }

    // "N" = "nhuận" (leap)
    private var dayAndMonth: String { "\(day)/\(month)\(isLeapMonth ? "N" : "")" }
}
