@preconcurrency import FamilyControls
import Foundation

/// Persists which apps, categories, and websites the user chose to count toward screen time.
@MainActor
protocol ScreenTimeSelectionStoring {
    func loadSelection() throws -> FamilyActivitySelection
    func saveSelection(_ selection: FamilyActivitySelection) throws
}

@MainActor
struct ScreenTimeSelectionStore: ScreenTimeSelectionStoring {
    private static let selectionKey = "screenTime.selection"

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func loadSelection() throws -> FamilyActivitySelection {
        guard let encoded = defaults.data(forKey: Self.selectionKey) else {
            return FamilyActivitySelection()
        }
        return try JSONDecoder().decode(FamilyActivitySelection.self, from: encoded)
    }

    func saveSelection(_ selection: FamilyActivitySelection) throws {
        defaults.set(try JSONEncoder().encode(selection), forKey: Self.selectionKey)
    }
}
