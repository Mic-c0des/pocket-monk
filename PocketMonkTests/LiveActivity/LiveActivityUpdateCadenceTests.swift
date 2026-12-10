import Foundation
import Testing
@testable import Pocket_Monk

struct LiveActivityUpdateCadenceTests {
    private let lastUpdate = Date(timeIntervalSince1970: 1_800_000_000)
    private var current: MonkActivityAttributes.ContentState {
        MonkActivityAttributes.ContentState(mood: "Calm", zenScore: 75, updatedAt: lastUpdate)
    }

    @Test func aChangedScoreIsPublishedImmediately() {
        #expect(LiveActivityUpdateCadence.shouldUpdate(
            current: current, zenScore: 100, mood: "Calm", now: lastUpdate.addingTimeInterval(60)
        ))
    }

    @Test func aChangedMoodIsPublishedImmediately() {
        #expect(LiveActivityUpdateCadence.shouldUpdate(
            current: current, zenScore: 75, mood: "Super zen", now: lastUpdate.addingTimeInterval(60)
        ))
    }

    @Test func anUnchangedStateWaitsForTheMinimumInterval() {
        #expect(!LiveActivityUpdateCadence.shouldUpdate(
            current: current, zenScore: 75, mood: "Calm", now: lastUpdate.addingTimeInterval(60)
        ))
        #expect(LiveActivityUpdateCadence.shouldUpdate(
            current: current, zenScore: 75, mood: "Calm",
            now: lastUpdate.addingTimeInterval(LiveActivityUpdateCadence.minimumInterval)
        ))
    }
}
