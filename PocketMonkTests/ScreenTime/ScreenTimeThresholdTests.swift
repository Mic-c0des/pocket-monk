import Testing
@testable import Pocket_Monk

struct ScreenTimeThresholdTests {
    @Test func eventNamesRoundTripToMinutes() {
        for minutes in ScreenTimeThreshold.allMinutes {
            let name = ScreenTimeThreshold.eventName(forMinutes: minutes)
            #expect(ScreenTimeThreshold.minutes(fromEventName: name) == minutes)
        }
    }

    @Test func thresholdsCoverTheDayInFifteenMinuteSteps() {
        let minutes = ScreenTimeThreshold.allMinutes

        #expect(minutes.first == 15)
        #expect(minutes.last == 16 * 60)
        #expect(minutes.count == 64)
    }

    @Test(arguments: ["", "pocketmonk.usage.", "pocketmonk.usage.abc", "pocketmonk.usage.0", "other.15"])
    func unrelatedEventNamesAreIgnored(name: String) {
        #expect(ScreenTimeThreshold.minutes(fromEventName: name) == nil)
    }
}
