import Testing
@testable import BricksPaywall

@MainActor
@Suite struct PurchaseServiceTests {
    @Test func scriptedOutcomesPlayInOrderAndLastRepeats() async throws {
        let service = StubPurchaseService(script: [.failure, .success], latency: .zero)

        await #expect(throws: PurchaseError.storeUnavailable) {
            try await service.purchase(.yearly)
        }
        try await service.purchase(.yearly)
        try await service.purchase(.yearly)
    }

    @Test func emptyScriptSucceeds() async throws {
        let service = StubPurchaseService(script: [], latency: .zero)
        try await service.purchase(.monthly)
    }

    @Test func restoreFindsNothingBeforePurchase() async {
        let service = StubPurchaseService(script: [.success], latency: .zero)
        #expect(await service.restore() == .nothingToRestore)
    }

    @Test func restoreFindsNothingAfterFailedPurchase() async {
        let service = StubPurchaseService(script: [.failure], latency: .zero)
        _ = try? await service.purchase(.yearly)
        #expect(await service.restore() == .nothingToRestore)
    }

    @Test func restoreFindsSuccessfulPurchase() async throws {
        let service = StubPurchaseService(script: [.success], latency: .zero)
        try await service.purchase(.monthly)
        #expect(await service.restore() == .restored)
    }
}
