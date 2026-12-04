import Foundation

/// Simulates fetching a legal document: waits `latency`, then returns the bundled text.
final class LegalDocumentService {
    static let defaultLatency: Duration = .milliseconds(500)

    private static let lastUpdated = DateComponents(year: 2026, month: 12, day: 4)

    /// A publication date is a calendar day: pinned to Gregorian + GMT, like `DocumentDateFormatter`.
    private static let publicationCalendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .gmt
        return calendar
    }()

    private let latency: Duration
    private let updatedAt: Date

    init(latency: Duration = LegalDocumentService.defaultLatency) {
        self.latency = latency
        self.updatedAt = Self.publicationCalendar.date(from: Self.lastUpdated) ?? .distantPast
    }

    func document(for kind: LegalDocumentKind) async -> LegalDocument {
        try? await Task.sleep(for: latency)
        return LegalDocument(updatedAt: updatedAt, body: kind.body)
    }
}
