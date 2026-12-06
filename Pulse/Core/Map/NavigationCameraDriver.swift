import CoreLocation
import MapKit
import QuartzCore
import SwiftUI

private extension CLLocationCoordinate2D {
    func offset(
        distance: CLLocationDistance,
        bearing: CLLocationDirection
    ) -> CLLocationCoordinate2D {
        let earthRadius: CLLocationDistance = 6_371_000
        let angularDistance = distance / earthRadius
        let bearingRadians = bearing * .pi / 180
        let latitudeRadians = latitude * .pi / 180
        let longitudeRadians = longitude * .pi / 180

        let targetLatitude = asin(
            sin(latitudeRadians) * cos(angularDistance)
                + cos(latitudeRadians) * sin(angularDistance) * cos(bearingRadians)
        )
        let targetLongitude = longitudeRadians + atan2(
            sin(bearingRadians) * sin(angularDistance) * cos(latitudeRadians),
            cos(angularDistance) - sin(latitudeRadians) * sin(targetLatitude)
        )

        return CLLocationCoordinate2D(
            latitude: targetLatitude * 180 / .pi,
            longitude: targetLongitude * 180 / .pi
        )
    }
}

@MainActor
@Observable
final class NavigationCameraDriver: NSObject {

    var position: MapCameraPosition {
        get { storedPosition }
        set {
            storedPosition = newValue

            guard newValue.followsUserLocation, mode != .systemFollow else {
                return
            }

            prepareSystemFollow()
        }
    }

    private var storedPosition: MapCameraPosition = .userLocation(fallback: .automatic)

    private(set) var mode: NavigationCameraMode = .idle

    private var isHandingOffToSystem = false

    private var activeFocusTimeConstant: TimeInterval = NavigationConstants.focusTimeConstant

    private let locationManager: LocationManager

    private var renderedCoordinate: CLLocationCoordinate2D?
    private var renderedHeading: CLLocationDirection = 0

    private var renderedDistance: CLLocationDistance = NavigationConstants.systemFollowDistance
    private var renderedPitch: CGFloat = NavigationConstants.systemFollowPitch

    private var targetDistance: CLLocationDistance = NavigationConstants.systemFollowDistance
    private var targetPitch: CGFloat = NavigationConstants.systemFollowPitch

    /// Where the user should sit on screen, as a fraction of the map height
    /// from the bottom. Eased like distance and pitch, so switching between
    /// centered and running positions glides instead of jumping.
    var userScreenPosition: Double = NavigationConstants.centeredUserScreenPosition
    private var renderedScreenPosition: Double = NavigationConstants.centeredUserScreenPosition

    private var displayLink: CADisplayLink?
    private var lastFrameTimestamp: CFTimeInterval = 0

    init(locationManager: LocationManager) {
        self.locationManager = locationManager
        super.init()
    }

