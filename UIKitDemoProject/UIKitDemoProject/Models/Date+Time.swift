import Foundation

extension Date {
    /// Formats a date as "Today at [time]" or "[date] at [time]" using the current locale.
    var dayandTimeText: String {
        let timeText = formatted(date: .omitted, time: .shortened)
        if Locale.current.calendar.isDateInToday(self) {
            let timeFormat = NSLocalizedString(
                "Today at %@",
                comment: "Today at time format string"
            )
            return String(format: timeFormat, timeText)
        }

        let dateText = formatted(.dateTime.month(.abbreviated).day())
        let dateAndTimeFormat = NSLocalizedString(
            "%@ at %@",
            comment: "Date and time format string"
        )
        return String(format: dateAndTimeFormat, dateText, timeText)
    }

    /// Returns "Today" for today's date, otherwise a localized weekday and date.
    var datText: String {
        if Locale.current.calendar.isDateInToday(self) {
            return NSLocalizedString("Today", comment: "Today due date description")
        }

        return formatted(.dateTime.month().day().weekday(.wide))
    }
}
