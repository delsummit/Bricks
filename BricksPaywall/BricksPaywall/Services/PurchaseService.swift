import Foundation
import os

enum PurchaseOutcome { case success, failure }

enum PurchaseError: Error { case storeUnavailable }

/// Simulates a StoreKit purchase: waits `latency`, then plays the next scripted outcome. The last outcome repeats; an empty script succeeds.
final class PurchaseService {
    static let defaultLatency: Duration = .milliseconds(1500)

    private static let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "", category: "Purchase")

    private let latency: Duration
    private var script: [PurchaseOutcome]

    init(script: [PurchaseOutcome], latency: Duration = PurchaseService.defaultLatency) {
        self.script = script
        self.latency = latency
    }

    func purchase(_ plan: SubscriptionPlan) async throws {
        try await Task.sleep(for: latency)
        let outcome = nextOutcome()
        Self.logger.debug("Purchase of \(String(describing: plan.id), privacy: .public): \(String(describing: outcome), privacy: .public)")
        if outcome == .failure { throw PurchaseError.storeUnavailable }
    }

    private func nextOutcome() -> PurchaseOutcome {
        guard let first = script.first else { return .success }
        if script.count > 1 { script.removeFirst() }
        return first
    }
}
