/// Case order is the order of the links on the paywall.
enum LegalDocumentKind: Hashable, CaseIterable, Identifiable {
    case restorePurchases, termsOfUse, privacyPolicy

    var id: Self { self }

    var title: String {
        switch self {
        case .restorePurchases: L10n.Legal.restorePurchasesTitle
        case .termsOfUse: L10n.Legal.termsOfUseTitle
        case .privacyPolicy: L10n.Legal.privacyPolicyTitle
        }
    }

    var body: String {
        switch self {
        case .restorePurchases: L10n.Legal.restorePurchasesBody
        case .termsOfUse: L10n.Legal.termsOfUseBody
        case .privacyPolicy: L10n.Legal.privacyPolicyBody
        }
    }
}
