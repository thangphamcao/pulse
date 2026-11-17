import Foundation
import SwiftData
import CoreLocation

@Model
final class SDRunRecord {
    var id: UUID
    var date: Date

    // Metrics
    var distance: Double
    var duration: TimeInterval
    var pace: TimeInterval
    var speed: Double
    var elevationGain: Double
    var calories: Int

    // Route stored as parallel lat/lon arrays
    var routeLatitudes: [Double]
    var routeLongitudes: [Double]

    // Splits
    @Relationship(deleteRule: .cascade)
    var splits: [SDRunSplit]

    init(
        id: UUID = UUID(),
        date: Date = .now,
        distance: Double = 0,
        duration: TimeInterval = 0,
        pace: TimeInterval = 0,
        speed: Double = 0,
        elevationGain: Double = 0,
        calories: Int = 0,
        routeLatitudes: [Double] = [],
        routeLongitudes: [Double] = [],
        splits: [SDRunSplit] = []
    ) {
        self.id = id
        self.date = date
        self.distance = distance
        self.duration = duration
        self.pace = pace
        self.speed = speed
        self.elevationGain = elevationGain
        self.calories = calories
        self.routeLatitudes = routeLatitudes
        self.routeLongitudes = routeLongitudes
        self.splits = splits
    }
}

// MARK: - Conversion
extension SDRunRecord {

    convenience init(from record: RunRecord) {
        self.init(
            id: record.id,
            date: record.date,
            distance: record.metrics.distance,
            duration: record.metrics.duration,
            pace: record.metrics.pace,
            speed: record.metrics.speed,
            elevationGain: record.metrics.elevationGain,
            calories: record.metrics.calories,
            routeLatitudes: record.routeCoordinates.map(\.latitude),
            routeLongitudes: record.routeCoordinates.map(\.longitude),
            splits: record.splits.map { SDRunSplit(from: $0) }
        )
    }

    func toRunRecord() -> RunRecord {
        let coordinates = zip(routeLatitudes, routeLongitudes).map {
            CLLocationCoordinate2D(latitude: $0.0, longitude: $0.1)
        }

        let metrics = RunMetrics(
            distance: distance,
            duration: duration,
            pace: pace,
            speed: speed,
            elevationGain: elevationGain,
            calories: calories
        )

        let runSplits = splits
            .sorted { $0.kilometer < $1.kilometer }
            .map { $0.toRunSplit() }

        return RunRecord(
            id: id,
            date: date,
            metrics: metrics,
            routeCoordinates: coordinates,
            splits: runSplits
        )
    }
}
