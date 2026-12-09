import Combine
import Foundation

@MainActor
final class DashboardViewModel: ObservableObject {
    @Published private(set) var state: DashboardViewState = .loading

    private let dataProvider: any DashboardDataProviding
    private let snapshotBuilder: DashboardSnapshotBuilder
    private let analytics: any AnalyticsTracking

    init(
        dataProvider: any DashboardDataProviding = TrackedScreenTimeDataService(),
        snapshotBuilder: DashboardSnapshotBuilder = DashboardSnapshotBuilder(),
        analytics: any AnalyticsTracking = LocalAnalyticsTracker()
    ) {
        self.dataProvider = dataProvider
        self.snapshotBuilder = snapshotBuilder
        self.analytics = analytics
    }

    func loadDashboard() async {
        state = .loading

        do {
            try Task.checkCancellation()
            guard let data = try await dataProvider.loadDashboardData() else {
                state = .empty
                return
            }
            try Task.checkCancellation()

            state = .loaded(try snapshotBuilder.makeSnapshot(from: data))
        } catch is CancellationError {
            return
        } catch {
            analytics.track(.dashboardLoadFailed)
            state = .failed(error.localizedDescription)
        }
    }
}
