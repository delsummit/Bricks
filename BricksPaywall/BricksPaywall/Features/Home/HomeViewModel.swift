import Combine
import Foundation

final class HomeViewModel: ObservableObject {
    /// `true` from the start: the paywall opens at launch.
    @Published var isPaywallPresented = true {
        didSet { if !isPaywallPresented { updateSubscription() } }
    }
    @Published private(set) var isSubscribed: Bool

    private let plans: [SubscriptionPlan]
    private let purchaseService: PurchaseServicing
    private let documentService: LegalDocumentProviding
    private let haptics: HapticsPlaying
    private let priceFormatter: PriceFormatter
    private let percentFormatter: PercentFormatter

    var statusText: String { isSubscribed ? L10n.Home.subscriptionActive : L10n.Home.noSubscription }

    init(
        plans: [SubscriptionPlan],
        purchaseService: PurchaseServicing,
        documentService: LegalDocumentProviding,
        haptics: HapticsPlaying,
        priceFormatter: PriceFormatter,
        percentFormatter: PercentFormatter
    ) {
        self.plans = plans
        self.purchaseService = purchaseService
        self.documentService = documentService
        self.haptics = haptics
        self.priceFormatter = priceFormatter
        self.percentFormatter = percentFormatter
        self.isSubscribed = purchaseService.activePlanID != nil
    }

    func openPaywall() {
        isPaywallPresented = true
    }

    func makePaywallViewModel() -> PaywallViewModel {
        PaywallViewModel(
            plans: plans,
            purchaseService: purchaseService,
            documentService: documentService,
            haptics: haptics,
            priceFormatter: priceFormatter,
            percentFormatter: percentFormatter,
            onClose: { [weak self] in self?.isPaywallPresented = false }
        )
    }

    private func updateSubscription() {
        isSubscribed = purchaseService.activePlanID != nil
    }
}
