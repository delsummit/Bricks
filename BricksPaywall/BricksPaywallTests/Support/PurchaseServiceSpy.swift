@testable import BricksPaywall

@MainActor
final class PurchaseServiceSpy: PurchaseServicing {
    private(set) var purchasedPlans: [SubscriptionPlan] = []
    private(set) var activePlanID: SubscriptionPlan.ID?

    func purchase(_ plan: SubscriptionPlan) async throws {
        purchasedPlans.append(plan)
        activePlanID = plan.id
    }

    func restore() async -> RestoreOutcome {
        activePlanID == nil ? .nothingToRestore : .restored
    }
}
