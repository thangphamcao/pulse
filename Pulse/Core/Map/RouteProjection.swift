import MapKit

/// The closest point on a route polyline to a location.
struct RouteProjection {

    /// The projection lies on the segment from `points[segmentIndex]` to `points[segmentIndex + 1]`.
    let segmentIndex: Int

    /// Closest point on the route.
    let point: MKMapPoint

    /// Meters from the location to the route.
    let distance: CLLocationDistance

    /// Projects `location` onto each segment, not just each vertex, so long
    /// straight segments with distant vertices are measured correctly.
    /// Searching from `startSegment` keeps progress moving forward along the route.
    static func project(
        _ location: MKMapPoint,
        onto points: [MKMapPoint],
        fromSegment startSegment: Int = 0
    ) -> RouteProjection? {
        guard points.count > 1 else {
            return points.first.map {
                RouteProjection(segmentIndex: 0, point: $0, distance: location.distance(to: $0))
            }
        }

        var best: RouteProjection?
        let firstSegment = min(max(startSegment, 0), points.count - 2)

        for index in firstSegment..<(points.count - 1) {
            let start = points[index]
            let end = points[index + 1]
            let dx = end.x - start.x
            let dy = end.y - start.y
            let lengthSquared = dx * dx + dy * dy

            // Fraction along the segment of the perpendicular foot, clamped to the segment
            let fraction = lengthSquared > 0
                ? min(max(((location.x - start.x) * dx + (location.y - start.y) * dy) / lengthSquared, 0), 1)
                : 0
            let foot = MKMapPoint(x: start.x + fraction * dx, y: start.y + fraction * dy)
            let distance = location.distance(to: foot)

            if distance < best?.distance ?? .greatestFiniteMagnitude {
                best = RouteProjection(segmentIndex: index, point: foot, distance: distance)
            }
        }

        return best
    }
}

extension MKPolyline {
    /// The polyline's vertices as an array.
    var mapPoints: [MKMapPoint] {
        Array(UnsafeBufferPointer(start: points(), count: pointCount))
    }
}
