//
//  AnalyticsTabView.swift
//  Pulse
//
//  Created by Phạm Cao Thắng on 18/7/26.
//

import SwiftUI

struct AnalyticsTabView: View {

    @Environment(AppRouter.self) private var router

    var body: some View {

        @Bindable var router = router

        AnalyticsView()
            .navigation(
                path: $router.analytics.path,
                route: AnalyticsRoute.self
            ) { route in

                switch route {

                case .analytics:
                    AnalyticsView()
                }
            }
    }
}
