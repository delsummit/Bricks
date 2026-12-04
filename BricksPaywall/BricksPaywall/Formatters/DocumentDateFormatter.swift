import Foundation

struct DocumentDateFormatter {
    let locale: Locale

    init(locale: Locale = .appLanguage) {
        self.locale = locale
    }

    func string(from date: Date) -> String {
        date.formatted(.dateTime.month(.abbreviated).day().year().locale(locale))
    }
}
