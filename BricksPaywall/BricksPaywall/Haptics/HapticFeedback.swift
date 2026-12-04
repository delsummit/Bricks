enum HapticFeedback {
    /// Light tap when the selected plan changes.
    case selection
    /// Purchase succeeded or a subscription was restored.
    case success
    /// Purchase failed.
    case failure
}

protocol HapticsPlaying: AnyObject {
    func play(_ feedback: HapticFeedback)
}
