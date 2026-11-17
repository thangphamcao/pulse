import CoreLocation
import MapKit
import QuartzCore
import SwiftUI

extension CLLocationDirection {
    var normalizedDegrees: CLLocationDirection {
        let remainder = fmod(self, 360)
        return remainder < 0 ? remainder + 360 : remainder
    }
}

@MainActor
@Observable
final class LocationManager: NSObject {

    /// The user's current GPS location.
    private(set) var userLocation: CLLocation?

    /// The raw compass heading provided by Core Location.
    private(set) var userHeading: CLHeading?

    /// The current location authorization status.
    private(set) var authorizationStatus: CLAuthorizationStatus = .notDetermined

    /// The final heading selected for navigation.
    /// Uses GPS course when the user is moving and compass heading otherwise.
    private(set) var navigationHeading: CLLocationDirection?

    /// Receives every accepted GPS fix, including batched fixes delivered
    /// while the app is in the background. A run session uses this instead
    /// of observing `userLocation`, because SwiftUI views don't update in
    /// the background and `userLocation` only keeps the latest fix.
    @ObservationIgnored
    var onLocationsUpdate: (([CLLocation]) -> Void)?

    private let manager = CLLocationManager()

    /// The compass heading after smoothing to reduce sensor jitter.
    private var smoothedCompassHeading: CLLocationDirection?

    /// Indicates whether GPS course is currently being used as the navigation heading source.
    private var isFollowingCourse = false

    override init() {
        super.init()

        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBestForNavigation
        manager.distanceFilter = kCLDistanceFilterNone
        manager.activityType = .fitness
        manager.pausesLocationUpdatesAutomatically = false

        manager.headingOrientation = .portrait

        authorizationStatus = manager.authorizationStatus
    }

    /// When In Use is enough: with the `location` background mode, updates
    /// started in the foreground keep running after the screen locks.
    func requestPermission() {
        manager.requestWhenInUseAuthorization()
    }

    func startNavigationUpdates() {
        manager.startUpdatingLocation()

        if CLLocationManager.headingAvailable() {
            manager.startUpdatingHeading()
        }
    }

    func stopNavigationUpdates() {
        manager.stopUpdatingLocation()
        manager.stopUpdatingHeading()
        setBackgroundTracking(false)
    }

    /// Keeps GPS running while the app is in the background, showing the
    /// system location indicator. Enable only for an active run to save battery.
    func setBackgroundTracking(_ isEnabled: Bool) {
        manager.allowsBackgroundLocationUpdates = isEnabled
        manager.showsBackgroundLocationIndicator = isEnabled
    }

    /// Selects the best navigation heading source between GPS course and compass heading.
    private func resolveNavigationHeading(for location: CLLocation) {
        let hasValidCourse = location.course >= 0 && location.courseAccuracy >= 0

        if !hasValidCourse {
            isFollowingCourse = false
        } else if location.speed >= NavigationConstants.courseMinSpeed {
            isFollowingCourse = true
        } else if location.speed < NavigationConstants.compassMaxSpeed {
            isFollowingCourse = false
        }

        if isFollowingCourse, hasValidCourse {
            navigationHeading = location.course.normalizedDegrees
        } else if let compass = smoothedCompassHeading {
            navigationHeading = compass
        }
    }
}

// MARK: - CLLocationManagerDelegate

extension LocationManager: CLLocationManagerDelegate {

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorizationStatus = manager.authorizationStatus

        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            startNavigationUpdates()

        case .restricted, .denied:
            stopNavigationUpdates()
            userLocation = nil
            userHeading = nil
            navigationHeading = nil

        case .notDetermined:
            break

        @unknown default:
            break
        }
    }

    /// Handles new GPS location updates from Core Location.
    func locationManager(
        _ manager: CLLocationManager,
        didUpdateLocations locations: [CLLocation]
    ) {
        let validLocations = locations.filter {
            $0.horizontalAccuracy >= 0
                && $0.horizontalAccuracy <= NavigationConstants.maxHorizontalAccuracy
        }

        // Forward the whole batch: fixes delivered late in the background
        // are still part of the run, so no age check here.
        if !validLocations.isEmpty {
            onLocationsUpdate?(validLocations)
        }

        // Only a fresh fix should move the user dot and camera.
        guard let location = validLocations.last,
              -location.timestamp.timeIntervalSinceNow <= NavigationConstants.maxLocationAge
        else {
            return
        }

        // Updates the navigation heading based on the current movement state.
        resolveNavigationHeading(for: location)

        // Publishes the validated location.
        userLocation = location
    }

    /// Handles new compass heading updates from Core Location.
    func locationManager(
        _ manager: CLLocationManager,
        didUpdateHeading newHeading: CLHeading
    ) {
        guard newHeading.headingAccuracy >= 0 else {
            return
        }

        userHeading = newHeading

        // Prefers true heading and falls back to magnetic heading when unavailable.
        let rawHeading = newHeading.trueHeading >= 0
            ? newHeading.trueHeading
            : newHeading.magneticHeading

        guard rawHeading >= 0 else {
            return
        }

        // Smooths the compass heading to reduce sudden heading changes.
        if let current = smoothedCompassHeading {
            smoothedCompassHeading = blendDegrees(
                from: current,
                to: rawHeading,
                factor: NavigationConstants.compassSmoothing
            )
        } else {
            smoothedCompassHeading = rawHeading.normalizedDegrees
        }

        // Uses the smoothed compass heading only when GPS course is not being used.
        guard !isFollowingCourse, let smoothed = smoothedCompassHeading else {
            return
        }

        navigationHeading = smoothed
    }

    // Handles location errors reported by Core Location.
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        guard (error as? CLError)?.code != .locationUnknown else {
            return
        }

        print("⚠️ Location error: \(error.localizedDescription)")
    }
}
