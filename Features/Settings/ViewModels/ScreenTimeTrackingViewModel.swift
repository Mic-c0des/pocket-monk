import Combine
@preconcurrency import FamilyControls
import Foundation

/// Owns which apps count toward the Lock Screen monk and duels, and keeps Device Activity
/// monitoring in sync with that choice.
@MainActor
final class ScreenTimeTrackingViewModel: ObservableObject {
    @Published var selection = FamilyActivitySelection()
    @Published var isPickerPresented = false
    @Published private(set) var isTracking = false
    @Published private(set) var errorMessage: String?

    private let selectionStore: any ScreenTimeSelectionStoring
    private let monitoring: any ScreenTimeMonitoring

    init(
        selectionStore: any ScreenTimeSelectionStoring = ScreenTimeSelectionStore(),
        monitoring: any ScreenTimeMonitoring = DeviceActivityMonitoringService()
    ) {
        self.selectionStore = selectionStore
        self.monitoring = monitoring
    }

    func loadSelection() {
        do {
            selection = try selectionStore.loadSelection()
            isTracking = Self.hasTrackedItems(selection)
            // Apps may have been chosen before monitoring could run (or iOS dropped it), so make sure
            // the schedule is active whenever there is a selection.
            if isTracking, !monitoring.isMonitoring {
                try monitoring.startMonitoring(selection: selection)
            }
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func chooseTrackedApps() {
        isPickerPresented = true
    }

    func applySelection() {
        do {
            try selectionStore.saveSelection(selection)
            if Self.hasTrackedItems(selection) {
                try monitoring.startMonitoring(selection: selection)
                isTracking = true
            } else {
                monitoring.stopMonitoring()
                isTracking = false
            }
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private static func hasTrackedItems(_ selection: FamilyActivitySelection) -> Bool {
        !selection.applicationTokens.isEmpty
            || !selection.categoryTokens.isEmpty
            || !selection.webDomainTokens.isEmpty
    }
}
