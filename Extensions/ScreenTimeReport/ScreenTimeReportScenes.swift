import DeviceActivity
import Foundation
import OSLog
import SwiftUI

struct MonkMoodReport: DeviceActivityReportScene {
    let context: DeviceActivityReport.Context = .monkMood
    let content: (DashboardSnapshot?) -> MonkMoodReportView

    func makeConfiguration(representing data: DeviceActivityResults<DeviceActivityData>) async -> DashboardSnapshot? {
        await ScreenTimeSnapshotLoader.snapshot(from: data)
    }
}

struct DailySummaryReport: DeviceActivityReportScene {
    let context: DeviceActivityReport.Context = .dailySummary
    let content: (DashboardSnapshot?) -> DailySummaryReportView

    func makeConfiguration(representing data: DeviceActivityResults<DeviceActivityData>) async -> DashboardSnapshot? {
        await ScreenTimeSnapshotLoader.snapshot(from: data)
    }
}

struct ScreenTimeTrendReport: DeviceActivityReportScene {
    let context: DeviceActivityReport.Context = .screenTimeTrend
    let content: (DashboardSnapshot?) -> ScreenTimeTrendReportView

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
        for await activity in data {
            for await segment in activity.activitySegments {
                segments.append((segment.dateInterval.start, Int(segment.totalActivityDuration / 60)))
            }
        }

        let history = ScreenTimeHistory(segments: segments)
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
