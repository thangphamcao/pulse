//
//  UIApplication.swift
//  Pulse
//
//  Created by Phạm Cao Thắng on 25/7/26.
//

import UIKit

extension UIApplication {
    static func openAppSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else {
            return
        }

        shared.open(url)
    }
}
