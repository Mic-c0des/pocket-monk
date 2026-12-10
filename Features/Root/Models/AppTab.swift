import Foundation

enum AppTab: String, CaseIterable, Identifiable, Sendable {
    case dashboard
    case friends
    case duels
    case settings

    var id: String { rawValue }

    var title: String {
        switch self {
        case .dashboard: String(localized: "Home")
        case .friends: String(localized: "Friends")
        case .duels: String(localized: "Duels")
        case .settings: String(localized: "Settings")
        }
    }

    var systemImage: String {
        switch self {
        case .dashboard: "leaf"
        case .friends: "person.2"
        case .duels: "figure.martial.arts"
        case .settings: "slider.horizontal.3"
        }
    }

    var analyticsEvent: AnalyticsEvent {
        switch self {
        case .dashboard: .homeViewed
        case .friends: .friendsViewed
        case .duels: .duelsViewed
        case .settings: .settingsViewed
        }
    }
}
