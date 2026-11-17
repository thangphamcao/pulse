import Foundation
import MapKit

enum MapMode: String, CaseIterable, Equatable {
    case flat2D
    case realistic3D

    var label: String {
        switch self {
        case .flat2D: "2D"
        case .realistic3D: "3D"
        }
    }

    /// Camera distance from ground in meters
    var cameraDistance: CLLocationDistance {
        switch self {
        case .flat2D: 1200
        case .realistic3D: 150
        }
    }

    /// Camera pitch in degrees (0 = top-down, 90 = horizon)
    var cameraPitch: CGFloat {
        switch self {
        case .flat2D: 0
        case .realistic3D: 70
        }
    }
}
