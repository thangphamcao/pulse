//
//  MapManager.swift
//  Pulse
//
//  Created by Phạm Cao Thắng on 15/7/26.
//

import SwiftUI
import MapKit

enum MapCameraMode {
    case detail
    case direction
    case search
    
    var distance: CLLocationDistance {
        switch self {
        case .detail:
            4000
        case .direction:
            1000
        case .search:
            30000
        }
    }
    
    var latitudeOffset: CLLocationDegrees {
        switch self {
        case .detail:
            0.0028
        case .direction:
            0.0007
        case .search:
            0
        }
    }
}

struct RouteOptions {
    var transportType: MKDirectionsTransportType = .automobile
    var requestsAlternateRoutes = false
    var tollPreference: MKDirections.RoutePreference = .any
    var highwayPreference: MKDirections.RoutePreference = .avoid
    
    var departureDate: Date?
    var arrivalDate: Date?
}

enum MapManager {
    static func searchPlace(_ searchText: String, region: MKCoordinateRegion? = nil) async throws -> [MKMapItem] {
        
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !query.isEmpty else {
            return []
        }
        
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = query
        request.resultTypes = .pointOfInterest
        
        if let region {
            request.region = region
        }
        
        let response = try await MKLocalSearch(request: request).start()
        
        return response.mapItems
    }
    
    static func fetchRoute(from source: MKMapItem,
                           to destination: MKMapItem,
                           transportType: MKDirectionsTransportType = .walking,
                           departureDate: Date? = nil,
                           arrivalDate: Date? = nil,
                           requestsAlternateRoutes: Bool = false,
                           tollPreference: MKDirections.RoutePreference = .avoid,
                           highwayPreference: MKDirections.RoutePreference = .avoid) async throws -> MKRoute? {
        let request = MKDirections.Request()
        
        request.source = source
        request.destination = destination
        request.transportType = transportType
        request.requestsAlternateRoutes = requestsAlternateRoutes
        request.tollPreference = tollPreference
        request.highwayPreference = highwayPreference
        request.arrivalDate = arrivalDate
        request.departureDate = departureDate
        
        do {
            let response = try await MKDirections(request: request).calculate()
            
            guard let route = response.routes.first else {
                print("No route found")
                return nil
            }
            
            return route
            
        } catch {
            print("Failed to calculate route:", error)
        }
        
        return nil
    }
    
    static func cameraPosition(
        for place: MKMapItem,
        mode: MapCameraMode = .detail
    ) -> MapCameraPosition {
        let coordinate = place.location.coordinate
        
        let offsetCoordinate = CLLocationCoordinate2D(
            latitude: coordinate.latitude - mode.latitudeOffset,
            longitude: coordinate.longitude
        )
        
        return .camera(
            MapCamera(
                centerCoordinate: offsetCoordinate,
                distance: mode.distance,
            )
        )
    }
    
    static func cameraPosition(
        for items: [MKMapItem],
        paddingFactor: Double = 0.35
    ) -> MapCameraPosition {
        guard !items.isEmpty else {
            return .automatic
        }
        
        if items.count == 1, let first = items.first {
            return cameraPosition(for: first, mode: .search)
        }
        
        var totalRect = MKMapRect.null
        for item in items {
            let point = MKMapPoint(item.location.coordinate)
            let itemRect = MKMapRect(x: point.x, y: point.y, width: 0.1, height: 0.1)
            totalRect = totalRect.union(itemRect)
        }
        
        let paddedRect = totalRect.insetBy(
            dx: -totalRect.size.width * paddingFactor,
            dy: -totalRect.size.height * paddingFactor
        )
        
        return .rect(paddedRect)
    }
    
    static func cameraPosition(
        for route: MKRoute,
        pitch: CGFloat = 0,
        paddingFactor: Double = 0.25
    ) -> MapCameraPosition {
        let routeRect = route.polyline.boundingMapRect
        
        let paddedRect = routeRect.insetBy(
            dx: -routeRect.size.width * paddingFactor,
            dy: -routeRect.size.height * paddingFactor
        )
        
        guard pitch > 0 else {
            return .rect(paddedRect)
        }
        
        return .camera(routeOverviewCamera(for: route, in: paddedRect, pitch: pitch))
    }
    
    /// Builds a tilted camera that keeps the whole route in view,
    /// rotated so the route runs from the bottom of the screen to the top.
    private static func routeOverviewCamera(
        for route: MKRoute,
        in rect: MKMapRect,
        pitch: CGFloat
    ) -> MapCamera {
        let center = MKMapPoint(x: rect.midX, y: rect.midY).coordinate
        let metersPerPoint = MKMetersPerMapPointAtLatitude(center.latitude)
        let spanMeters = max(rect.size.width, rect.size.height) * metersPerPoint
        
        let points = route.polyline.points()
        let pointCount = route.polyline.pointCount
        let heading: CLLocationDirection = pointCount > 1
            ? bearing(from: points[0].coordinate, to: points[pointCount - 1].coordinate)
            : 0
        
        // A tilted camera sees less of the far side, so pull back further
        // and cap the pitch so the end of the route stays readable.
        return MapCamera(
            centerCoordinate: center,
            distance: max(spanMeters * 1.8, 300),
            heading: heading,
            pitch: min(pitch, 55)
        )
    }
    
    /// Initial bearing in degrees from one coordinate to another.
    private static func bearing(
        from start: CLLocationCoordinate2D,
        to end: CLLocationCoordinate2D
    ) -> CLLocationDirection {
        let lat1 = start.latitude * .pi / 180
        let lat2 = end.latitude * .pi / 180
        let deltaLon = (end.longitude - start.longitude) * .pi / 180
        
        let y = sin(deltaLon) * cos(lat2)
        let x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(deltaLon)
        return (atan2(y, x) * 180 / .pi + 360).truncatingRemainder(dividingBy: 360)
    }
    
    static func focusUserLocation() -> MapCameraPosition {
        return .userLocation(fallback: .automatic)
    }
    
    static func focusUserLocation(
        _ coordinate: CLLocationCoordinate2D,
        distance: CLLocationDistance = 1000
    ) -> MapCameraPosition {
        .camera(
            MapCamera(
                centerCoordinate: coordinate,
                distance: distance,
                heading: 0,
                pitch: 0
            )
        )
    }
    
    static func navigationCamera(
        coordinate: CLLocationCoordinate2D,
        heading: CLLocationDirection,
        distance: CLLocationDistance = 1000
    ) -> MapCameraPosition {
        .camera(
            MapCamera(
                centerCoordinate: coordinate,
                distance: distance,
                heading: heading,
                pitch: 45
            )
        )
    }
}
