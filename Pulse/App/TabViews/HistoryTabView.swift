//
//  HistoryTabView.swift
//  Pulse
//
//  Created by Phạm Cao Thắng on 18/7/26.
//

import SwiftUI

struct HistoryTabView: View {

    @Environment(AppRouter.self) private var router

    var body: some View {

        @Bindable var router = router

        HistoryView()
            .navigation(
                path: $router.history.path,
                route: HistoryRoute.self
            ) { route in

                switch route {

                case .history:
                    HistoryView()

                case .historyDetail(let id):
                    HistoryDetailView(id: id)
                }
            }
    }
}
