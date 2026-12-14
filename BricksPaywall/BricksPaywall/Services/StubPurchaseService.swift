import Foundation
import os

enum PurchaseOutcome { case success, failure }

/// Simulates StoreKit. A purchase waits `latency`, then plays the next scripted outcome: the last outcome repeats, an empty script succeeds.
/// A restore waits `latency`, then finds a subscription only if a purchase through this service has succeeded.
final class StubPurchaseService: PurchaseServicing {
    static let defaultLatency: Duration = .milliseconds(1500)

    private static let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "", category: "Purchase")

    private(set) var activePlanID: SubscriptionPlan.ID?

    private let latency: Duration
    private var script: [PurchaseOutcome]

    init(script: [PurchaseOutcome], latency: Duration = StubPurchaseService.defaultLatency) {
        self.script = script
        self.latency = latency
    }

    func purchase(_ plan: SubscriptionPlan) async throws {
        try await Task.sleep(for: latency)
        let outcome = nextOutcome()
        Self.logger.debug("Purchase of \(String(describing: plan.id), privacy: .public): \(String(describing: outcome), privacy: .public)")
        if outcome == .failure { throw PurchaseError.storeUnavailable }
        activePlanID = plan.id
    }

    func restore() async -> RestoreOutcome {
        try? await Task.sleep(for: latency)
        let outcome: RestoreOutcome = activePlanID == nil ? .nothingToRestore : .restored
        Self.logger.debug("Restore: \(String(describing: outcome), privacy: .public)")
        return outcome
    }

    private func nextOutcome() -> PurchaseOutcome {
        guard let first = script.first else { return .success }
        if script.count > 1 { script.removeFirst() }
        return first
    }
}
