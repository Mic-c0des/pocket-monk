import SwiftUI

struct SettingsView: View {
    @Environment(\.colorScheme) private var colorScheme
    // The Live Activity shows the monk's current mood, so Settings loads the same summary as Home.
    @StateObject private var dashboardViewModel: DashboardViewModel

    init(dashboardViewModel: DashboardViewModel? = nil) {
        _dashboardViewModel = StateObject(
            wrappedValue: dashboardViewModel ?? DashboardViewModel()
        )
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PocketMonkSpacing.large) {
                Text("Your account and app preferences.")
                    .font(.body)
                    .foregroundStyle(.secondary)

                LockScreenSettingsSection(state: dashboardViewModel.state)
            }
            .padding(PocketMonkSpacing.large)
            .frame(maxWidth: 640, alignment: .leading)
            .frame(maxWidth: .infinity, alignment: .top)
        }
        .background(PocketMonkColors.canvas.color(for: colorScheme))
        .navigationTitle("Settings")
        .task {
            await dashboardViewModel.loadDashboard()
        }
    }
}

private struct LockScreenSettingsSection: View {
    let state: DashboardViewState

    var body: some View {
        switch state {
        case .loading:
            ProgressView("Loading your monk…")
                .frame(maxWidth: .infinity)
        case let .loaded(snapshot):
            LiveActivityCard(snapshot: snapshot)
        case .empty:
            unavailableCard(detail: "Your Lock Screen monk appears once a daily summary is available.")
        case let .failed(message):
            unavailableCard(detail: message)
        }
    }

    private func unavailableCard(detail: String) -> some View {
        PocketMonkCard {
            PocketMonkListRow(
                title: "Lock Screen unavailable",
                detail: detail,
                systemImage: "lock.iphone"
            )
        }
    }
}

#Preview("Settings") {
    NavigationStack {
        SettingsView()
    }
}
