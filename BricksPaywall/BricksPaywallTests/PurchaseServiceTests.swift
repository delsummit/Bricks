import Testing
@testable import BricksPaywall

@MainActor
@Suite struct PurchaseServiceTests {
    @Test func scriptedOutcomesPlayInOrderAndLastRepeats() async throws {
        let service = PurchaseService(script: [.failure, .success], latency: .zero)

        await #expect(throws: PurchaseError.storeUnavailable) {
            try await service.purchase(.yearly)
        }
        try await service.purchase(.yearly)
        try await service.purchase(.yearly)
    }

    @Test func emptyScriptSucceeds() async throws {
        let service = PurchaseService(script: [], latency: .zero)
        try await service.purchase(.monthly)
    }
}
