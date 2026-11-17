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
    let primary = Color("Primary")
    let secondary = Color("Secondary")
    let tertiary = Color("Tertiary")
    let neutral = Color("Neutral")
    let background = Color("Background")
    let surface = Color("Surface")
    let card = Color("Card")
}