    func start() {
        guard displayLink == nil else {
            return
        }

        let link = CADisplayLink(target: self, selector: #selector(step))
        link.preferredFrameRateRange = CAFrameRateRange(
            minimum: NavigationConstants.cameraFrameRate.minimum,
            maximum: NavigationConstants.cameraFrameRate.maximum,
            preferred: NavigationConstants.cameraFrameRate.maximum
        )
        link.add(to: .main, forMode: .common)
        displayLink = link
    }
    
    func stop() {
        displayLink?.invalidate()
        displayLink = nil
        lastFrameTimestamp = 0
        resetCamera()
    }
    
    func resetCamera() {
        renderedCoordinate = nil
        renderedHeading = 0
        renderedDistance = NavigationConstants.systemFollowDistance
        renderedPitch = NavigationConstants.systemFollowPitch
        targetDistance = NavigationConstants.systemFollowDistance
        targetPitch = NavigationConstants.systemFollowPitch
                
        if isHandingOffToSystem {
            withAnimation(.smooth(duration: NavigationConstants.handoffAnimationDuration)) {
                storedPosition = .userLocation(fallback: .automatic)
            }
        } else {
            storedPosition = .userLocation(fallback: .automatic)
        }
        
        isHandingOffToSystem = false
        mode = .idle
    }
    
    private func focus(
        distance: CLLocationDistance,
        pitch: CGFloat,
        isHandingOffToSystem: Bool,
        timeConstant: CGFloat
    ) {
        targetDistance = max(distance, 1)
        targetPitch = min(
            max(pitch, NavigationConstants.pitchRange.lowerBound),
            NavigationConstants.pitchRange.upperBound
        )
        self.isHandingOffToSystem = isHandingOffToSystem
        activeFocusTimeConstant = timeConstant
        mode = .focus
    }

    func focusOnUser() {
        focusOnUser(
            distance: NavigationConstants.systemFollowDistance,
            pitch: NavigationConstants.systemFollowPitch
        )
    }

    func focusOnUser(
        distance: CLLocationDistance,
        pitch: CGFloat
    ) {
        focus(
            distance: distance,
            pitch: pitch,
            isHandingOffToSystem: false,
            timeConstant: NavigationConstants.focusTimeConstant
        )
    }
    
    func focusOnDestination(
        on place: MKMapItem,
        mode: MapCameraMode = .detail
    ) {
        releaseCameraControl()
        withAnimation(.smooth) {
            storedPosition = MapManager.cameraPosition(for: place, mode: mode)
        }
    }
    
    func fitAllItems(_ items: [MKMapItem]) {
        releaseCameraControl()
        withAnimation(.smooth) {
            storedPosition = MapManager.cameraPosition(for: items)
        }
    }

    /// Frames the whole route. A non-zero pitch produces a tilted 3D overview.
    func fitRoute(_ route: MKRoute, pitch: CGFloat = 0) {
        releaseCameraControl()
        withAnimation(.smooth) {
            storedPosition = MapManager.cameraPosition(for: route, pitch: pitch)
        }
    }

    /// Stops the display link from overwriting a static camera position.
    private func releaseCameraControl() {
        isHandingOffToSystem = false
        mode = .idle
    }
    
    private func prepareSystemFollow() {
        focus(
            distance: NavigationConstants.systemFollowDistance,
            pitch: NavigationConstants.systemFollowPitch,
            isHandingOffToSystem: true,
            timeConstant: NavigationConstants.handoffTimeConstant
        )
    }

    func yieldToUserGesture() {
        isHandingOffToSystem = false
        mode = .idle
    }

    func syncWithUserCamera(_ camera: MapCamera) {
        guard mode != .focus else {
            return
        }

        renderedDistance = camera.distance
        renderedPitch = camera.pitch
        renderedHeading = camera.heading

        switch mode {
        case .idle:
            renderedCoordinate = removingLookAhead(from: camera)
        case .systemFollow:
            renderedCoordinate = camera.centerCoordinate
        case .focus:
            break
        }
    }

    @objc private func step(_ link: CADisplayLink) {
       
        let frameDelta = lastFrameTimestamp > 0 ? link.timestamp - lastFrameTimestamp : 0
        lastFrameTimestamp = link.timestamp
    
        guard let fix = locationManager.userLocation else {
            return
        }
        
        if mode == .idle {
            return
        }

        let targetCoordinate = deadReckonedCoordinate(from: fix)
        let targetHeading = locationManager.navigationHeading

        if let current = renderedCoordinate, frameDelta > 0 {
            let factor = lowPassFactor(
                delta: frameDelta,
                timeConstant: NavigationConstants.positionTimeConstant
            )
            renderedCoordinate = CLLocationCoordinate2D(
                latitude: current.latitude
                    + (targetCoordinate.latitude - current.latitude) * factor,
                longitude: current.longitude
                    + (targetCoordinate.longitude - current.longitude) * factor
            )

            if let targetHeading {
                renderedHeading = blendDegrees(
                    from: renderedHeading,
                    to: targetHeading,
                    factor: lowPassFactor(
                        delta: frameDelta,
                        timeConstant: NavigationConstants.headingTimeConstant
                    )
                )
            }

            let focusFactor = lowPassFactor(
                delta: frameDelta,
                timeConstant: activeFocusTimeConstant
            )
            renderedDistance += (targetDistance - renderedDistance) * focusFactor
            renderedPitch += (targetPitch - renderedPitch) * focusFactor
            renderedScreenPosition += (userScreenPosition - renderedScreenPosition) * focusFactor
        } else {
            renderedCoordinate = targetCoordinate
            renderedHeading = targetHeading ?? renderedHeading
            renderedDistance = targetDistance
            renderedPitch = targetPitch
            renderedScreenPosition = userScreenPosition
        }

        guard mode == .focus, let coordinate = renderedCoordinate else {
            return
        }

        if isHandingOffToSystem,
           abs(renderedPitch - targetPitch) <= NavigationConstants.handoffPitchTolerance {
            
            renderedPitch = targetPitch
            renderedDistance = targetDistance
            isHandingOffToSystem = false
            mode = .systemFollow
            
            withAnimation(.smooth(duration: NavigationConstants.handoffAnimationDuration)) {
                storedPosition = .userLocation(followsHeading: false, fallback: .automatic)
            }
            return
        }

        let center = applyingLookAhead(
            to: coordinate,
            distance: renderedDistance,
            pitch: renderedPitch,
            heading: renderedHeading
        )
        
        storedPosition = .camera(
            MapCamera(
                centerCoordinate: center,
                distance: renderedDistance,
                heading: renderedHeading,
                pitch: renderedPitch
            )
        )
    }

    private func deadReckonedCoordinate(from fix: CLLocation) -> CLLocationCoordinate2D {
        let age = -fix.timestamp.timeIntervalSinceNow

        guard age > 0,
              fix.speed >= NavigationConstants.deadReckoningMinSpeed,
              fix.course >= 0,
              fix.courseAccuracy >= 0
        else {
            return fix.coordinate
        }

        let elapsed = min(age, NavigationConstants.deadReckoningMaxLookahead)

        return fix.coordinate.offset(
            distance: fix.speed * elapsed,
            bearing: fix.course
        )
    }
}

extension NavigationCameraDriver {
    /// Moves the camera center ahead of the user so the user appears at
    /// `userScreenPosition` of the map height.
    private func applyingLookAhead(
        to coordinate: CLLocationCoordinate2D,
        distance: CLLocationDistance,
        pitch: CGFloat,
        heading: CLLocationDirection
    ) -> CLLocationCoordinate2D {
        coordinate.offset(
            distance: lookAheadDistance(cameraDistance: distance, pitch: pitch),
            bearing: heading
        )
    }
    
