//
// Project: HapticsManager
// Author: Mark Battistella
// Website: https://markbattistella.com
//

import Foundation
import TriggerKit
import UIKit

/// Represents the different types of haptic feedback that can be performed.
public enum HapticFeedback: Sendable {
    #if !os(tvOS)

    /// Triggers an impact-style feedback with a specified intensity.
    ///
    /// Not available on tvOS, which has no feedback generators.
    case impact(UIImpactFeedbackGenerator.FeedbackStyle)

    /// Triggers a notification-style feedback with a specified type.
    ///
    /// Not available on tvOS, which has no feedback generators.
    case notification(UINotificationFeedbackGenerator.FeedbackType)

    #endif

    /// Triggers a custom haptic feedback as defined by a `CustomHaptic` instance.
    case custom(any CustomHaptic)
}

/// A performer for triggering haptic feedback in response to specific actions.
///
/// This struct provides a unified interface for handling various types of haptic feedback,
/// including impact, notification, and custom feedback. It ensures haptic feedback is only
/// executed if it is available and enabled.
public struct HapticFeedbackPerformer<T> where T: Equatable {}

/// Extension to conform to the `TriggerActionPerformable` protocol, enabling the performer
/// to act upon specific triggers.
extension HapticFeedbackPerformer: TriggerActionPerformable {
    /// The type of trigger that initiates the haptic feedback.
    public typealias Trigger = T

    /// The action type performed when a trigger changes.
    public typealias Feedback = HapticFeedback

    /// Indicates whether haptic feedback is available on the device.
    ///
    /// - Returns: `true` if haptic feedback is supported by the device, otherwise `false`.
    public static var isAvailable: Bool {
        HapticFeedbackSettings.isHapticsAvailable
    }

    /// Indicates whether haptic feedback is enabled by the user or system settings.
    ///
    /// - Returns: `true` if haptic feedback is enabled, otherwise `false`.
    public static var isEnabled: Bool {
        HapticFeedbackSettings.isHapticsEnabled
    }

    /// Performs the specified haptic feedback action.
    ///
    /// - Parameter action: The type of feedback to perform. This can be an impact, notification,
    ///   or custom feedback.
    ///
    /// The method first checks if haptic feedback is available and enabled before executing
    /// the specified action.
    public static func perform(_ action: Feedback) {
        guard canPerform() else { return }

        if Thread.isMainThread {
            MainActor.assumeIsolated {
                performHapticFeedbackOnMain(action)
            }
        }
        else {
            Task { @MainActor in
                performHapticFeedbackOnMain(action)
            }
        }
    }
}

// MARK: - Helper

extension HapticFeedbackPerformer {
    /// Checks whether haptic feedback can currently be performed.
    ///
    /// - Returns: `true` if haptic feedback is both available and enabled, otherwise `false`.
    internal static func canPerform() -> Bool {
        isAvailable && isEnabled
    }
}

@MainActor
private func performHapticFeedbackOnMain(_ action: HapticFeedback) {
    switch action {
        #if !os(tvOS)
            case .impact(let feedbackStyle):
                let generator = UIImpactFeedbackGenerator(style: feedbackStyle)
                generator.prepare()
                generator.impactOccurred()

            case .notification(let feedbackType):
                let generator = UINotificationFeedbackGenerator()
                generator.prepare()
                generator.notificationOccurred(feedbackType)
        #endif

        case .custom(let customHaptic):
            customHaptic.play()
    }
}
