import DeviceActivity
import SwiftUI

/// Home on a real device: each card is drawn by the Screen Time report extension
/// from the device's actual usage.
struct RealScreenTimeDashboardView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.scenePhase) private var scenePhase
    @ScaledMetric private var monkMoodHeight: CGFloat = 300
    @ScaledMetric private var dailySummaryHeight: CGFloat = 190
    @ScaledMetric private var trendHeight: CGFloat = 310
    @State private var filter = ScreenTimeReportFilter.lastWeek()

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: PocketMonkSpacing.large) {
                DashboardGreeting()
                DeviceActivityReport(.monkMood, filter: filter)
                    .frame(height: monkMoodHeight)
                DeviceActivityReport(.dailySummary, filter: filter)
                    .frame(height: dailySummaryHeight)
                DeviceActivityReport(.screenTimeTrend, filter: filter)
                    .frame(height: trendHeight)
            }
            .padding(PocketMonkSpacing.large)
            .frame(maxWidth: 640, alignment: .leading)
            .frame(maxWidth: .infinity, alignment: .top)
        }
        .background(PocketMonkColors.canvas.color(for: colorScheme))
        .onChange(of: scenePhase) { _, phase in
            // Pick up a new day (and the latest usage) when the app comes back.
            guard phase == .active else { return }
            filter = ScreenTimeReportFilter.lastWeek()
        }
    }
}
