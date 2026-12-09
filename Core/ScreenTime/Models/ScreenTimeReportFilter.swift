import DeviceActivity
import Foundation

enum ScreenTimeReportFilter {
    /// This iPhone's screen time for today and the previous week, split into whole days:
    /// enough for today's score, its baseline, and the seven-day trend. No app selection is needed.
    static func lastWeek(now: Date = .now, calendar: Calendar = .current) -> DeviceActivityFilter {
        let today = calendar.startOfDay(for: now)
        let start = calendar.date(byAdding: .day, value: -ScreenTimeHistory.trendDays, to: today) ?? today
        let end = calendar.date(byAdding: .day, value: 1, to: today) ?? now
        return DeviceActivityFilter(
            segment: .daily(during: DateInterval(start: start, end: end)),
            users: .all,
            devices: .init([.iPhone])
        )
    }
}
