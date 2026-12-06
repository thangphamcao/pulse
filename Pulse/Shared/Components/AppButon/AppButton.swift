//
//  Card.swift
//  Pulse
//
//  Created by Phạm Cao Thắng on 12/7/26.
//

import Foundation
import SwiftUI


struct AppButton: View {

    let title: String
    let leftIcon: String?
    let rightIcon: String?
    let onPress: () -> Void

    init(
        title: String,
        leftIcon: String? = nil,
        rightIcon: String? = nil,
        onPress: @escaping () -> Void
    ) {
        self.title = title
        self.leftIcon = leftIcon
        self.rightIcon = rightIcon
        self.onPress = onPress
    }

    var body: some View {
        Button(action: onPress) {
            ZStack {
                HStack(spacing: 8) {
                    if let leftIcon {
                        Image(systemName: leftIcon)
                    }
                    
                    Text(title)
                        .font(.body.weight(.semibold))
                }
                .foregroundStyle(Color.theme.onPrimary)
                
                HStack {
                    Spacer()
                    
                    if let rightIcon {
                        Image(systemName: rightIcon)
                            .foregroundStyle(Color.theme.onPrimary)
                    }
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.theme.primary)
            )
        }
        .frame(maxWidth: .infinity)
        .buttonStyle(.plain)
    }
}

#Preview {
    AppButton(
        title: "Start New Run",
        leftIcon: "play.circle.fill",
        rightIcon: "chevron.right"
    ) {
        print("Tapped")
    }
}
