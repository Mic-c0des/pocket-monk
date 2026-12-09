import Foundation

/// Dashboard data built from the minutes the activity monitor extension records.
///
/// This is how the app itself (the Lock Screen Live Activity and duels) sees real screen time:
/// Apple keeps the report extension's numbers out of the app. Falls back to `fallback` while
/// nothing has been recorded, which keeps the Simulator demo working.
struct TrackedScreenTimeDataService: DashboardDataProviding {
    private let store: ScreenTimeUsageStore
    private let fallback: (any DashboardDataProviding)?
    private let monk: Monk
    private let calendar: Calendar
    private let now: @Sendable () -> Date

    init(
        store: ScreenTimeUsageStore = ScreenTimeUsageStore(),
        fallback: (any DashboardDataProviding)? = Self.defaultFallback,
        monk: Monk = Monk(name: Monk.defaultName),
        calendar: Calendar = .current,
        now: @escaping @Sendable () -> Date = { .now }
    ) {
        self.store = store
        self.fallback = fallback
        self.monk = monk
        self.calendar = calendar
        self.now = now
    }

    /// The Simulator never produces Screen Time events, so it keeps the sample summary.
    static var defaultFallback: (any DashboardDataProviding)? {
        #if targetEnvironment(simulator)
        SampleDashboardDataService()
        #else
        nil
        #endif
    }

    func loadDashboardData() async throws -> DashboardData? {
        let log = try store.loadLog()
        guard !log.isEmpty else {
            return try await fallback?.loadDashboardData()
        }

        let today = now()
        let history = ScreenTimeHistory(segments: log.days(calendar: calendar), calendar: calendar)
        let data = history.dashboardData(monk: monk, now: today)
        return DashboardData(
            monk: data.monk,
            todayScreenTimeMinutes: data.todayScreenTimeMinutes,
            baselineAverageMinutes: data.baselineAverageMinutes,
            recentDays: data.recentDays,
            lastUpdatedAt: try store.lastUpdatedAt() ?? today
        )
    }
}
