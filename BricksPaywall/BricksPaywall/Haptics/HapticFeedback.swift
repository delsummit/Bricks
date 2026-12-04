enum HapticFeedback {
    /// Light tap when the selected plan changes.
    case selection
    /// Purchase succeeded.
    case success
    /// Purchase failed.
    case failure
}

protocol HapticsPlaying: AnyObject {
    func play(_ feedback: HapticFeedback)
}
