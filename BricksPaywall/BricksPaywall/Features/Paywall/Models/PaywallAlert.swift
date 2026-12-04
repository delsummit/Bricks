enum PaywallAlert: Equatable {
    case purchaseFailed, purchaseSucceeded, restoreSucceeded, nothingToRestore

    var title: String {
        switch self {
        case .purchaseFailed: L10n.Alert.purchaseFailedTitle
        case .purchaseSucceeded: L10n.Alert.purchaseSucceededTitle
        case .restoreSucceeded: L10n.Alert.restoreSucceededTitle
        case .nothingToRestore: L10n.Alert.nothingToRestoreTitle
        }
    }

    var message: String {
        switch self {
        case .purchaseFailed: L10n.Alert.purchaseFailedMessage
        case .purchaseSucceeded: L10n.Alert.purchaseSucceededMessage
        case .restoreSucceeded: L10n.Alert.restoreSucceededMessage
        case .nothingToRestore: L10n.Alert.nothingToRestoreMessage
        }
    }
}
