import Foundation
import Testing
@testable import BricksPaywall

@MainActor
@Suite struct HomeViewModelTests {
    private func makeSUT(script: [PurchaseOutcome] = [.success]) -> HomeViewModel {
        let locale = Locale(identifier: "en_US")
        return HomeViewModel(
            plans: SubscriptionPlan.catalog,
            purchaseService: StubPurchaseService(script: script, latency: .zero),
            documentService: StubLegalDocumentService(latency: .zero),
            haptics: HapticsSpy(),
            priceFormatter: PriceFormatter(locale: locale),
            percentFormatter: PercentFormatter(locale: locale)
        )
    }

    @Test func paywallOpensAtLaunchClosesAndReopens() {
        let sut = makeSUT()
        #expect(sut.isPaywallPresented)
        sut.makePaywallViewModel().close()
        #expect(!sut.isPaywallPresented)
        sut.openPaywall()
        #expect(sut.isPaywallPresented)
    }

    @Test func closingAfterPurchaseShowsActiveSubscription() async {
        let sut = makeSUT()
        let paywall = sut.makePaywallViewModel()
        await paywall.purchase()
        paywall.close()
        #expect(sut.isSubscribed)
        #expect(sut.statusText == "Subscription active")
    }

    @Test func closingWithoutPurchaseShowsNoSubscription() {
        let sut = makeSUT()
        sut.makePaywallViewModel().close()
        #expect(!sut.isSubscribed)
        #expect(sut.statusText == "No active subscription")
    }

    @Test func closingAfterFailedPurchaseShowsNoSubscription() async {
        let sut = makeSUT(script: [.failure])
        let paywall = sut.makePaywallViewModel()
        await paywall.purchase()
        paywall.close()
        #expect(!sut.isSubscribed)
    }

    @Test func reopenedPaywallShowsPurchasedPlan() async {
        let sut = makeSUT()
        let first = sut.makePaywallViewModel()
        first.selectPlan(.monthly)
        await first.purchase()
        first.close()

        sut.openPaywall()
        let second = sut.makePaywallViewModel()
        #expect(second.purchaseState == .purchased)
        #expect(second.selectedPlanID == .monthly)
        #expect(second.ctaTitle == "Subscribed")
    }
}
