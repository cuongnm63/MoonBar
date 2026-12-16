import Foundation

struct MonthGrid {
    struct Day {
        let date: Date
        let solarDay: Int
        let lunar: LunarDate
        let isInMonth: Bool
        let isToday: Bool
    }

    let title: String
    let weekdaySymbols: [String]
    let days: [Day]

    init(today: Date, monthOffset: Int, calendar: Calendar) {
        let dateInMonth = calendar.date(byAdding: .month, value: monthOffset, to: today)!
        let monthStart = calendar.dateInterval(of: .month, for: dateInMonth)!.start
        let leadingDays = (calendar.component(.weekday, from: monthStart) - calendar.firstWeekday + 7) % 7

        var style = Date.FormatStyle(calendar: calendar, timeZone: calendar.timeZone)
        style.locale = calendar.locale ?? .autoupdatingCurrent
        title = monthStart.formatted(style.month(.wide).year())

        let symbols = calendar.shortWeekdaySymbols
        let first = calendar.firstWeekday - 1
        weekdaySymbols = Array(symbols[first...] + symbols[..<first])

        // Always six weeks, so the popover keeps its size from month to month
        days = (0..<42).map { index in
            let date = calendar.date(byAdding: .day, value: index - leadingDays, to: monthStart)!
            return Day(
                date: date,
                solarDay: calendar.component(.day, from: date),
                lunar: LunarDate(date, timeZone: calendar.timeZone),
                isInMonth: calendar.isDate(date, equalTo: monthStart, toGranularity: .month),
                isToday: calendar.isDate(date, inSameDayAs: today)
            )
        }
    }
}
