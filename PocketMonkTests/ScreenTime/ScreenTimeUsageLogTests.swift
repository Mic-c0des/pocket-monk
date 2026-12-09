import Foundation
import Testing
@testable import Pocket_Monk

struct ScreenTimeUsageLogTests {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar
    }()

    private func day(_ dayOfMonth: Int, hour: Int = 12) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 12, day: dayOfMonth, hour: hour))!
    }

    @Test func recordingKeepsTheLargestRunningTotalForTheDay() {
        var log = ScreenTimeUsageLog()
        log.record(minutes: 45, on: day(8, hour: 9), calendar: calendar)
        log.record(minutes: 30, on: day(8, hour: 10), calendar: calendar)
        log.record(minutes: 60, on: day(8, hour: 11), calendar: calendar)

        #expect(log.minutes(on: day(8), calendar: calendar) == 60)
    }

    @Test func negativeMinutesAreRecordedAsZero() {
        var log = ScreenTimeUsageLog()
        log.record(minutes: -15, on: day(8), calendar: calendar)

        #expect(log.minutes(on: day(8), calendar: calendar) == 0)
        #expect(!log.isEmpty)
    }

    @Test func daysRoundTripThroughTheirKeys() {
        var log = ScreenTimeUsageLog()
        log.record(minutes: 90, on: day(5, hour: 23), calendar: calendar)

        let days = log.days(calendar: calendar)

        #expect(days.count == 1)
        #expect(days.first?.start == calendar.startOfDay(for: day(5)))
        #expect(days.first?.minutes == 90)
    }

    @Test func dayKeyIsZeroPadded() {
        #expect(ScreenTimeUsageLog.dayKey(for: day(5), calendar: calendar) == "2026-12-05")
    }

    @Test(arguments: ["", "2026-12", "abcd-ef-gh"])
    func malformedKeysAreIgnored(key: String) {
        #expect(ScreenTimeUsageLog.date(fromDayKey: key, calendar: calendar) == nil)
    }
}
