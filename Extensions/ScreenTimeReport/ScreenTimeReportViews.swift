import SwiftUI

struct MonkMoodReportView: View {
    let snapshot: DashboardSnapshot?

    var body: some View {
        if let snapshot {
            MonkMoodCard(snapshot: snapshot)
        } else {
            ScreenTimeUnavailableCard()
        }
    }
}

struct DailySummaryReportView: View {
    let snapshot: DashboardSnapshot?

    var body: some View {
        if let snapshot {
            DailySummaryCard(snapshot: snapshot)
        } else {
            ScreenTimeUnavailableCard()
        }
    }
}

struct ScreenTimeTrendReportView: View {
    let snapshot: DashboardSnapshot?

    var body: some View {
        if let snapshot {
            ScreenTimeTrendCard(snapshot: snapshot)
        } else {
            ScreenTimeUnavailableCard()
        }
    }
}

private struct ScreenTimeUnavailableCard: View {
    var body: some View {
        PocketMonkCard {
            Label("Screen-time details aren’t available yet.", systemImage: "hourglass")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }
}

#Preview("Unavailable") {
    MonkMoodReportView(snapshot: nil)
        .padding()
}
