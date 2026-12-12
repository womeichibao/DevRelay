import SwiftUI

enum RelayMotion {
    static let feedbackDuration = 0.12
    static let stateDuration = 0.18
    static let navigationDuration = 0.22

    static let feedback = Animation.easeOut(duration: feedbackDuration)
    static let state = Animation.easeInOut(duration: stateDuration)
    static let navigation = Animation.smooth(duration: navigationDuration)
}
