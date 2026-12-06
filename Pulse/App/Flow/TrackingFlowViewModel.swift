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
    /// Consecutive fixes off the route; one noisy fix shouldn't trigger a reroute.
    @ObservationIgnored private var offRouteFixCount = 0

    // MARK: - Route progress

    /// Part of the planned route still ahead of the user while running.
    private(set) var remainingRoute: [CLLocationCoordinate2D] = []

    /// Vertices of the route being followed, cached per route.
    @ObservationIgnored private var routePoints: [MKMapPoint] = []
    @ObservationIgnored private var trackedRoute: MKRoute?
    @ObservationIgnored private var routeProgressSegment = 0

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
    /// Just above the 20 m accuracy that fixes are accepted at.
    private static let rerouteThreshold: CLLocationDistance = 30

    /// Off-route fixes in a row needed before rerouting (~2 s at 1 Hz GPS).
    private static let offRouteFixesBeforeReroute = 2

    /// Minimum seconds between reroute attempts; MapKit throttles frequent
    /// direction requests.
    private static let rerouteCooldown: TimeInterval = 5

    /// Checks if the user has deviated from the planned route and recalculates if needed.
    func checkAndRerouteIfNeeded(userLocation: CLLocation) async {
        guard runSession.state == .running,
              !isRerouting,
              let route = mapState.route,
              mapState.destination != nil
        else { return }

        // Search the whole route so a U-turn is still measured correctly
        guard let projection = RouteProjection.project(
            MKMapPoint(userLocation.coordinate),
            onto: route.polyline.mapPoints
        ), projection.distance > Self.rerouteThreshold
        else {
            offRouteFixCount = 0
            return
        }

        offRouteFixCount += 1
        guard offRouteFixCount >= Self.offRouteFixesBeforeReroute else { return }

        // Cooldown check
        let now = Date.now.timeIntervalSinceReferenceDate
        guard now - lastRerouteTime >= Self.rerouteCooldown else { return }
        lastRerouteTime = now

        // Recalculate from current position
        offRouteFixCount = 0
        isRerouting = true
        let currentItem = MKMapItem(location: userLocation, address: nil)
        await fetchDirection(from: currentItem)
        isRerouting = false
        updateRemainingRoute(for: userLocation)
    }

    /// Trims the planned route to the part ahead of the user, so nothing is
    /// drawn behind them as they move.
    func updateRemainingRoute(for userLocation: CLLocation) {
        guard runSession.state != .idle, let route = mapState.route else {
            remainingRoute = []
            return
        }

        if route !== trackedRoute {
            trackedRoute = route
            routePoints = route.polyline.mapPoints
            routeProgressSegment = 0
        }

        guard let projection = RouteProjection.project(
            MKMapPoint(userLocation.coordinate),
            onto: routePoints,
            fromSegment: routeProgressSegment
        ) else { return }

        routeProgressSegment = projection.segmentIndex
        let ahead = routePoints[(projection.segmentIndex + 1)...].map(\.coordinate)
        remainingRoute = [projection.point.coordinate] + ahead
    }
}
