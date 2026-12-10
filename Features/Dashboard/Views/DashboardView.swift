import SwiftUI

struct DashboardView: View {
    @StateObject private var viewModel: DashboardViewModel

    init(viewModel: DashboardViewModel? = nil) {
        _viewModel = StateObject(
            wrappedValue: viewModel ?? DashboardViewModel()
        )
    }

    var body: some View {
        content
            .navigationTitle("Home")
            .navigationBarTitleDisplayMode(.inline)
    }

    /// The Simulator has no Screen Time data, so it keeps showing the sample summary.
    @ViewBuilder
    private var content: some View {
        #if targetEnvironment(simulator)
        sampleContent
            .task {
                await viewModel.loadDashboard()
            }
        #else
        RealScreenTimeDashboardView()
        #endif
    }

    @ViewBuilder
    private var sampleContent: some View {
        switch viewModel.state {
        case .loading:
            DashboardLoadingView()
        case .empty:
            DashboardEmptyView(retry: loadDashboard)
        case let .loaded(snapshot):
            DashboardContentView(snapshot: snapshot)
        case let .failed(message):
            DashboardErrorView(message: message, retry: loadDashboard)
        }
    }

    private func loadDashboard() {
        Task {
            await viewModel.loadDashboard()
        }
    }
}

private struct DashboardContentView: View {
    @Environment(\.colorScheme) private var colorScheme

    let snapshot: DashboardSnapshot

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: PocketMonkSpacing.large) {
                DashboardGreeting()
                if snapshot.isStale {
                    Label(
                        "Screen-time data may be out of date",
                        systemImage: "clock.arrow.circlepath"
                    )
                    .font(.subheadline)
                    .foregroundStyle(PocketMonkColors.ember.color(for: colorScheme))
                }
                MonkMoodCard(snapshot: snapshot)
                DailySummaryCard(snapshot: snapshot)
                ScreenTimeTrendCard(snapshot: snapshot)
            }
            .padding(PocketMonkSpacing.large)
            .frame(maxWidth: 640, alignment: .leading)
            .frame(maxWidth: .infinity, alignment: .top)
        }
        .background(PocketMonkColors.canvas.color(for: colorScheme))
    }
}

private struct DashboardLoadingView: View {
    var body: some View {
        ProgressView("Preparing your daily summary…")
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .accessibilityLabel("Loading your screen-time summary")
    }
}

private struct DashboardEmptyView: View {
    let retry: () -> Void

    var body: some View {
        PocketMonkMessageView(
            title: "No screen-time summary yet",
            detail: "Your daily zen summary will appear when screen-time data is available.",
            systemImage: "hourglass"
        ) {
            Button("Try again", systemImage: "arrow.clockwise", action: retry)
                .buttonStyle(.bordered)
        }
    }
}

private struct DashboardErrorView: View {
    let message: String
    let retry: () -> Void

    var body: some View {
        PocketMonkMessageView(
            title: "We couldn’t load your summary",
            detail: message,
            systemImage: "exclamationmark.triangle"
        ) {
            Button("Try again", systemImage: "arrow.clockwise", action: retry)
                .buttonStyle(.bordered)
        }
    }
}

#Preview("Dashboard") {
    NavigationStack {
        DashboardView()
    }
}
