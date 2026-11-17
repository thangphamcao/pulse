//
//  Typography.swift
//  Pulse
//
//  Created by Phạm Cao Thắng on 10/7/26.
//

import SwiftUI

enum AppFont {

    // Display
    static let displayLarge = Font.custom("Anybody", size: 64).weight(.heavy)
    static let displayLargeMobile = Font.custom("Anybody", size: 40).weight(.heavy)

    // Headlines
    static let headline = Font.custom("Anybody", size: 32).weight(.bold)
    static let headlineMobile = Font.custom("Anybody", size: 24).weight(.bold)

    // Body
    static let bodyLarge = Font.custom("Lexend", size: 18)
    static let body = Font.custom("Lexend", size: 16)

    // Labels
    static let label = Font.custom("JetBrains Mono", size: 12).weight(.semibold)
}
