import DeviceActivity
import ExtensionKit
import SwiftUI

/// Draws Home's data cards from the device's real screen time.
///
/// Apple only lets an extension like this read usage, and only to display it: the numbers
/// never reach the app itself.
@main
struct ScreenTimeReportExtension: DeviceActivityReportExtension {
    var body: some DeviceActivityReportScene {
        MonkMoodReport { snapshot in
            MonkMoodReportView(snapshot: snapshot)
        }
        DailySummaryReport { snapshot in
            DailySummaryReportView(snapshot: snapshot)
        }
        ScreenTimeTrendReport { snapshot in
            ScreenTimeTrendReportView(snapshot: snapshot)
        }
    }
}
