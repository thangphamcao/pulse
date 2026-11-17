import Foundation
import CoreLocation

@MainActor
@Observable
final class AppState {
    var flow: AppFlow = .auth

    /// Checks if location permission is already granted and skips onboarding.
    func resolveInitialFlow(authorizationStatus: CLAuthorizationStatus) {
        switch authorizationStatus {
        case .authorizedAlways, .authorizedWhenInUse:
            flow = .main
        default:
            flow = .auth
        }
    }
}
