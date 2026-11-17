//
//  View.swift
//  Pulse
//
//  Created by Phạm Cao Thắng on 10/7/26.
//

import SwiftUI

extension View {
    
    func navigation<Route: Hashable, Destination: View>(
        path: Binding<NavigationPath>,
        route: Route.Type,
        @ViewBuilder destination: @escaping (Route) -> Destination
    ) -> some View {
        
        NavigationStack(path: path) {
            self
                .navigationDestination(for: route, destination: destination)
        }
    }
    
    func hideKeyboard() {
        UIApplication.shared.sendAction(
            #selector(UIResponder.resignFirstResponder),
            to: nil,
            from: nil,
            for: nil
        )
    }
}

