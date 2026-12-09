import DeviceActivity
import SwiftUI

/// Home on a real device: the cards are drawn by the Screen Time report extension
/// from this iPhone's actual usage, in a single report.
struct RealScreenTimeDashboardView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.scenePhase) private var scenePhase
    // Room for the monk card, today's summary and the trend card, with spacing between them.
    @ScaledMetric private var reportHeight: CGFloat = 860
    @State private var filter = ScreenTimeReportFilter.lastWeek()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PocketMonkSpacing.large) {
                DashboardGreeting()
                DeviceActivityReport(.screenTimeDashboard, filter: filter)
                    .frame(height: reportHeight)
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
