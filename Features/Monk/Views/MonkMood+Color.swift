import Foundation

extension MonkMood {
    /// Calm moods read as jade, restless ones as ember. Shared by Home and the Live Activity.
    var colorToken: AdaptiveColorToken {
        switch self {
        case .superZen, .calm: PocketMonkColors.jade
        case .neutral: PocketMonkColors.stone
        case .agitated, .distressed: PocketMonkColors.ember
        }
    }
}
