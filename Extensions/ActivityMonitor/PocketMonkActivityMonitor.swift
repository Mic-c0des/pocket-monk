import DeviceActivity
import Foundation
import OSLog

/// Records each 15-minute usage milestone so the app can compute today's zen score.
nonisolated final class PocketMonkActivityMonitor: DeviceActivityMonitor {
    private let logger = Logger(subsystem: "mic.Pocket-Monk", category: "activity-monitor")
    private let store = ScreenTimeUsageStore()

    override func eventDidReachThreshold(_ event: DeviceActivityEvent.Name, activity: DeviceActivityName) {
        super.eventDidReachThreshold(event, activity: activity)

        guard let minutes = ScreenTimeThreshold.minutes(fromEventName: event.rawValue) else {
            logger.notice("Ignored unknown event \(event.rawValue, privacy: .public)")
            return
        }

        do {
            try store.recordUsage(minutes: minutes, at: .now)
        } catch {
            logger.error("Could not record usage: \(error.localizedDescription, privacy: .public)")
        }
    }
}
