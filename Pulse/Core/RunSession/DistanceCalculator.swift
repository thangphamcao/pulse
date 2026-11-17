import CoreLocation

enum DistanceCalculator {

    static func distance(from: CLLocation, to: CLLocation) -> CLLocationDistance {
        from.distance(from: to)
    }

    /// Estimated calories for running based on weight and distance.
    static func estimateCalories(distanceMeters: Double, weightKg: Double) -> Int {
        // ~1 kcal per kg per km is a standard running estimate
        let distanceKm = distanceMeters / 1000
        return Int(distanceKm * weightKg * 1.036)
    }
}
