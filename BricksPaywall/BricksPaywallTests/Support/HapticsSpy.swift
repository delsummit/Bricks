@testable import BricksPaywall

@MainActor
final class HapticsSpy: HapticsPlaying {
    private(set) var played: [HapticFeedback] = []

    func play(_ feedback: HapticFeedback) {
        played.append(feedback)
    }
}
