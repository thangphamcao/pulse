//
//  Double.swift
//  Pulse
//
//  Created by Phạm Cao Thắng on 12/7/26.
//

import Foundation

extension Double {
    func percentageString(decimals: Int = 0) -> String {
        String(format: "%.\(decimals)f%%", self * 100)
    }
}
