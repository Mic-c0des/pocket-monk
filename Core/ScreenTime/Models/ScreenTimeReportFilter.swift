import DeviceActivity
import Foundation

enum ScreenTimeReportFilter {
    /// Screen time for today and the previous week, split by day: enough for today's score,
    /// its baseline, and the seven-day trend. No app selection is needed.
    ///
    /// Users and devices keep Apple's defaults (everything this authorization can see), the most
    /// permissive form, so the report isn't accidentally narrowed to nothing.
    static func lastWeek(now: Date = .now, calendar: Calendar = .current) -> DeviceActivityFilter {
        let today = calendar.startOfDay(for: now)
        let start = calendar.date(byAdding: .day, value: -ScreenTimeHistory.trendDays, to: today) ?? today
        return DeviceActivityFilter(segment: .daily(during: DateInterval(start: start, end: now)))
    }
}
