enum PaywallAdvantage: CaseIterable, Identifiable {
    case pieces, shipping, guides, cancelAnytime

    var id: Self { self }

    var icon: String {
        switch self {
        case .pieces: ImageAsset.advantagePieces
        case .shipping: ImageAsset.advantageShipping
        case .guides: ImageAsset.advantageGuides
        case .cancelAnytime: ImageAsset.advantageCancel
        }
    }

    var title: String {
        switch self {
        case .pieces: L10n.Paywall.Advantage.piecesTitle
        case .shipping: L10n.Paywall.Advantage.shippingTitle
        case .guides: L10n.Paywall.Advantage.guidesTitle
        case .cancelAnytime: L10n.Paywall.Advantage.cancelTitle
        }
    }

    var subtitle: String {
        switch self {
        case .pieces: L10n.Paywall.Advantage.piecesSubtitle
        case .shipping: L10n.Paywall.Advantage.shippingSubtitle
        case .guides: L10n.Paywall.Advantage.guidesSubtitle
        case .cancelAnytime: L10n.Paywall.Advantage.cancelSubtitle
        }
    }
}
