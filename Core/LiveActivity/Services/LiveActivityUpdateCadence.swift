import Foundation

nonisolated enum LiveActivityUpdateCadence {
    static let minimumInterval: TimeInterval = 15 * 60

    /// A changed score or mood is published right away; an unchanged one is only refreshed
    /// after `minimumInterval`, to keep its timestamp current without spending update budget.
    static func shouldUpdate(
        current: MonkActivityAttributes.ContentState,
        zenScore: Int,
        mood: String,
        now: Date
    ) -> Bool {
        current.zenScore != zenScore
            || current.mood != mood
            || now.timeIntervalSince(current.updatedAt) >= minimumInterval
    }
}
