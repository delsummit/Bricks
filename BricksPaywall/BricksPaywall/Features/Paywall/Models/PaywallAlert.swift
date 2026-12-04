enum PaywallAlert: Equatable {
    case purchaseFailed, purchaseSucceeded

    var title: String {
        switch self {
        case .purchaseFailed: L10n.Alert.purchaseFailedTitle
        case .purchaseSucceeded: L10n.Alert.purchaseSucceededTitle
        }
    }

    var message: String {
        switch self {
        case .purchaseFailed: L10n.Alert.purchaseFailedMessage
        case .purchaseSucceeded: L10n.Alert.purchaseSucceededMessage
        }
    }
}
