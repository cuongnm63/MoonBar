import Foundation

extension Calendar {
    static var moonBar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: "en_US")
        calendar.firstWeekday = Calendar.autoupdatingCurrent.firstWeekday
        return calendar
    }
}
