@preconcurrency import DeviceActivity
@preconcurrency import FamilyControls
import Foundation

/// Starts the daily Device Activity schedule whose threshold events feed the usage log.
@MainActor
protocol ScreenTimeMonitoring {
    var isMonitoring: Bool { get }
    func startMonitoring(selection: FamilyActivitySelection) throws
    func stopMonitoring()
}

@MainActor
struct DeviceActivityMonitoringService: ScreenTimeMonitoring {
    static let activityName = DeviceActivityName("pocketmonk.daily")

    private let center = DeviceActivityCenter()

    var isMonitoring: Bool {
        center.activities.contains(Self.activityName)
    }

    func startMonitoring(selection: FamilyActivitySelection) throws {
        let schedule = DeviceActivitySchedule(
            intervalStart: DateComponents(hour: 0, minute: 0),
            intervalEnd: DateComponents(hour: 23, minute: 59),
            repeats: true
        )
        center.stopMonitoring([Self.activityName])
        try center.startMonitoring(Self.activityName, during: schedule, events: Self.events(for: selection))
    }

    func stopMonitoring() {
        center.stopMonitoring([Self.activityName])
    }

    private static func events(
        for selection: FamilyActivitySelection
    ) -> [DeviceActivityEvent.Name: DeviceActivityEvent] {
        Dictionary(uniqueKeysWithValues: ScreenTimeThreshold.allMinutes.map { minutes in
            (
                DeviceActivityEvent.Name(ScreenTimeThreshold.eventName(forMinutes: minutes)),
                DeviceActivityEvent(
                    applications: selection.applicationTokens,
                    categories: selection.categoryTokens,
                    webDomains: selection.webDomainTokens,
                    threshold: DateComponents(minute: minutes),
                    // Starting mid-day should still count what was used earlier today.
                    includesPastActivity: true
                )
            )
        })
    }
}
