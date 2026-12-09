import DeviceActivity
import Foundation
import OSLog
import SwiftUI

/// One report for all of Home's cards, so iOS reads the week's usage once.
struct ScreenTimeDashboardReport: DeviceActivityReportScene {
    let context: DeviceActivityReport.Context = .screenTimeDashboard
    let content: (DashboardSnapshot?) -> ScreenTimeDashboardReportView

    func makeConfiguration(representing data: DeviceActivityResults<DeviceActivityData>) async -> DashboardSnapshot? {
        await ScreenTimeSnapshotLoader.snapshot(from: data)
    }
}

enum ScreenTimeSnapshotLoader {
    private static let logger = Logger(subsystem: "mic.Pocket-Monk", category: "screen-time-report")

    static func snapshot(
        from data: DeviceActivityResults<DeviceActivityData>,
        now: Date = .now
    ) async -> DashboardSnapshot? {
        var segments: [(start: Date, minutes: Int)] = []
        var activityCount = 0
        for await activity in data {
            activityCount += 1
            for await segment in activity.activitySegments {
                segments.append((segment.dateInterval.start, Int(segment.totalActivityDuration / 60)))
            }
        }

        let history = ScreenTimeHistory(segments: segments)
        // No usage at all means iOS hasn't delivered data yet, not a perfectly calm day.
        guard history.hasUsage else {
            logger.notice("No screen-time data in the report yet (\(activityCount, privacy: .public) activities, \(segments.count, privacy: .public) segments)")
            return nil
        }

        logger.info("Screen-time report: \(activityCount, privacy: .public) activities, \(segments.count, privacy: .public) segments")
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
