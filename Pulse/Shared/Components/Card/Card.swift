//
//  Card.swift
//  Pulse
//
//  Created by Phạm Cao Thắng on 12/7/26.
//

import Foundation
import SwiftUI

struct CardView: View {
    
    let title: String
    let value: String
    let icon: String
    
    init(
        title: String,
        value: String,
        icon: String,
    ) {
        self.title = title
        self.value = value
        self.icon = icon
    }
    
    var body: some View {
        
        VStack (alignment: .leading, spacing: 8){
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .foregroundStyle(Color.theme.primary)
                Text(title)
                    .font(.headline)
                    .foregroundStyle(.secondary)
            }
            Text(value)
                .font(.subheadline)
                .foregroundStyle(.primary)
                .fontWeight(.semibold)
        }.frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.theme.card)
            )
    }
}

#Preview {
    CardView(
        title: "Start New Run",
        value: "play.circle.fill",
        icon: "play.circle.fill",
    )
}
