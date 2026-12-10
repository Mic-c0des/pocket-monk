import Foundation
import Testing
@testable import Pocket_Monk

private struct StubDashboardDataProvider: DashboardDataProviding {
    let data: DashboardData?

    func loadDashboardData() async throws -> DashboardData? {
        data
    }
}

struct TrackedScreenTimeDataServiceTests {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar
    }()

    private var today: Date {
        calendar.date(from: DateComponents(year: 2026, month: 11, day: 18, hour: 15))!
    }

    private func makeStore() throws -> ScreenTimeUsageStore {
        let store = ScreenTimeUsageStore(suiteName: "PocketMonkTests.\(UUID().uuidString)")
        try store.removeAll()
        return store
    }

    @Test func usesTheFallbackUntilUsageIsRecorded() async throws {
        let fallbackData = DashboardData(
            monk: Monk(name: "Sample"),
            todayScreenTimeMinutes: 10,
            baselineAverageMinutes: 20,
            recentDays: [],
            lastUpdatedAt: today
        )
        let service = TrackedScreenTimeDataService(
            store: try makeStore(),
            fallback: StubDashboardDataProvider(data: fallbackData),
            calendar: calendar,
            now: { [today] in today }
        )

        #expect(try await service.loadDashboardData() == fallbackData)
    }

    @Test func returnsNothingWithoutUsageOrFallback() async throws {
        let service = TrackedScreenTimeDataService(store: try makeStore(), fallback: nil, calendar: calendar)

        #expect(try await service.loadDashboardData() == nil)
    }

    @Test func buildsDashboardDataFromRecordedUsage() async throws {
        let store = try makeStore()
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today)!
        try store.recordUsage(minutes: 200, at: yesterday, calendar: calendar)
        try store.recordUsage(minutes: 90, at: today, calendar: calendar)
        let service = TrackedScreenTimeDataService(
            store: store,
            fallback: StubDashboardDataProvider(data: nil),
            calendar: calendar,
            now: { [today] in today }
        )

        let data = try #require(try await service.loadDashboardData())

        #expect(data.todayScreenTimeMinutes == 90)
        #expect(data.baselineAverageMinutes == 200)
        #expect(data.recentDays.count == ScreenTimeHistory.trendDays)
        #expect(data.recentDays.suffix(2).map(\.minutes) == [200, 90])
        #expect(data.lastUpdatedAt == today)
    }
}
