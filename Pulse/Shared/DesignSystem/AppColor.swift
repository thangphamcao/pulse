//
//  AppColor.swift
//  Pulse
//
//  Created by Phạm Cao Thắng on 10/7/26.
//

import SwiftUI

extension Color {
    static let theme: ColorTheme = .init()
}

struct ColorTheme {
    /// Brand accent: lime in dark mode, emerald in light mode (lime on light
    /// backgrounds is ~1.2:1 contrast and glares). Put `onPrimary` content on top.
    let primary = Color("Primary")
    /// Content on `primary` fills: black on lime, white on emerald.
    let onPrimary = Color("OnPrimary")
    /// Darker accent for small text: lime in dark mode, deep green in light mode.
    let highlight = Color("Highlight")
    /// Always dark, for the launch screen and splash.
    let launchBackground = Color("LaunchBackground")
    let secondary = Color("Secondary")
    let tertiary = Color("Tertiary")
    let neutral = Color("Neutral")
    let background = Color("Background")
    let surface = Color("Surface")
    let card = Color("Card")
}
