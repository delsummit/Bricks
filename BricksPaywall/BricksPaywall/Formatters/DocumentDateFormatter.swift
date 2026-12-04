import Foundation

struct DocumentDateFormatter {
    let locale: Locale

    init(locale: Locale = .appLanguage) {
        self.locale = locale
    }

    func string(from date: Date) -> String {
        date.formatted(Date.FormatStyle(
            date: .abbreviated, time: .omitted, locale: locale,
            calendar: .publication, timeZone: Calendar.publication.timeZone))
    }
}
