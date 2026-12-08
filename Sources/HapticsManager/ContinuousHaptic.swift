//
// Project: HapticsManager
// Author: Mark Battistella
// Website: https://markbattistella.com
//

import CoreHaptics
import Foundation

/// A buzz that keeps going while you change its strength, such as a pull that grows as two things get closer.
///
/// Call ``update(intensity:)`` as the value changes and ``stop()`` when it ends. Hardware without haptics does
/// nothing. If the engine stops or resets, the next update starts a new player.
@MainActor
public final class ContinuousHaptic {
    private let sharpness: Float
    private let duration: TimeInterval
    private var player: CHHapticAdvancedPatternPlayer?
    private var generation = 0

    /// - Parameters:
    ///   - sharpness: From 0 (dull) to 1 (crisp).
    ///   - duration: The longest a single run lasts, in seconds.
    public init(sharpness: Float = 0.25, duration: TimeInterval = 30) {
        self.sharpness = min(max(sharpness, 0), 1)
        self.duration = duration
    }

    /// Whether a buzz is currently running.
    public var isPlaying: Bool { player != nil }

    /// Starts the buzz if needed and sets its strength, from 0 to 1. Honours the user's haptics setting.
    public func update(intensity: Float) {
        guard HapticFeedbackSettings.isHapticsAvailable, HapticFeedbackSettings.isHapticsEnabled else {
            stop()
            return
        }
        do {
            if player == nil || generation != HapticEngineManager.shared.generation {
                try start()
            }
            try player?.sendParameters(
                [
                    CHHapticDynamicParameter(
                        parameterID: .hapticIntensityControl,
                        value: min(max(intensity, 0), 1),
                        relativeTime: 0
                    )
                ],
                atTime: CHHapticTimeImmediate
            )
        }
        catch {
            player = nil
        }
    }

    /// Ends the buzz. Safe to call when nothing is playing.
    public func stop() {
        try? player?.stop(atTime: CHHapticTimeImmediate)
        player = nil
    }

    private func start() throws {
        try HapticEngineManager.shared.startEngineIfNeeded()
        let engine = try HapticEngineManager.shared.getEngine()
        let event = CHHapticEvent(
            eventType: .hapticContinuous,
            parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: 1),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: sharpness),
            ],
            relativeTime: 0,
            duration: duration
        )
        let newPlayer = try engine.makeAdvancedPlayer(
            with: CHHapticPattern(events: [event], parameters: [])
        )
        try newPlayer.start(atTime: CHHapticTimeImmediate)
        player = newPlayer
        generation = HapticEngineManager.shared.generation
    }
}
