import DeviceActivity
import SwiftUI

/// Names shared by the app, which embeds each report on Home, and the report extension, which draws it.
extension DeviceActivityReport.Context {
    static var monkMood: Self { Self("Monk Mood") }
    static var dailySummary: Self { Self("Daily Summary") }
    static var screenTimeTrend: Self { Self("Screen Time Trend") }
}
