import Foundation

nonisolated enum ScreenTimeUsageStoreError: LocalizedError, Equatable, Sendable {
    case storageUnavailable

    var errorDescription: String? {
        switch self {
        case .storageUnavailable:
            String(localized: "Screen-time tracking storage isn’t set up for this build.")
        }
    }
}

/// Reads and writes the usage log in the App Group container shared with the monitor extension.
nonisolated struct ScreenTimeUsageStore: Sendable {
    /// Must match the App Group in the app's and the monitor extension's entitlements.
    static let appGroupIdentifier = "group.com.pocketmonk.shared"

    private static let logKey = "screenTime.usageLog"
    private static let updatedAtKey = "screenTime.updatedAt"

    private let suiteName: String

    init(suiteName: String = ScreenTimeUsageStore.appGroupIdentifier) {
        self.suiteName = suiteName
    }

    func loadLog() throws -> ScreenTimeUsageLog {
        let defaults = try userDefaults()
        guard let encoded = defaults.data(forKey: Self.logKey) else {
            return ScreenTimeUsageLog()
        }
        return try JSONDecoder().decode(ScreenTimeUsageLog.self, from: encoded)
    }

    func lastUpdatedAt() throws -> Date? {
        try userDefaults().object(forKey: Self.updatedAtKey) as? Date
    }

    func recordUsage(minutes: Int, at date: Date, calendar: Calendar = .current) throws {
        var log = try loadLog()
        log.record(minutes: minutes, on: date, calendar: calendar)
        let defaults = try userDefaults()
        defaults.set(try JSONEncoder().encode(log), forKey: Self.logKey)
        defaults.set(date, forKey: Self.updatedAtKey)
    }

    func removeAll() throws {
        let defaults = try userDefaults()
        defaults.removeObject(forKey: Self.logKey)
        defaults.removeObject(forKey: Self.updatedAtKey)
    }

    private func userDefaults() throws -> UserDefaults {
        // Without the App Group entitlement, UserDefaults still hands back an object that silently
        // reads nothing, which would look like "no usage recorded". Check the container instead.
        if suiteName.hasPrefix("group."),
           FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: suiteName) == nil {
            throw ScreenTimeUsageStoreError.storageUnavailable
        }
        guard let defaults = UserDefaults(suiteName: suiteName) else {
            throw ScreenTimeUsageStoreError.storageUnavailable
        }
        return defaults
    }
}
