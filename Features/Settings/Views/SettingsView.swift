import FamilyControls
import SwiftUI

struct SettingsView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.scenePhase) private var scenePhase
    // The Live Activity shows the monk's current mood, so Settings loads the same summary as Home.
    @StateObject private var dashboardViewModel: DashboardViewModel
    @StateObject private var trackingViewModel: ScreenTimeTrackingViewModel

    init(
        dashboardViewModel: DashboardViewModel? = nil,
        trackingViewModel: ScreenTimeTrackingViewModel? = nil
    ) {
        _dashboardViewModel = StateObject(
            wrappedValue: dashboardViewModel ?? DashboardViewModel()
        )
        _trackingViewModel = StateObject(
            wrappedValue: trackingViewModel ?? ScreenTimeTrackingViewModel()
        )
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PocketMonkSpacing.large) {
                Text("Your account and app preferences.")
                    .font(.body)
                    .foregroundStyle(.secondary)

                ScreenTimeTrackingSection(viewModel: trackingViewModel)
                LockScreenSettingsSection(state: dashboardViewModel.state)
                MonkSettingsSection()
            }
            .padding(PocketMonkSpacing.large)
            .frame(maxWidth: 640, alignment: .leading)
            .frame(maxWidth: .infinity, alignment: .top)
        }
        .background(PocketMonkColors.canvas.color(for: colorScheme))
        .navigationTitle("Settings")
        .navigationDestination(for: SettingsRoute.self) { route in
            switch route {
            case .moodGallery:
                MonkMoodGalleryView()
            }
        }
        .familyActivityPicker(
            isPresented: $trackingViewModel.isPickerPresented,
            selection: $trackingViewModel.selection
        )
        .onChange(of: trackingViewModel.selection) {
            trackingViewModel.applySelection()
            reloadSummary()
        }
        .task {
            trackingViewModel.loadSelection()
            await dashboardViewModel.loadDashboard()
        }
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active else { return }
            reloadSummary()
        }
    }

    private func reloadSummary() {
        Task {
            await dashboardViewModel.loadDashboard()
        }
    }
}

private enum SettingsRoute: Hashable {
    case moodGallery
}

private struct MonkSettingsSection: View {
    var body: some View {
        PocketMonkCard {
            VStack(alignment: .leading, spacing: PocketMonkSpacing.medium) {
                PocketMonkSectionLabel(title: "Your monk")
                NavigationLink(value: SettingsRoute.moodGallery) {
                    HStack {
                        PocketMonkListRow(
                            title: "Monk moods",
                            detail: "See every mood and the zen scores behind it.",
                            systemImage: "sparkles"
                        )
                        Image(systemName: "chevron.right")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(.tertiary)
                            .accessibilityHidden(true)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }
}

private struct ScreenTimeTrackingSection: View {
    @ObservedObject var viewModel: ScreenTimeTrackingViewModel

    var body: some View {
        PocketMonkCard {
            VStack(alignment: .leading, spacing: PocketMonkSpacing.medium) {
                PocketMonkSectionLabel(title: "Screen Time tracking")
                Text(viewModel.isTracking ? "Tracking your screen time" : "Choose what counts")
                    .font(.headline)
                Text("Your Lock Screen monk and duels use the apps you choose here. Pick All Apps & Categories to match Home.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Button(
                    viewModel.isTracking ? "Change tracked apps" : "Choose apps to track",
                    systemImage: "checklist",
                    action: viewModel.chooseTrackedApps
                )
                .buttonStyle(.borderedProminent)

                if let errorMessage = viewModel.errorMessage {
                    Text("Couldn’t update tracking: \(errorMessage)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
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
            unavailableCard(detail: "Your Lock Screen monk appears once Pocket Monk has recorded tracked screen time. Choose apps above if you haven’t yet.")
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
