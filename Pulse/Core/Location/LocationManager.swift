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

    private let manager = CLLocationManager()

    /// Indicates whether the app should support location updates in the background.
    private let allowsBackgroundUpdates: Bool

    /// The compass heading after smoothing to reduce sensor jitter.
    private var smoothedCompassHeading: CLLocationDirection?

    /// Indicates whether GPS course is currently being used as the navigation heading source.
    private var isFollowingCourse = false

    init(allowsBackgroundUpdates: Bool = false) {
        self.allowsBackgroundUpdates = allowsBackgroundUpdates
        super.init()

        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBestForNavigation
        manager.distanceFilter = kCLDistanceFilterNone
        manager.activityType = .fitness
        manager.pausesLocationUpdatesAutomatically = false

        manager.headingOrientation = .portrait

        authorizationStatus = manager.authorizationStatus
    }

    func requestPermission() {
        if allowsBackgroundUpdates {
            manager.requestAlwaysAuthorization()
        } else {
            manager.requestWhenInUseAuthorization()
        }
    }

    func startNavigationUpdates() {
        if allowsBackgroundUpdates {
            manager.allowsBackgroundLocationUpdates = true
        }

        manager.startUpdatingLocation()

        if CLLocationManager.headingAvailable() {
            manager.startUpdatingHeading()
        }
    }

    func stopNavigationUpdates() {
        manager.stopUpdatingLocation()
        manager.stopUpdatingHeading()

        if allowsBackgroundUpdates {
            manager.allowsBackgroundLocationUpdates = false
        }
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
        guard let location = locations.last else {
            return
        }

        // Ignores locations with poor horizontal accuracy or stale timestamps.
        guard location.horizontalAccuracy >= 0,
              location.horizontalAccuracy <= NavigationConstants.maxHorizontalAccuracy,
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
