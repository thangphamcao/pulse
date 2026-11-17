import Foundation
import CoreLocation

/// Lightweight snapshot of an active run, persisted to UserDefaults.
/// Used to restore a run if the app is terminated while tracking.
struct RunSessionBackup: Codable {

    let startDate: Date
    let elapsedTime: TimeInterval
    let distance: Double
    let routeLatitudes: [Double]
    let routeLongitudes: [Double]
    let splitCount: Int
    let weightKg: Double

    private static let key = "activeRunSessionBackup"

    static func save(_ backup: RunSessionBackup) {
        guard let data = try? JSONEncoder().encode(backup) else { return }
        UserDefaults.standard.set(data, forKey: key)
    }

    static func load() -> RunSessionBackup? {
        guard let data = UserDefaults.standard.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(RunSessionBackup.self, from: data)
    }

    static func clear() {
        UserDefaults.standard.removeObject(forKey: key)
    }

    static var exists: Bool {
        UserDefaults.standard.data(forKey: key) != nil
    }
}
