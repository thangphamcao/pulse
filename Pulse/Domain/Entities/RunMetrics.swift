import Foundation

struct RunMetrics: Equatable {
    var distance: Double = 0
    var duration: TimeInterval = 0
    var pace: TimeInterval = 0
    var speed: Double = 0
    var elevationGain: Double = 0
    var calories: Int = 0

    var formattedDuration: String {
        let hours = Int(duration) / 3600
        let minutes = (Int(duration) % 3600) / 60
        let seconds = Int(duration) % 60

        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        }
        return String(format: "%02d:%02d", minutes, seconds)
    }

    var formattedPace: String {
        guard pace > 0, pace.isFinite else { return "--:--" }
        let totalSeconds = Int(pace)
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    var formattedDistance: String {
        if distance < 1000 {
            return distance.formatted(.number.precision(.fractionLength(0))) + " m"
        }
        return (distance / 1000).formatted(.number.precision(.fractionLength(2))) + " km"
    }

    var formattedSpeed: String {
        speed.formatted(.number.precision(.fractionLength(1))) + " km/h"
    }

    var formattedElevation: String {
        elevationGain.formatted(.number.precision(.fractionLength(0))) + " m"
    }

    var formattedCalories: String {
        "\(calories) kcal"
    }
}
