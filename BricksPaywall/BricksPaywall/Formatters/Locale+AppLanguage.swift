import Foundation

extension Locale {
    /// Locale of the UI language, so dates never mix languages with the localized strings.
    static var appLanguage: Locale {
        Locale(identifier: Bundle.main.preferredLocalizations.first ?? "en")
    }
}
