import Foundation

struct DocumentDateFormatter {
    /// A publication date is a calendar day: Gregorian + GMT, independent of the device calendar and zone.
    private static let calendar = Calendar(identifier: .gregorian)
    private static let timeZone = TimeZone.gmt

    let locale: Locale

    init(locale: Locale = .appLanguage) {
        self.locale = locale
    }

    func string(from date: Date) -> String {
        date.formatted(Date.FormatStyle(
            date: .abbreviated, time: .omitted, locale: locale,
            calendar: Self.calendar, timeZone: Self.timeZone))
    }
}
