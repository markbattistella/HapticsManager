//
// Project: HapticsManager
// Author: Mark Battistella
// Website: https://markbattistella.com
//

import CoreHaptics
import Testing

@testable import HapticsManager

@MainActor
@Suite
struct ScalableHapticTests {
    @Test("A transient tap keeps its values within range")
    func clamps() {
        let tap = TransientHaptic(intensity: 3, sharpness: -1)
        #expect(tap.intensity == 1)
        #expect(tap.sharpness == 0)
    }

    @Test("A continuous haptic does nothing on hardware without haptics, and stopping is always safe")
    func unsupportedHardware() {
        let buzz = ContinuousHaptic()
        buzz.stop()
        buzz.update(intensity: 0.5)
        if !CHHapticEngine.capabilitiesForHardware().supportsHaptics {
            #expect(!buzz.isPlaying)
        }
        buzz.stop()
        #expect(!buzz.isPlaying)
    }

    @Test("The engine options are off unless asked for")
    func defaults() {
        #expect(!HapticEngineManager.shared.playsHapticsOnly)
        #expect(!HapticEngineManager.shared.isAutoShutdownEnabled)
    }
}
