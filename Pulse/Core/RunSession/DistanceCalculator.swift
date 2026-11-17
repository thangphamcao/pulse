import CoreLocation

enum DistanceCalculator {

    static func distance(from: CLLocation, to: CLLocation) -> CLLocationDistance {
        from.distance(from: to)
    }

    static func totalDistance(of track: [CLLocation]) -> CLLocationDistance {
        guard track.count >= 2 else { return 0 }
        var total: CLLocationDistance = 0
        for i in 1..<track.count {
            total += track[i - 1].distance(from: track[i])
        }
        return total
    }

    static func elevationGain(of track: [CLLocation]) -> CLLocationDistance {
        guard track.count >= 2 else { return 0 }
        var gain: CLLocationDistance = 0
        for i in 1..<track.count {
            let delta = track[i].altitude - track[i - 1].altitude
            if delta > 0 {
                gain += delta
            }
        }
        return gain
    }

    /// Estimated calories for running based on weight and distance.
    static func estimateCalories(distanceMeters: Double, weightKg: Double) -> Int {
        // ~1 kcal per kg per km is a standard running estimate
        let distanceKm = distanceMeters / 1000
        return Int(distanceKm * weightKg * 1.036)
    }
}
