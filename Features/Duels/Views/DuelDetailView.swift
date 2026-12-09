import SwiftUI

/// Value pushed onto the Duels navigation stack to show one duel's details.
struct DuelDetailRoute: Hashable {
    let duelID: UUID
}

/// Everything about one past duel: who, when, the stake, both scores and the outcome.
struct DuelDetailView: View {
    @Environment(\.colorScheme) private var colorScheme
    @State private var isResultCardPresented = false

    let duel: DuelRecord
    let pointBalance: Int?

    var body: some View {
        List {
            Section {
                DuelDetailHeader(duel: duel)
            }
            Section("Challenge") {
                LabeledContent("Opponent", value: "@\(duel.opponentUsername)")
                LabeledContent("Window", value: DuelRules.durationLabel(for: duel.duration, seconds: duel.durationSeconds))
                LabeledContent("Stake", value: DuelStake.title(for: duel.stakePoints) ?? String(localized: "Unknown stake"))
                LabeledContent("Created", value: duel.createdAt.formatted(date: .abbreviated, time: .shortened))
                if let startedAt = duel.startedAt {
                    LabeledContent("Started", value: startedAt.formatted(date: .abbreviated, time: .shortened))
                }
                if let endsAt = duel.endsAt {
                    LabeledContent("Ended", value: endsAt.formatted(date: .abbreviated, time: .shortened))
                }
            }
            if duel.status == .finished {
                Section("Zen scores") {
                    DuelScoreRow(title: "You", start: duel.userZenScoreAtStart, end: duel.userZenScoreAtEnd, change: duel.userZenChange)
                    DuelScoreRow(title: "@\(duel.opponentUsername)", start: duel.opponentZenScoreAtStart, end: duel.opponentZenScoreAtEnd, change: duel.opponentZenChange)
                }
            }
            if duel.winner != nil {
                Section {
                    Button("Show result card", systemImage: "rectangle.portrait.on.rectangle.portrait") {
                        isResultCardPresented = true
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(PocketMonkColors.canvas.color(for: colorScheme))
        .navigationTitle("@\(duel.opponentUsername)")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $isResultCardPresented) {
            DuelResultView(duel: duel, pointBalance: pointBalance)
                .presentationDetents([.large])
        }
    }
}

private struct DuelDetailHeader: View {
    let duel: DuelRecord

    var body: some View {
        HStack(spacing: PocketMonkSpacing.medium) {
            Image(systemName: duel.winner?.systemImage ?? duel.status.systemImage)
                .font(.title)
                .frame(width: 44, height: 44)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: PocketMonkSpacing.extraSmall) {
                Text(duel.winner?.title ?? duel.status.title)
                    .font(.headline)
                Text("Duel with @\(duel.opponentUsername)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

private struct DuelScoreRow: View {
    let title: String
    let start: Int?
    let end: Int?
    let change: Int?

    var body: some View {
        LabeledContent(title) {
            if let start, let end, let change {
                Text("\(start) → \(end) (\(change >= 0 ? "+" : "")\(change))")
                    .monospacedDigit()
            } else {
                Text("Not recorded")
            }
        }
    }
}
