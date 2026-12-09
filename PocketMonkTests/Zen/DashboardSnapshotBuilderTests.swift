import Foundation
import Testing
@testable import Pocket_Monk

struct DashboardSnapshotBuilderTests {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    private func data(today: Int, baseline: Int, recent: [Int] = [], updated: Date? = nil) -> DashboardData {
        DashboardData(
            monk: Monk(name: "Test"),
            todayScreenTimeMinutes: today,
            baselineAverageMinutes: baseline,
            recentDays: recent.enumerated().map { DailyScreenTime(date: now.addingTimeInterval(Double($0.offset) * 86_400), minutes: $0.element) },
            lastUpdatedAt: updated ?? now
        )
    }

    @Test func halfOfBaselineScoresSeventyFiveAndIsCalm() throws {
        let snapshot = try DashboardSnapshotBuilder().makeSnapshot(from: data(today: 120, baseline: 240), now: now)

        #expect(snapshot.zenScore == 75)
        #expect(snapshot.mood == .calm)
        #expect(!snapshot.isStale)
    }

    @Test func oldDataIsMarkedStale() throws {
        let snapshot = try DashboardSnapshotBuilder().makeSnapshot(
            from: data(today: 120, baseline: 240, updated: now.addingTimeInterval(-2 * 86_400)),
            now: now
        )

        #expect(snapshot.isStale)
    }

    @Test func negativeDaysAreRejected() {
        #expect(throws: ZenScoreError.negativeScreenTime) {
            try DashboardSnapshotBuilder().makeSnapshot(from: data(today: 10, baseline: 240, recent: [30, -5]), now: now)
        }
    }
}
