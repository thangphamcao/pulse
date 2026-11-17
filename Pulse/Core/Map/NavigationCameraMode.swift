import Foundation

enum NavigationCameraMode: Equatable {

    /// The default camera.
    case idle

    /// MapKit controls the camera through `.userLocation`.
    case systemFollow

    /// The navigation camera driver controls the camera every frame.
    /// The camera uses the configured distance and pitch.
    case focus
}
