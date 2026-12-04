import Foundation

struct PercentFormatter {
    private static let fractionDigits = 0

    let locale: Locale

    func string(fromFraction value: Decimal) -> String {
        value.formatted(.percent.precision(.fractionLength(Self.fractionDigits)).locale(locale))
    }
}
