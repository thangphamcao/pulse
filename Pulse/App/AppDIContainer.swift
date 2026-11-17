import SwiftUI

@MainActor
final class AppDIContainer {

    lazy var locationManager = LocationManager()

    lazy var cameraDriver = NavigationCameraDriver(
        locationManager: locationManager
    )
}
