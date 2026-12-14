enum PurchaseError: Error { case storeUnavailable }

enum RestoreOutcome { case restored, nothingToRestore }

protocol PurchaseServicing: AnyObject {
    /// The plan of the active subscription, `nil` without one.
    var activePlanID: SubscriptionPlan.ID? { get }
    func purchase(_ plan: SubscriptionPlan) async throws
    func restore() async -> RestoreOutcome
}
