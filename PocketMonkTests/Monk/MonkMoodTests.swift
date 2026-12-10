import Testing
@testable import Pocket_Monk

struct MonkMoodTests {
    @Test func everyScoreMapsToExactlyOneMood() {
        for score in 0...100 {
            let matches = MonkMood.allCases.filter { $0.scoreRange.contains(score) }
            #expect(matches.count == 1, "score \(score) matched \(matches)")
            #expect(MonkMood.from(zenScore: score) == matches.first)
        }
    }

    @Test(arguments: [
        (100, MonkMood.superZen), (85, .superZen), (84, .calm), (70, .calm),
        (69, .neutral), (45, .neutral), (44, .agitated), (25, .agitated), (24, .distressed), (0, .distressed),
    ])
    func boundariesMatchTheMoodRules(score: Int, mood: MonkMood) {
        #expect(MonkMood.from(zenScore: score) == mood)
    }

    @Test func outOfRangeScoresAreClamped() {
        #expect(MonkMood.from(zenScore: 140) == .superZen)
        #expect(MonkMood.from(zenScore: -10) == .distressed)
    }
}
