import Testing
import Foundation
@testable import BricksPaywall

@MainActor @Suite struct FormatterTests {
    private let enUS = Locale(identifier: "en_US")

    @Test func priceYearly() {
        let price = PriceFormatter(locale: enUS).string(from: Decimal(sign: .plus, exponent: -2, significand: 12999), currencyCode: "USD")
        #expect(price == "$129.99")
    }

    @Test func priceMonthly() {
        let price = PriceFormatter(locale: enUS).string(from: Decimal(sign: .plus, exponent: -2, significand: 1499), currencyCode: "USD")
        #expect(price == "$14.99")
    }

    @Test func priceRoundsPerMonth() {
        let perMonth = Decimal(sign: .plus, exponent: -2, significand: 12999) / 12
        #expect(PriceFormatter(locale: enUS).string(from: perMonth, currencyCode: "USD") == "$10.83")
    }

    @Test func percentWhole() {
        let fraction = Decimal(sign: .plus, exponent: -1, significand: 3)
        #expect(PercentFormatter(locale: enUS).string(fromFraction: fraction) == "30%")
    }

    @Test func percentRounds() {
        let fraction = Decimal(sign: .plus, exponent: -4, significand: 2775)
        #expect(PercentFormatter(locale: enUS).string(fromFraction: fraction) == "28%")
    }

    @Test(arguments: [1_796_344_200.0, 1_796_427_000.0])
    func documentDateIgnoresDeviceTimeZone(secondsSince1970: Double) {
        // 2026-12-04T00:30:00Z and 2026-12-04T23:30:00Z
        let date = Date(timeIntervalSince1970: secondsSince1970)
        #expect(DocumentDateFormatter(locale: enUS).string(from: date) == "Dec 4, 2026")
    }

    @Test func l10nResolvesCatalog() {
        #expect(L10n.Paywall.Plan.pricePerMonth("$10.83") == "$10.83 / month")
        #expect(L10n.Paywall.Plan.trialThenMonthly(days: 7) == "7-day free trial, then billed monthly")
        #expect(L10n.Paywall.title == "Premium Bricks")
    }
}
