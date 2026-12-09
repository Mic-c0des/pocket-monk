import DeviceActivity
import SwiftUI

/// Home on a real device: the Screen Time report extension draws and scrolls the whole page
/// from this iPhone's actual usage.
struct RealScreenTimeDashboardView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.scenePhase) private var scenePhase
    @State private var filter = ScreenTimeReportFilter.lastWeek()

    var body: some View {
        // Fills the space between the navigation bar and the tab bar; the report scrolls inside it.
        DeviceActivityReport(.screenTimeDashboard, filter: filter)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(PocketMonkColors.canvas.color(for: colorScheme))
            .onChange(of: scenePhase) { _, phase in
                // Pick up a new day (and the latest usage) when the app comes back.
                guard phase == .active else { return }
                filter = ScreenTimeReportFilter.lastWeek()
            }
    }
}
