import Combine
import Foundation
import Testing
@testable import BricksPaywall

@MainActor
@Suite struct PaywallViewModelTests {
    private final class CloseCounter {
        var count = 0
    }

    private struct SUT {
        let viewModel: PaywallViewModel
        let haptics: HapticsSpy
        let closes: CloseCounter
    }

    private func makeSUT(
        script: [PurchaseOutcome] = [.success],
        latency: Duration = .zero,
        plans: [SubscriptionPlan]? = nil,
        purchaseService: PurchaseServicing? = nil
    ) -> SUT {
        let haptics = HapticsSpy()
        let closes = CloseCounter()
        let locale = Locale(identifier: "en_US")
        let viewModel = PaywallViewModel(
            plans: plans ?? SubscriptionPlan.catalog,
            purchaseService: purchaseService ?? StubPurchaseService(script: script, latency: latency),
            documentService: StubLegalDocumentService(latency: .zero),
            haptics: haptics,
            priceFormatter: PriceFormatter(locale: locale),
            percentFormatter: PercentFormatter(locale: locale),
            onClose: { closes.count += 1 }
        )
        return SUT(viewModel: viewModel, haptics: haptics, closes: closes)
    }

    @Test func dismissingAbsentAlertDoesNotPublish() {
        let vm = makeSUT().viewModel
        var emissions = 0
        let subscription = vm.objectWillChange.sink { emissions += 1 }
        vm.isAlertPresented = false
        #expect(emissions == 0)
        subscription.cancel()
    }

    @Test func initialState() {
        let vm = makeSUT().viewModel
        #expect(vm.selectedPlanID == .yearly)
        #expect(vm.purchaseState == .idle)
        #expect(vm.path.isEmpty)
        #expect(vm.alert == nil)
        #expect(vm.ctaTitle == "Continue")
        #expect(vm.canPurchase)
    }

