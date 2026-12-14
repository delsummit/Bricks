protocol LegalDocumentProviding: AnyObject {
    func document(for kind: LegalDocumentKind) async -> LegalDocument
}
