//
//  DashboardTabView.swift
//  Pulse
//
//  Created by Phạm Cao Thắng on 18/7/26.
//

import SwiftUI

struct DashboardTabView: View {

    @Environment(AppRouter.self) private var router

    var body: some View {

        @Bindable var router = router

        DashBoardView()
            .navigation(
                path: $router.dashboard.path,
                route: DashboardRoute.self
            ) { route in

                switch route {

                case .dashboard:
                    DashBoardView()
                }
            }
    }
}
