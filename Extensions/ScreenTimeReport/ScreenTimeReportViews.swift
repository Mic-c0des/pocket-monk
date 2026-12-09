import SwiftUI

struct ScreenTimeDashboardReportView: View {
    let snapshot: DashboardSnapshot?

    var body: some View {
        VStack(alignment: .leading, spacing: PocketMonkSpacing.large) {
            if let snapshot {
                MonkMoodCard(snapshot: snapshot)
                DailySummaryCard(snapshot: snapshot)
                ScreenTimeTrendCard(snapshot: snapshot)
            } else {
                ScreenTimeUnavailableCard()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
}

private struct ScreenTimeUnavailableCard: View {
    var body: some View {
        PocketMonkCard {
            VStack(alignment: .leading, spacing: PocketMonkSpacing.small) {
                Label("Screen time isn’t available yet", systemImage: "hourglass")
                    .font(.headline)
                Text("iOS can take a little while to share usage after you allow Screen Time access. Check back soon.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

#Preview("Unavailable") {
    ScreenTimeDashboardReportView(snapshot: nil)
        .padding()
}
