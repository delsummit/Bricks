/// Case order is the order of the document links on the paywall, after Restore Purchases.
enum LegalDocumentKind: Hashable, CaseIterable, Identifiable {
    case termsOfUse, privacyPolicy

    var id: Self { self }

    var title: String {
        switch self {
        case .termsOfUse: L10n.Legal.termsOfUseTitle
        case .privacyPolicy: L10n.Legal.privacyPolicyTitle
        }
    }

    var body: String {
        switch self {
        case .termsOfUse: L10n.Legal.termsOfUseBody
        case .privacyPolicy: L10n.Legal.privacyPolicyBody
        }
    }
}
