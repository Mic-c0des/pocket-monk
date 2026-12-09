import DeviceActivity
import SwiftUI

/// Shared by the app, which embeds the report on Home, and the report extension, which draws it.
extension DeviceActivityReport.Context {
    static var screenTimeDashboard: Self { Self("Screen Time Dashboard") }
}
