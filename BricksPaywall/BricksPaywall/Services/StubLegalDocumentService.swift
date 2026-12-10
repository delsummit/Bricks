import Foundation

/// Simulates fetching a legal document: waits `latency`, then returns the bundled text.
final class StubLegalDocumentService: LegalDocumentProviding {
    static let defaultLatency: Duration = .milliseconds(500)

    private static let lastUpdated = DateComponents(year: 2026, month: 12, day: 4)

    private let latency: Duration
    private let updatedAt: Date

    init(latency: Duration = StubLegalDocumentService.defaultLatency) {
        self.latency = latency
        self.updatedAt = Calendar.publication.date(from: Self.lastUpdated) ?? .distantPast
    }

    func document(for kind: LegalDocumentKind) async -> LegalDocument {
        try? await Task.sleep(for: latency)
        return LegalDocument(updatedAt: updatedAt, body: kind.body)
    }
}
