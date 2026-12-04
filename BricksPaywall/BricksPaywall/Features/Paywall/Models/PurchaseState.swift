enum PurchaseState: Equatable {
    /// Can buy.
    case idle
    /// Loading: everything is disabled.
    case purchasing
    /// Success: the CTA shows "Subscribed" and stays disabled.
    case purchased
}
