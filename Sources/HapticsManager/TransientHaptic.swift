//
// Project: HapticsManager
// Author: Mark Battistella
// Website: https://markbattistella.com
//

import CoreHaptics
import Foundation

/// A single tap whose strength is chosen at the time of playing, for feedback that scales with what happened.
public struct TransientHaptic: CustomHaptic {
    /// From 0 to 1.
    public let intensity: Float

    /// From 0 (dull) to 1 (crisp).
    public let sharpness: Float

    public init(intensity: Float, sharpness: Float = 0.5) {
        self.intensity = min(max(intensity, 0), 1)
        self.sharpness = min(max(sharpness, 0), 1)
    }

    @MainActor
    public func play() {
        let event = CHHapticEvent(
            eventType: .hapticTransient,
            parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: intensity),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: sharpness),
            ],
            relativeTime: 0
        )
        guard let pattern = try? CHHapticPattern(events: [event], parameters: []) else { return }
        playPattern(pattern)
    }
}
