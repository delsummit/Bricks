import Foundation

struct SubscriptionPlan: Identifiable, Equatable {
    enum ID: Hashable { case yearly, monthly }

    let id: ID
    let period: BillingPeriod
    let price: Decimal
    let currencyCode: String
    let freeTrialDays: Int?
    /// Marketing figure vs. monthly billing, fraction 0...1; comes with the product data.
    let savings: Decimal?
    let isBestValue: Bool

    var pricePerMonth: Decimal { price / Decimal(period.months) }
}
