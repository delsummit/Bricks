import Foundation

struct PriceFormatter {
    let locale: Locale

    func string(from amount: Decimal, currencyCode: String) -> String {
        amount.formatted(.currency(code: currencyCode).locale(locale))
    }
}
