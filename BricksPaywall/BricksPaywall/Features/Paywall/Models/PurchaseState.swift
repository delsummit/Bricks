enum PurchaseState: Equatable {
    /// Can buy.
    case idle
    /// Loading: everything is disabled.
    case purchasing
    /// Restoring purchases: everything is disabled, the Restore link shows a spinner.
    case restoring
    /// Success: the CTA shows "Subscribed" and stays disabled.
    case purchased
}
