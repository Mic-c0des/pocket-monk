import Foundation

/// Turns raw screen-time figures into what Home displays.
///
/// Shared by the app (sample data) and the Screen Time report extension (real data),
/// so both score and describe the day the same way.
struct DashboardSnapshotBuilder: Sendable {
    private let scoreCalculator: ZenScoreCalculator

    init(scoreCalculator: ZenScoreCalculator = ZenScoreCalculator()) {
        self.scoreCalculator = scoreCalculator
    }

    func makeSnapshot(from data: DashboardData, now: Date = .now) throws -> DashboardSnapshot {
        guard data.recentDays.allSatisfy({ $0.minutes >= 0 }) else {
            throw ZenScoreError.negativeScreenTime
        }

        let score = try scoreCalculator.calculate(
            screenTimeMinutes: data.todayScreenTimeMinutes,
            baselineMinutes: data.baselineAverageMinutes
        )
        return DashboardSnapshot(
            monk: data.monk,
            mood: MonkMood.from(zenScore: score),
            zenScore: score,
            todayScreenTimeMinutes: data.todayScreenTimeMinutes,
            baselineAverageMinutes: data.baselineAverageMinutes,
            recentDays: data.recentDays,
            isStale: DashboardFreshness.isStale(lastUpdatedAt: data.lastUpdatedAt, now: now)
        )
    }
}
