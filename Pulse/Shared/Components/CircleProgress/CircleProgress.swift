//
//  Untitled.swift
//  Pulse
//
//  Created by Phạm Cao Thắng on 12/7/26.
//

import SwiftUI

struct CircleProgressView: View {
    let progress: Double       // 0...1
    let current: Double        // 21
    let target: Double         // 30

    var body: some View {
        ZStack {
            Circle()
                .stroke(
                    Color.theme.surface,
                    lineWidth: 14
                )

            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    Color.theme.primary,
                    style: StrokeStyle(
                        lineWidth: 14,
                        lineCap: .round
                    )
                )
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut, value: progress)

            VStack(spacing: 6) {

                Text(progress.percentageString())
                    .font(.largeTitle)
                    .bold()
                    .foregroundStyle(Color.white)

                Text("Today's Goal")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Text("\(current.formatted()) / \(target.formatted()) km")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Color.theme.primary)
            }
        }
        .frame(width: 180, height: 180)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Daily goal progress: \(current.formatted()) of \(target.formatted()) km, \(progress.percentageString())")
    }
}

#Preview {
    CircleProgressView(
        progress: 0.7,
        current: 21,
        target: 30
    )
}
