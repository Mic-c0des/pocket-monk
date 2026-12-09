import Foundation

/// The usage milestones the activity monitor listens for.
///
/// Apple never hands raw usage to the app, so the monitor extension is told each time
/// tracked usage passes another step and records that running total.
nonisolated enum ScreenTimeThreshold {
    static let stepMinutes = 15
    static let maximumMinutes = 16 * 60
    private static let eventPrefix = "pocketmonk.usage."

    static var allMinutes: [Int] {
        Array(stride(from: stepMinutes, through: maximumMinutes, by: stepMinutes))
    }

    static func eventName(forMinutes minutes: Int) -> String {
        "\(eventPrefix)\(minutes)"
    }

    static func minutes(fromEventName name: String) -> Int? {
        guard name.hasPrefix(eventPrefix),
              let minutes = Int(name.dropFirst(eventPrefix.count)),
              minutes > 0
        else {
            return nil
        }
        return minutes
    }
}
