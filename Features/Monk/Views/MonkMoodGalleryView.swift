import SwiftUI

/// A gallery of every mood the monk can be in, with the zen scores that cause it.
struct MonkMoodGalleryView: View {
    @Environment(\.colorScheme) private var colorScheme
    @ScaledMetric private var minimumTileWidth: CGFloat = 160

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PocketMonkSpacing.large) {
                Text("Your monk’s mood follows your zen score. Less screen time than your usual day means a calmer monk.")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)

                LazyVGrid(
                    columns: [GridItem(.adaptive(minimum: minimumTileWidth), spacing: PocketMonkSpacing.medium)],
                    spacing: PocketMonkSpacing.medium
                ) {
                    ForEach(MonkMood.allCases, id: \.self) { mood in
                        MonkMoodTile(mood: mood)
                    }
                }
            }
            .padding(PocketMonkSpacing.large)
            .frame(maxWidth: 640, alignment: .leading)
            .frame(maxWidth: .infinity, alignment: .top)
        }
        .background(PocketMonkColors.canvas.color(for: colorScheme))
        .navigationTitle("Monk moods")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct MonkMoodTile: View {
    @Environment(\.colorScheme) private var colorScheme

    let mood: MonkMood

    private var tint: Color {
        mood.colorToken.color(for: colorScheme)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: PocketMonkSpacing.small) {
            Image(systemName: mood.systemImage)
                .font(.title2)
                .foregroundStyle(tint)
                .frame(width: 44, height: 44)
                .background(tint.opacity(0.14), in: Circle())
                .accessibilityHidden(true)
            Text(mood.title)
                .font(.headline)
            Text("Zen score \(mood.scoreRange.lowerBound)–\(mood.scoreRange.upperBound)")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(tint)
            Text(mood.message)
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(PocketMonkSpacing.medium)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(PocketMonkColors.surface.color(for: colorScheme))
        .clipShape(RoundedRectangle(cornerRadius: PocketMonkCornerRadius.medium))
        .accessibilityElement(children: .combine)
    }
}

#Preview("Monk moods") {
    NavigationStack {
        MonkMoodGalleryView()
    }
}
