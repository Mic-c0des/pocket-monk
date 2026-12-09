import Foundation

/// Minutes of tracked screen time per calendar day, as recorded by the activity monitor extension.
///
/// Shared by the app and the monitor extension. Scoring happens in `ScreenTimeHistory`, the same
/// type the report extension uses, so the Lock Screen and Home score a day the same way.
nonisolated struct ScreenTimeUsageLog: Codable, Equatable, Sendable {
    private(set) var minutesByDay: [String: Int]

    init(minutesByDay: [String: Int] = [:]) {
        self.minutesByDay = minutesByDay
    }

    var isEmpty: Bool {
        minutesByDay.isEmpty
    }

    /// Threshold events only ever report a running total, so keep the largest value seen for the day.
    mutating func record(minutes: Int, on date: Date, calendar: Calendar = .current) {
        let key = Self.dayKey(for: date, calendar: calendar)
        minutesByDay[key] = max(minutesByDay[key] ?? 0, max(minutes, 0))
    }

    func minutes(on date: Date, calendar: Calendar = .current) -> Int {
        minutesByDay[Self.dayKey(for: date, calendar: calendar)] ?? 0
    }

    /// Each recorded day as a start-of-day date and its minutes.
    func days(calendar: Calendar = .current) -> [(start: Date, minutes: Int)] {
        minutesByDay.compactMap { key, minutes in
            Self.date(fromDayKey: key, calendar: calendar).map { ($0, minutes) }
        }
    }

    static func dayKey(for date: Date, calendar: Calendar = .current) -> String {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
    }

    static func date(fromDayKey key: String, calendar: Calendar = .current) -> Date? {
        let parts = key.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return nil }
        return calendar.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2]))
    }
}
