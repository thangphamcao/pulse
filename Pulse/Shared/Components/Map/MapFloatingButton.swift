//
//  MapFloatingButton.swift
//  Pulse
//
//  Created by Phạm Cao Thắng on 17/7/26.
//

import SwiftUI

struct MapFloatingButtons: View {

    let isFollowing: Bool
    let onLocationTap: () -> Void

    var body: some View {

        Button {
            onLocationTap()
        } label: {

            Image(systemName: isFollowing ? "location.fill" : "location")
                .foregroundStyle(Color.theme.primary)
                .frame(width: 52, height: 52)
                .background(.thinMaterial)
                .clipShape(Circle())
        }
        .padding()
    }
}
