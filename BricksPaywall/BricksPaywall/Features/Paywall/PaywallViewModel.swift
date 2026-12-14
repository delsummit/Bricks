import Combine
import Foundation

final class PaywallViewModel: ObservableObject {
    let planOptions: [PlanOption]
    let advantages: [PaywallAdvantage] = PaywallAdvantage.allCases
    let documents: [LegalDocumentKind] = LegalDocumentKind.allCases

    @Published private(set) var selectedPlanID: SubscriptionPlan.ID?
    @Published private(set) var purchaseState: PurchaseState = .idle
    @Published var alert: PaywallAlert?
    /// `NavigationStack` path of the pushed legal documents.
    @Published var path: [LegalDocumentKind] = []

    private let plans: [SubscriptionPlan]
    private let purchaseService: PurchaseServicing
    private let documentService: LegalDocumentProviding
    private let haptics: HapticsPlaying
    private let onClose: () -> Void

    var isPurchasing: Bool { purchaseState == .purchasing }
    var isRestoring: Bool { purchaseState == .restoring }
    /// A purchase or a restore is in flight: navigation and closing are blocked.
    var isBusy: Bool { isPurchasing || isRestoring }
    var canSelectPlan: Bool { purchaseState == .idle }
    var canPurchase: Bool { purchaseState == .idle && selectedPlanID != nil }
    var ctaTitle: String {
        if purchaseState == .purchased { return L10n.Paywall.subscribedButton }
        if selectedPlan?.freeTrialDays != nil { return L10n.Paywall.startTrialButton }
        return L10n.Paywall.continueButton
    }
    var isAlertPresented: Bool {
        get { alert != nil }
        set { if !newValue, alert != nil { alert = nil } }
    }

    init(
        plans: [SubscriptionPlan],
        purchaseService: PurchaseServicing,
        documentService: LegalDocumentProviding,
        haptics: HapticsPlaying,
        priceFormatter: PriceFormatter,
        percentFormatter: PercentFormatter,
        onClose: @escaping () -> Void
    ) {
        self.plans = plans
        self.purchaseService = purchaseService
        self.documentService = documentService
        self.haptics = haptics
        self.onClose = onClose
        self.planOptions = plans.map { Self.option(for: $0, priceFormatter: priceFormatter, percentFormatter: percentFormatter) }
        if let activePlanID = purchaseService.activePlanID {
            self.selectedPlanID = activePlanID
            self.purchaseState = .purchased
        } else {
            self.selectedPlanID = plans.first(where: \.isBestValue)?.id ?? plans.first?.id
        }
    }

    func selectPlan(_ id: SubscriptionPlan.ID) {
        guard canSelectPlan, id != selectedPlanID, plans.contains(where: { $0.id == id }) else { return }
        selectedPlanID = id
        haptics.play(.selection)
    }

    func purchase() async {
        guard canPurchase, let plan = selectedPlan else { return }
        purchaseState = .purchasing
        do {
            try await purchaseService.purchase(plan)
            purchaseState = .purchased
            haptics.play(.success)
            alert = .purchaseSucceeded
        } catch {
            purchaseState = .idle
            haptics.play(.failure)
            alert = .purchaseFailed
        }
    }

    /// A found subscription activates the paywall's purchased state; otherwise the state before the restore comes back.
    func restore() async {
        guard !isBusy else { return }
        let previousState = purchaseState
        purchaseState = .restoring
        switch await purchaseService.restore() {
        case .restored:
            purchaseState = .purchased
            haptics.play(.success)
            alert = .restoreSucceeded
        case .nothingToRestore:
            purchaseState = previousState
            alert = .nothingToRestore
        }
    }

    func openDocument(_ kind: LegalDocumentKind) {
        guard !isBusy else { return }
        path.append(kind)
    }

    func close() {
        guard !isBusy else { return }
        onClose()
    }

    func makeDocumentViewModel(for kind: LegalDocumentKind) -> LegalDocumentViewModel {
        LegalDocumentViewModel(kind: kind, service: documentService)
    }

    private var selectedPlan: SubscriptionPlan? {
        plans.first { $0.id == selectedPlanID }
    }

    private static func option(
        for plan: SubscriptionPlan,
        priceFormatter: PriceFormatter,
        percentFormatter: PercentFormatter
    ) -> PlanOption {
        var details: [String] = []
        if let days = plan.freeTrialDays {
            details.append(plan.period == .year
                ? L10n.Paywall.Plan.trialThenYearly(days: days)
                : L10n.Paywall.Plan.trialThenMonthly(days: days))
        }
        if plan.period.months > 1 {
            details.append(L10n.Paywall.Plan.pricePerMonth(
                priceFormatter.string(from: plan.pricePerMonth, currencyCode: plan.currencyCode)))
        }
        if let savings = plan.savings {
            details.append(L10n.Paywall.Plan.savings(percentFormatter.string(fromFraction: savings)))
        }
        return PlanOption(
            id: plan.id,
            title: plan.period == .year ? L10n.Paywall.Plan.yearly : L10n.Paywall.Plan.monthly,
            badge: plan.isBestValue ? L10n.Paywall.Plan.bestValue : nil,
            details: details,
            price: priceFormatter.string(from: plan.price, currencyCode: plan.currencyCode)
        )
    }
}
