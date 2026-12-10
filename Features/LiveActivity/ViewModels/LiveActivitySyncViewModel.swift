import Combine
import Foundation
import OSLog

/// Keeps a running Live Activity in step with the latest tracked screen time
/// whenever the app becomes active, whichever tab is showing.
@MainActor
final class LiveActivitySyncViewModel: ObservableObject {
    private let dataProvider: any DashboardDataProviding
    private let snapshotBuilder: DashboardSnapshotBuilder
    private let service: any MonkLiveActivityServicing
    private let logger = Logger(subsystem: "mic.Pocket-Monk", category: "live-activity")

    init(
        dataProvider: any DashboardDataProviding = TrackedScreenTimeDataService(),
        snapshotBuilder: DashboardSnapshotBuilder = DashboardSnapshotBuilder(),
        service: any MonkLiveActivityServicing = MonkLiveActivityService()
    ) {
        self.dataProvider = dataProvider
        self.snapshotBuilder = snapshotBuilder
        self.service = service
    }

    func syncWithLatestScreenTime() async {
        guard service.isActive else { return }
        do {
            guard let data = try await dataProvider.loadDashboardData() else { return }
            await service.updateIfNeeded(snapshot: try snapshotBuilder.makeSnapshot(from: data))
        } catch {
            logger.error("Could not refresh the Live Activity: \(error.localizedDescription, privacy: .public)")
        }
    }
}
