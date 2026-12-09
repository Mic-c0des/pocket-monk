import Foundation
import Testing
@testable import Pocket_Monk

struct ScreenTimeHistoryTests {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar
    }()

    private func day(_ dayOfMonth: Int, hour: Int = 12) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 12, day: dayOfMonth, hour: hour))!
    }

    @Test func segmentsOnTheSameDayAreSummed() {
        let history = ScreenTimeHistory(
            segments: [(day(8, hour: 1), 30), (day(8, hour: 20), 45), (day(7), 60)],
            calendar: calendar
        )

        #expect(history.minutes(on: day(8)) == 75)
        #expect(history.minutes(on: day(7)) == 60)
        #expect(history.minutes(on: day(6)) == 0)
    }

    @Test func negativeSegmentsCountAsZero() {
        let history = ScreenTimeHistory(segments: [(day(8), -20)], calendar: calendar)

        #expect(history.minutes(on: day(8)) == 0)
    }

    @Test func baselineAveragesEarlierDaysWithUsage() {
        let outsideLookback = calendar.date(byAdding: .day, value: -(ScreenTimeHistory.trendDays + 1), to: day(8))!
        let history = ScreenTimeHistory(
            segments: [(day(8), 500), (day(7), 120), (day(5), 240), (outsideLookback, 999)],
            calendar: calendar
        )

        #expect(history.baselineMinutes(before: day(8)) == 180)
    }

    @Test func baselineIsTodayWhenThereIsNoHistory() {
        let history = ScreenTimeHistory(segments: [(day(8), 90)], calendar: calendar)

        #expect(history.baselineMinutes(before: day(8)) == 90)
    }

    @Test func baselineIsNeverZero() {
        let history = ScreenTimeHistory(segments: [], calendar: calendar)

        #expect(history.baselineMinutes(before: day(8)) == 1)
    }

    @Test func recentDaysCoverAWeekOldestFirst() {
        let history = ScreenTimeHistory(segments: [(day(8), 30), (day(2), 50)], calendar: calendar)

        let days = history.recentDays(endingOn: day(8))

        #expect(days.count == ScreenTimeHistory.trendDays)
        #expect(days.first?.date == calendar.startOfDay(for: day(2)))
        #expect(days.map(\.minutes) == [50, 0, 0, 0, 0, 0, 30])
    }

    @Test func dashboardDataUsesTodayAndBaseline() {
        let history = ScreenTimeHistory(segments: [(day(8), 60), (day(7), 240)], calendar: calendar)

        let data = history.dashboardData(monk: Monk(name: "Test"), now: day(8))

        #expect(data.todayScreenTimeMinutes == 60)
        #expect(data.baselineAverageMinutes == 240)
        #expect(data.lastUpdatedAt == day(8))
    }

    @Test func hasUsageOnlyWhenSomeDayHasMinutes() {
        #expect(!ScreenTimeHistory(segments: [], calendar: calendar).hasUsage)
        #expect(!ScreenTimeHistory(segments: [(day(8), 0)], calendar: calendar).hasUsage)
        #expect(ScreenTimeHistory(segments: [(day(8), 1)], calendar: calendar).hasUsage)
    }
}
