import Foundation

/// Minutes of screen time per day, as reported by Device Activity.
struct ScreenTimeHistory: Equatable, Sendable {
    static let trendDays = 7

    private let minutesByDay: [Date: Int]
    private let calendar: Calendar

    /// Several segments can fall on the same day, so minutes are summed per calendar day.
    init(segments: [(start: Date, minutes: Int)], calendar: Calendar = .current) {
        var minutesByDay: [Date: Int] = [:]
        for segment in segments {
            minutesByDay[calendar.startOfDay(for: segment.start), default: 0] += max(segment.minutes, 0)
        }
        self.minutesByDay = minutesByDay
        self.calendar = calendar
    }

    /// Whether any day has recorded usage.
    var hasUsage: Bool {
        minutesByDay.values.contains { $0 > 0 }
    }

    func minutes(on date: Date) -> Int {
        minutesByDay[calendar.startOfDay(for: date)] ?? 0
    }

    /// Average of the previous week's days that have any usage. With no history yet,
    /// today is the baseline, so the first day scores a neutral 50.
    func baselineMinutes(before date: Date) -> Int {
        let earlierDays = (1...Self.trendDays).compactMap { offset -> Int? in
            guard let day = calendar.date(byAdding: .day, value: -offset, to: date) else { return nil }
            let minutes = minutes(on: day)
            return minutes > 0 ? minutes : nil
        }
        guard !earlierDays.isEmpty else { return max(minutes(on: date), 1) }
        let average = Double(earlierDays.reduce(0, +)) / Double(earlierDays.count)
        return max(Int(average.rounded()), 1)
    }

    /// The last week ending on `date`, oldest first, with days without usage as zero.
    func recentDays(endingOn date: Date) -> [DailyScreenTime] {
        let today = calendar.startOfDay(for: date)
        return (0..<Self.trendDays).reversed().compactMap { offset in
            guard let day = calendar.date(byAdding: .day, value: -offset, to: today) else { return nil }
            return DailyScreenTime(date: day, minutes: minutes(on: day))
        }
    }

    func dashboardData(monk: Monk, now: Date) -> DashboardData {
        DashboardData(
            monk: monk,
            todayScreenTimeMinutes: minutes(on: now),
            baselineAverageMinutes: baselineMinutes(before: now),
            recentDays: recentDays(endingOn: now),
            lastUpdatedAt: now
        )
    }

    static func == (lhs: ScreenTimeHistory, rhs: ScreenTimeHistory) -> Bool {
        lhs.minutesByDay == rhs.minutesByDay
    }
}
