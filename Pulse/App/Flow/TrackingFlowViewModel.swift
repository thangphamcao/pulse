//
//  TrackingFlowViewModel.swift
//  Pulse
//
//  Created by Phạm Cao Thắng on 25/7/26.
//

import SwiftUI
import MapKit

@MainActor
@Observable
final class TrackingFlowViewModel {

    // MARK: - Map State

    var mapState = MapViewState()
    var mapMode: MapMode = .flat2D

    // MARK: - Run Session

    let runSession: RunSession

    // MARK: - Search State

    let destinationSearch: SearchManager<DestinationSearchService>

    // MARK: - Completed run (for summary)

    var completedRecord: RunRecord?

    // MARK: - Rerouting

    var lastRerouteTime: TimeInterval = 0
    var isRerouting = false

    init(locationManager: LocationManager, defaultMapMode: MapMode = .flat2D, weightKg: Double = 70) {

        self.mapMode = defaultMapMode
        self.runSession = RunSession(locationManager: locationManager, weightKg: weightKg)

        let search = SearchManager(
            service: DestinationSearchService()
        )

        self.destinationSearch = search

        search.onResultsUpdated = { [weak self] results in
            self?.mapState.markers = results
        }
    }
}

extension TrackingFlowViewModel {
    func updateDestinationSearch(_ text: String) {
        destinationSearch.updateText(text)
    }
}

// MARK: - Run Lifecycle
extension TrackingFlowViewModel {

    func beginRun() {
        runSession.startCountdown()
    }

    func pauseRun() {
        runSession.pause()
    }

    func resumeRun() {
        runSession.resume()
    }

    func stopRun() {
        let record = runSession.stop()
        completedRecord = record
    }

    func discardRun() {
        runSession.cancel()
        completedRecord = nil
    }
}

// MARK: Place action
extension TrackingFlowViewModel {

    func selectDestination(_ place: MKMapItem) {
        
        mapState.markers = []

        mapState.destination = place
    }

    func clearDestination() {
        mapState.destination = nil
    }

}

// MARK: Direction
extension TrackingFlowViewModel {

    func fetchDirection(from source: MKMapItem) async {

        guard let destination = mapState.destination else {
            return
        }

        mapState.route = try? await MapManager.fetchRoute(
            from: source,
            to: destination
        )
    }

    func fetchDirection(
        from source: MKMapItem,
        to destination: MKMapItem
    ) async {

        mapState.destination = destination

        mapState.route = try? await MapManager.fetchRoute(
            from: source,
            to: destination
        )
    }
}

// MARK: - Route Rerouting
extension TrackingFlowViewModel {

    /// Threshold in meters — if user is farther than this from the route, recalculate.
    private static let rerouteThreshold: CLLocationDistance = 50

    /// Minimum seconds between reroute attempts to avoid API spam.
    private static let rerouteCooldown: TimeInterval = 15

    /// Checks if the user has deviated from the planned route and recalculates if needed.
    func checkAndRerouteIfNeeded(userLocation: CLLocation) async {
        guard runSession.state == .running,
              let route = mapState.route,
              mapState.destination != nil
        else { return }

        let distance = distanceFromRoute(userLocation: userLocation, route: route)

        guard distance > Self.rerouteThreshold else { return }

        // Cooldown check
        let now = Date.now.timeIntervalSinceReferenceDate
        guard now - lastRerouteTime >= Self.rerouteCooldown else { return }
        lastRerouteTime = now

        // Recalculate from current position
        isRerouting = true
        let currentItem = MKMapItem(location: userLocation, address: nil)
        await fetchDirection(from: currentItem)
        isRerouting = false
    }

    /// Computes the minimum distance from the user's location to the route polyline.
    private func distanceFromRoute(userLocation: CLLocation, route: MKRoute) -> CLLocationDistance {
        let polyline = route.polyline
        let pointCount = polyline.pointCount
        guard pointCount > 0 else { return .greatestFiniteMagnitude }

        let points = polyline.points()
        var minDistance: CLLocationDistance = .greatestFiniteMagnitude

        for i in 0..<pointCount {
            let coord = points[i].coordinate
            let pointLocation = CLLocation(latitude: coord.latitude, longitude: coord.longitude)
            let dist = userLocation.distance(from: pointLocation)
            if dist < minDistance {
                minDistance = dist
            }
        }

        return minDistance
    }
}
