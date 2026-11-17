import SwiftUI

@MainActor
@Observable
final class AppRouter {
    
    // MARK: Tab
    
    var selectedTab: MainTab = .dashboard
    
    // MARK: Feature Navigation
    
    var dashboard = NavigationRouter<DashboardRoute>()
    var history = NavigationRouter<HistoryRoute>()
    var analytics = NavigationRouter<AnalyticsRoute>()
    var settings = NavigationRouter<SettingsRoute>()

    var presentedFlow: FullScreenFlow?
    
    var auth = NavigationRouter<AuthRoute>()
    var tracking = NavigationRouter<TrackingRoute>()
}

extension AppRouter {
    
    func present(fullScreen flow: FullScreenFlow) {
        reset(flow)
        presentedFlow = flow
    }
    
    func dismiss(fullScreen flow: FullScreenFlow) {
        reset(flow)
        
        if presentedFlow == flow {
            presentedFlow = nil
        }
    }
    
    private func reset(_ flow: FullScreenFlow) {
        switch flow {
        case .tracking:
            tracking.popToRoot()
        }
    }
}
