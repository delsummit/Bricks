import CoreHaptics
import os

final class HapticsEngine: HapticsPlaying {
    private struct Beat {
        let relativeTime: TimeInterval
        let intensity: Float
        let sharpness: Float
    }

    private enum Beats {
        static let selection = [Beat(relativeTime: 0, intensity: 0.4, sharpness: 0.4)]
        static let success = [
            Beat(relativeTime: 0, intensity: 0.6, sharpness: 0.4),
            Beat(relativeTime: 0.12, intensity: 1.0, sharpness: 0.6)
        ]
        static let failure = [
            Beat(relativeTime: 0, intensity: 0.9, sharpness: 0.9),
            Beat(relativeTime: 0.1, intensity: 0.7, sharpness: 0.9),
            Beat(relativeTime: 0.2, intensity: 0.5, sharpness: 0.9)
        ]
    }

    private static let logger = Logger(
        subsystem: Bundle.main.bundleIdentifier ?? "",
        category: "Haptics"
    )

    private let engine: CHHapticEngine?

    init() {
        var created: CHHapticEngine?
        if CHHapticEngine.capabilitiesForHardware().supportsHaptics {
            do {
                let engine = try CHHapticEngine()
                engine.isAutoShutdownEnabled = true
                created = engine
            } catch {
                Self.logger.error("Haptic engine creation failed: \(error.localizedDescription, privacy: .public)")
            }
        }
        engine = created
    }

    func play(_ feedback: HapticFeedback) {
        guard let engine else { return }
        let events = Self.beats(for: feedback).map { Self.event(for: $0) }
        Task {
            do {
                // Async start: no main-thread block on a cold engine (auto-shutdown, background, reset);
                // cheap when already running, so no reset/stopped handlers are needed.
                try await engine.start()
                let pattern = try CHHapticPattern(events: events, parameters: [])
                try engine.makePlayer(with: pattern).start(atTime: CHHapticTimeImmediate)
            } catch {
                Self.logger.error("Haptic playback failed: \(error.localizedDescription, privacy: .public)")
            }
        }
    }

    private static func beats(for feedback: HapticFeedback) -> [Beat] {
        switch feedback {
        case .selection: Beats.selection
        case .success: Beats.success
        case .failure: Beats.failure
        }
    }

    private static func event(for beat: Beat) -> CHHapticEvent {
        CHHapticEvent(
            eventType: .hapticTransient,
            parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: beat.intensity),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: beat.sharpness)
            ],
            relativeTime: beat.relativeTime
        )
    }
}
