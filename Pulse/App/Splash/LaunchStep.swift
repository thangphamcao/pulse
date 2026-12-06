import Foundation

/// Startup work shown on the splash screen, in order.
enum LaunchStep: CaseIterable {
    case gettingReady
    case loadingRuns
    case checkingLocation
    case ready

    var message: LocalizedStringResource {
        switch self {
        case .gettingReady: "Getting ready…"
        case .loadingRuns: "Loading your runs…"
        case .checkingLocation: "Checking location access…"
        case .ready: "Ready to run"
        }
    }
}
