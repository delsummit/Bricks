import Foundation

struct LegalDocument: Equatable {
    let kind: LegalDocumentKind
    let updatedAt: Date
    let body: String
}
