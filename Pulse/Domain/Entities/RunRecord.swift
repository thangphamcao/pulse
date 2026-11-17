import Foundation
import CoreLocation

struct RunRecord: Identifiable, Equatable {
    let id: UUID
    let date: Date
    let metrics: RunMetrics
    let routeCoordinates: [CLLocationCoordinate2D]
    let splits: [RunSplit]

    init(
        id: UUID = UUID(),
        date: Date = .now,
        metrics: RunMetrics,
        routeCoordinates: [CLLocationCoordinate2D],
        splits: [RunSplit]
    ) {
        self.id = id
        self.date = date
        self.metrics = metrics
        self.routeCoordinates = routeCoordinates
        self.splits = splits
    }

    static func == (lhs: RunRecord, rhs: RunRecord) -> Bool {
        lhs.id == rhs.id
    }
}
