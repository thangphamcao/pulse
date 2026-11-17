import SwiftUI

enum MainTab: Int, Hashable, CaseIterable, Identifiable {
    case dashboard
    case history
    case analytics
    case settings
    
    var id: Int { rawValue }
    
    var title: String {
        switch self {
        case .dashboard: "Dashboard"
        case .history: "History"
        case .analytics: "Analytics"
        case .settings: "Settings"
        }
    }
    
    var systemImage: String {
        switch self {
        case .dashboard: "figure.run"
        case .history: "clock.arrow.trianglehead.counterclockwise.rotate.90"
        case .analytics: "chart.xyaxis.line"
        case .settings: "gearshape"
        }
    }
}
