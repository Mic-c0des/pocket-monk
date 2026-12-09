import SwiftUI

struct ScreenTimeDashboardReportView: View {
    let result: ScreenTimeReportResult

    var body: some View {
        VStack(alignment: .leading, spacing: PocketMonkSpacing.large) {
            if let snapshot = result.snapshot {
                MonkMoodCard(snapshot: snapshot)
                DailySummaryCard(snapshot: snapshot)
                ScreenTimeTrendCard(snapshot: snapshot)
            } else {
                ScreenTimeUnavailableCard(result: result)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
}

private struct ScreenTimeUnavailableCard: View {
    let result: ScreenTimeReportResult

    var body: some View {
        PocketMonkCard {
            VStack(alignment: .leading, spacing: PocketMonkSpacing.small) {
                Label("Screen time isn’t available yet", systemImage: "hourglass")
                    .font(.headline)
                Text("Make sure Screen Time is turned on in iPhone Settings → Screen Time. iOS can take a little while to share new usage.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                #if DEBUG
                // Shows what iOS actually delivered, to tell "no data shared" apart from a parsing problem.
                Text("Debug: \(result.activityCount) activities · \(result.segmentCount) segments · \(result.totalMinutes) min")
                    .font(.caption.monospaced())
                    .foregroundStyle(.secondary)
                #endif
            }
        }
    }
}

#Preview("Unavailable") {
    ScreenTimeDashboardReportView(
        result: ScreenTimeReportResult(snapshot: nil, activityCount: 0, segmentCount: 0, totalMinutes: 0)
    )
    .padding()
}
