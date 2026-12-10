import ActivityKit
import SwiftUI
import WidgetKit

/// Draws the monk Live Activity that the app starts from Settings.
struct MonkLiveActivityWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: MonkActivityAttributes.self) { context in
            MonkLockScreenView(attributes: context.attributes, state: context.state)
        } dynamicIsland: { context in
            let mood = MonkMood.from(zenScore: context.state.zenScore)
            let tint = mood.colorToken.dark.color
            return DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    MonkIllustration(accessibilityLabel: "\(context.attributes.monkName) meditating")
                        .frame(width: 52, height: 52)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    ZenScoreLabel(score: context.state.zenScore)
                        .font(.title2.bold())
                        .foregroundStyle(tint)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    MonkMoodProgress(state: context.state, tint: tint)
                }
            } compactLeading: {
                Image(systemName: mood.systemImage)
                    .foregroundStyle(tint)
                    .accessibilityLabel(context.state.mood)
            } compactTrailing: {
                ZenScoreLabel(score: context.state.zenScore)
                    .foregroundStyle(tint)
            } minimal: {
                ZenScoreLabel(score: context.state.zenScore)
                    .foregroundStyle(tint)
            }
            .keylineTint(tint)
        }
    }
}

private struct MonkLockScreenView: View {
    @Environment(\.colorScheme) private var colorScheme

    let attributes: MonkActivityAttributes
    let state: MonkActivityAttributes.ContentState

    private var tint: Color {
        MonkMood.from(zenScore: state.zenScore).colorToken.color(for: colorScheme)
    }

    var body: some View {
        HStack(spacing: PocketMonkSpacing.medium) {
            MonkIllustration(accessibilityLabel: "\(attributes.monkName) meditating")
                .frame(width: 64, height: 64)

            VStack(alignment: .leading, spacing: PocketMonkSpacing.small) {
                HStack(alignment: .firstTextBaseline) {
                    Text(attributes.monkName)
                        .font(.headline)
                    Spacer()
                    ZenScoreLabel(score: state.zenScore)
                        .font(.headline)
                        .foregroundStyle(tint)
                }
                MonkMoodProgress(state: state, tint: tint)
            }
        }
        .padding(PocketMonkSpacing.medium)
    }
}

private struct MonkMoodProgress: View {
    let state: MonkActivityAttributes.ContentState
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: PocketMonkSpacing.extraSmall) {
            Text(state.mood)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            ProgressView(value: Double(state.zenScore), total: 100)
                .tint(tint)
                .accessibilityLabel("Zen score")
                .accessibilityValue("\(state.zenScore) out of 100")
        }
    }
}

private struct ZenScoreLabel: View {
    let score: Int

    var body: some View {
        Text("\(score)")
            .monospacedDigit()
            .accessibilityLabel("Zen score \(score)")
    }
}

#Preview("Lock Screen", as: .content, using: MonkActivityAttributes(monkName: Monk.defaultName)) {
    MonkLiveActivityWidget()
} contentStates: {
    MonkActivityAttributes.ContentState(mood: "Calm", zenScore: 75, updatedAt: .now)
    MonkActivityAttributes.ContentState(mood: "A little restless", zenScore: 32, updatedAt: .now)
}
