//
//  MKPolyline.swift
//  Pulse
//
//  Created by Phạm Cao Thắng on 2/8/26.
//
import MapKit

extension MKPolyline {
    
    var coordinates: [CLLocationCoordinate2D] {
        var coordinates = Array(
            repeating: CLLocationCoordinate2D(),
            count: pointCount
        )
        
        getCoordinates(
            &coordinates,
            range: NSRange(location: 0, length: pointCount)
        )
        
        return coordinates
    }
}


extension MKMapItem {
    func isSameLocation(as other: MKMapItem?) -> Bool {
          guard let other = other else { return false }
          
          let coord1 = self.location.coordinate
          let coord2 = other.location.coordinate
          
          let epsilon = 0.000001
          return abs(coord1.latitude - coord2.latitude) < epsilon &&
                 abs(coord1.longitude - coord2.longitude) < epsilon
      }
}

extension MKMapRect {
    static func bounding(for coordinates: [CLLocationCoordinate2D]) -> MKMapRect? {
        guard !coordinates.isEmpty else { return nil }
        
        var rect = MKMapRect.null
        for coordinate in coordinates {
            let point = MKMapPoint(coordinate)
            let pointRect = MKMapRect(x: point.x, y: point.y, width: 0.1, height: 0.1)
            rect = rect.union(pointRect)
        }
        return rect
    }
    
    func padded(by factor: Double = 0.3) -> MKMapRect {
        return self.insetBy(
            dx: -self.size.width * factor,
            dy: -self.size.height * factor
        )
    }
}
