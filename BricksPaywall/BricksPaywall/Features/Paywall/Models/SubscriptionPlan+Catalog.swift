import Foundation

/// Stubbed product data (what StoreKit would return).
enum StubStorefront {
    static let locale = Locale(identifier: "en_US")
    static let currencyCode = "USD"
}

extension SubscriptionPlan {
    static let yearly = SubscriptionPlan(
        id: .yearly,
        period: .year,
        price: Decimal(sign: .plus, exponent: -2, significand: 12999),
        currencyCode: StubStorefront.currencyCode,
        freeTrialDays: nil,
        savings: Decimal(sign: .plus, exponent: -2, significand: 30),
        isBestValue: true
    )

    static let monthly = SubscriptionPlan(
        id: .monthly,
        period: .month,
        price: Decimal(sign: .plus, exponent: -2, significand: 1499),
        currencyCode: StubStorefront.currencyCode,
        freeTrialDays: 7,
        savings: nil,
        isBestValue: false
    )

    static let catalog: [SubscriptionPlan] = [yearly, monthly]
}
