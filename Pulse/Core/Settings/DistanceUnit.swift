import Foundation

enum DistanceUnit: String, CaseIterable {
    case kilometers = "Kilometers"
    case miles = "Miles"

    var abbreviation: String {
        switch self {
        case .kilometers: "km"
        case .miles: "mi"
        }
    }

    var paceLabel: String {
        switch self {
        case .kilometers: "/km"
        case .miles: "/mi"
        }
    }

    func convert(meters: Double) -> Double {
        switch self {
        case .kilometers: meters / 1000
        case .miles: meters / 1609.344
        }
    }
}


