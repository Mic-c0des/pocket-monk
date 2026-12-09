import DeviceActivity
import Foundation

enum ScreenTimeReportFilter {
    /// All of today's screen time plus the previous week, split by day: enough for today's
    /// score, its baseline, and the seven-day trend. No app selection is needed.
    static func lastWeek(now: Date = .now, calendar: Calendar = .current) -> DeviceActivityFilter {
        let today = calendar.startOfDay(for: now)
        let start = calendar.date(byAdding: .day, value: -ScreenTimeHistory.trendDays, to: today) ?? today
        return DeviceActivityFilter(
            segment: .daily(during: DateInterval(start: start, end: now)),
            users: .all,
            devices: .init([.iPhone, .iPad])
        )
    }
}
