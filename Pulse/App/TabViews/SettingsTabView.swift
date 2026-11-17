//
//  SettingsTabView.swift
//  Pulse
//
//  Created by Phạm Cao Thắng on 18/7/26.
//

import SwiftUI

struct SettingsRootView: View {

    @Environment(AppRouter.self) private var router

    var body: some View {

        @Bindable var router = router

        SettingsView()
            .navigation(
                path: $router.settings.path,
                route: SettingsRoute.self
            ) { route in

                switch route {

                case .settings:
                    SettingsView()
                }
            }
    }
}