    @Test func planOptionsMatchFigmaCopy() {
        let options = makeSUT().viewModel.planOptions
        #expect(options == [
            PlanOption(id: .yearly, title: "Yearly", badge: "Best value",
                       details: ["$10.83 / month", "Save 30%"], price: "$129.99"),
            PlanOption(id: .monthly, title: "Monthly", badge: nil,
                       details: ["7-day free trial, then billed monthly"], price: "$14.99")
        ])
    }

    @Test func selectingAnotherPlanPlaysSelectionHaptic() {
        let sut = makeSUT()
        sut.viewModel.selectPlan(.monthly)
        #expect(sut.viewModel.selectedPlanID == .monthly)
        #expect(sut.haptics.played == [.selection])
    }

    @Test func ctaOffersFreeTrialOnlyForPlanWithTrial() {
        let vm = makeSUT().viewModel
        vm.selectPlan(.monthly)
        #expect(vm.ctaTitle == "Start Free Trial")
        vm.selectPlan(.yearly)
        #expect(vm.ctaTitle == "Continue")
    }

    @Test func ctaSaysSubscribedAfterBuyingTrialPlan() async {
        let vm = makeSUT().viewModel
        vm.selectPlan(.monthly)
        await vm.purchase()
        #expect(vm.ctaTitle == "Subscribed")
    }

    @Test func selectingCurrentPlanIsSilent() {
        let sut = makeSUT()
        sut.viewModel.selectPlan(.yearly)
        #expect(sut.haptics.played.isEmpty)
    }

    @Test func successfulPurchase() async {
        let sut = makeSUT(script: [.success])
        let vm = sut.viewModel
        await vm.purchase()
        #expect(vm.purchaseState == .purchased)
        #expect(sut.haptics.played == [.success])
        #expect(vm.alert == .purchaseSucceeded)
        #expect(vm.ctaTitle == "Subscribed")
        #expect(!vm.canPurchase)
        #expect(!vm.canSelectPlan)
    }

    @Test(arguments: [SubscriptionPlan.ID.yearly, .monthly])
    func purchasePassesSelectedPlanToService(planID: SubscriptionPlan.ID) async {
        let service = PurchaseServiceSpy()
        let vm = makeSUT(purchaseService: service).viewModel
        vm.selectPlan(planID)
        await vm.purchase()
        #expect(service.purchasedPlans.map(\.id) == [planID])
    }

    @Test func failedPurchase() async {
        let sut = makeSUT(script: [.failure])
        let vm = sut.viewModel
        await vm.purchase()
        #expect(vm.purchaseState == .idle)
        #expect(sut.haptics.played == [.failure])
        #expect(vm.alert == .purchaseFailed)
        #expect(vm.canPurchase)
    }

    @Test func retryAfterFailureSucceeds() async {
        let sut = makeSUT(script: [.failure, .success])
        let vm = sut.viewModel
        await vm.purchase()
        #expect(vm.alert == .purchaseFailed)
        vm.isAlertPresented = false
        #expect(vm.alert == nil)
        await vm.purchase()
        #expect(vm.purchaseState == .purchased)
        #expect(sut.haptics.played == [.failure, .success])
    }

    @Test func inputIsIgnoredWhilePurchasing() async {
        let sut = makeSUT(latency: .milliseconds(200))
        let vm = sut.viewModel
        let task = Task { await vm.purchase() }
        var attempts = 0
        while !vm.isPurchasing && attempts < 1000 {
            await Task.yield()
            attempts += 1
        }
        #expect(vm.isPurchasing)

        vm.selectPlan(.monthly)
        vm.openDocument(.termsOfUse)
        vm.close()
        await vm.purchase()
        await vm.restore()

        #expect(vm.selectedPlanID == .yearly)
        #expect(sut.haptics.played.isEmpty)
        #expect(vm.path.isEmpty)
        #expect(sut.closes.count == 0)
        #expect(vm.isPurchasing)

        await task.value
        #expect(vm.purchaseState == .purchased)
    }

    @Test func restoreWithNothingToRestoreKeepsPaywallOpen() async {
        let sut = makeSUT()
        let vm = sut.viewModel
        await vm.restore()
        #expect(vm.purchaseState == .idle)
        #expect(vm.alert == .nothingToRestore)
        #expect(sut.haptics.played.isEmpty)
        #expect(vm.canPurchase)
    }

    @Test func restoreActivatesEarlierPurchase() async throws {
        let service = StubPurchaseService(script: [.success], latency: .zero)
        let sut = makeSUT(purchaseService: service)
        let vm = sut.viewModel
        #expect(vm.purchaseState == .idle)
        try await service.purchase(.yearly) // bought outside this paywall
        await vm.restore()
        #expect(vm.purchaseState == .purchased)
        #expect(vm.alert == .restoreSucceeded)
        #expect(vm.ctaTitle == "Subscribed")
        #expect(sut.haptics.played == [.success])
        #expect(!vm.canPurchase)
    }

    @Test func restoreAfterPurchaseKeepsSubscription() async {
        let sut = makeSUT(script: [.success])
        let vm = sut.viewModel
        await vm.purchase()
        vm.isAlertPresented = false
        await vm.restore()
        #expect(vm.purchaseState == .purchased)
        #expect(vm.alert == .restoreSucceeded)
    }

    @Test func inputIsIgnoredWhileRestoring() async {
        let sut = makeSUT(latency: .milliseconds(200))
        let vm = sut.viewModel
        let task = Task { await vm.restore() }
        var attempts = 0
        while !vm.isRestoring && attempts < 1000 {
            await Task.yield()
            attempts += 1
        }
        #expect(vm.isRestoring)

        vm.selectPlan(.monthly)
        vm.openDocument(.termsOfUse)
        vm.close()
        await vm.purchase()
        await vm.restore()

        #expect(vm.selectedPlanID == .yearly)
        #expect(sut.haptics.played.isEmpty)
        #expect(vm.path.isEmpty)
        #expect(sut.closes.count == 0)
        #expect(vm.isRestoring)

        await task.value
        #expect(vm.purchaseState == .idle)
        #expect(vm.alert == .nothingToRestore)
    }

    @Test func inputIsIgnoredAfterPurchase() async {
        let sut = makeSUT()
        let vm = sut.viewModel
        await vm.purchase()
        vm.selectPlan(.monthly)
        await vm.purchase()
        #expect(vm.selectedPlanID == .yearly)
        #expect(sut.haptics.played == [.success])
    }

    @Test func openDocumentPushesAndCloseCallsBack() {
        let sut = makeSUT()
        sut.viewModel.openDocument(.privacyPolicy)
        #expect(sut.viewModel.path == [.privacyPolicy])
        sut.viewModel.close()
        #expect(sut.closes.count == 1)
    }

    @Test func emptyPlansCannotBePurchased() async {
        let sut = makeSUT(plans: [])
        let vm = sut.viewModel
        #expect(vm.selectedPlanID == nil)
        #expect(!vm.canPurchase)
        await vm.purchase()
        #expect(vm.purchaseState == .idle)
        #expect(sut.haptics.played.isEmpty)
    }
}
