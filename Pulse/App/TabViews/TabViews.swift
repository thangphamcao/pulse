import SwiftUI

struct TabViews: View {
    @Environment(AppRouter.self) private var router

    var body: some View {
        @Bindable var router = router

        TabView(selection: $router.selectedTab) {
            ForEach(MainTab.allCases) { tab in
                Tab(tab.title, systemImage: tab.systemImage, value: tab) {
                    content(for: tab)
                }
            }
        }
    }

    @ViewBuilder
    private func content(for tab: MainTab) -> some View {
        switch tab {
        case .dashboard: DashboardTabView()
        case .history: HistoryTabView()
        case .analytics: AnalyticsTabView()
        case .settings: SettingsRootView()
        }
    }
}
