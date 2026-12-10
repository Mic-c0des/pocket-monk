import DeviceActivity
import Foundation
import OSLog
import SwiftUI

/// What the report extension received from iOS, and the snapshot built from it.
struct ScreenTimeReportResult: Sendable {
    let snapshot: DashboardSnapshot?
    let activityCount: Int
    let segmentCount: Int
    let totalMinutes: Int
}

/// One report for all of Home's cards, so iOS reads the week's usage once.
struct ScreenTimeDashboardReport: DeviceActivityReportScene {
    let context: DeviceActivityReport.Context = .screenTimeDashboard
    let content: (ScreenTimeReportResult) -> ScreenTimeDashboardReportView

    func makeConfiguration(representing data: DeviceActivityResults<DeviceActivityData>) async -> ScreenTimeReportResult {
        await ScreenTimeSnapshotLoader.result(from: data)
    }
}

enum ScreenTimeSnapshotLoader {
    private static let logger = Logger(subsystem: "mic.Pocket-Monk", category: "screen-time-report")

    static func result(
        from data: DeviceActivityResults<DeviceActivityData>,
        now: Date = .now
    ) async -> ScreenTimeReportResult {
        var segments: [(start: Date, minutes: Int)] = []
        var activityCount = 0
        for await activity in data {
            activityCount += 1
            for await segment in activity.activitySegments {
                segments.append((segment.dateInterval.start, Int(segment.totalActivityDuration / 60)))
            }
        }
        let totalMinutes = segments.reduce(0) { $0 + $1.minutes }
        logger.info("Screen-time report: \(activityCount, privacy: .public) activities, \(segments.count, privacy: .public) segments, \(totalMinutes, privacy: .public) minutes")

        return ScreenTimeReportResult(
            snapshot: snapshot(from: ScreenTimeHistory(segments: segments), now: now),
            activityCount: activityCount,
            segmentCount: segments.count,
            totalMinutes: totalMinutes
        )
    }

    private static func snapshot(from history: ScreenTimeHistory, now: Date) -> DashboardSnapshot? {
        // No usage at all means iOS hasn't delivered data, not a perfectly calm day.
        guard history.hasUsage else { return nil }
        do {
            return try DashboardSnapshotBuilder().makeSnapshot(
                from: history.dashboardData(monk: Monk(name: Monk.defaultName), now: now),
                now: now
            )
        } catch {
            logger.error("Could not build the screen-time snapshot: \(error.localizedDescription, privacy: .public)")
            return nil
        }
    }
}