    private func removingLookAhead(
        from camera: MapCamera
    ) -> CLLocationCoordinate2D {
        applyingLookAhead(
            to: camera.centerCoordinate,
            distance: camera.distance,
            pitch: camera.pitch,
            heading: (camera.heading + 180).normalizedDegrees
        )
    }

    /// Ground distance between the screen center and the point shown at
    /// `userScreenPosition`, for a camera looking at the center from
    /// `cameraDistance` meters with the given pitch.
    ///
    /// The target point sits `offsetAngle` below the view's center ray.
    /// Projecting both rays onto the ground from the camera height gives
    /// `height × (tan(pitch) − tan(pitch − offsetAngle))`, which reduces to
    /// `distance × tan(offsetAngle)` for a top-down 2D camera.
    private func lookAheadDistance(
        cameraDistance: CLLocationDistance,
        pitch: CGFloat
    ) -> CLLocationDistance {
        let halfFieldOfView = NavigationConstants.verticalHalfFieldOfView * .pi / 180
        let pitchRadians = Double(pitch) * .pi / 180
        let screenOffset = 1 - 2 * renderedScreenPosition
        let offsetAngle = atan(screenOffset * tan(halfFieldOfView))
        let height = cameraDistance * cos(pitchRadians)

        return height * (tan(pitchRadians) - tan(pitchRadians - offsetAngle))
    }
}
