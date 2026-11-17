import CoreLocation
import SwiftUI

@MainActor
@Observable
final class RunSession {

    // MARK: - State

    private(set) var state: RunState = .idle
    private(set) var recordedTrack: [CLLocation] = []
    private(set) var currentMetrics = RunMetrics()
    private(set) var splits: [RunSplit] = []

    /// Smoothed coordinate array for polyline rendering.
    /// Updated less frequently than raw GPS to avoid jitter.
    private(set) var smoothedRoute: [CLLocationCoordinate2D] = []

    let timer = RunTimer()

    // MARK: - Dependencies

    private let locationManager: LocationManager
    private let weightKg: Double

    // MARK: - Internal tracking

    private var countdownTask: Task<Void, Never>?
    private var lastSplitDistance: Double = 0
    private var lastSplitTime: TimeInterval = 0
    private var splitIndex: Int = 0

    /// Minimum meters between consecutive polyline points to reduce jitter.
    private let minPointDistance: CLLocationDistance = 1.5
    /// Maximum accepted horizontal accuracy for polyline rendering.
    private let maxPolylineAccuracy: CLLocationAccuracy = 20.0

    init(locationManager: LocationManager, weightKg: Double = 70) {
        self.locationManager = locationManager
        self.weightKg = weightKg
    }

    // MARK: - Run lifecycle

    func startCountdown() {
        guard state == .idle else { return }
        state = .countdown(remaining: 3)

        countdownTask = Task { [weak self] in
            for i in stride(from: 3, through: 1, by: -1) {
                guard !Task.isCancelled else { return }
                self?.state = .countdown(remaining: i)
                try? await Task.sleep(for: .seconds(1))
            }
            guard !Task.isCancelled else { return }
            self?.startRun()
        }
    }

    func startRun() {
        state = .running
        recordedTrack = []
        smoothedRoute = []
        splits = []
        lastSplitDistance = 0
        lastSplitTime = 0
        splitIndex = 0
        currentMetrics = RunMetrics()
        timer.reset()
        timer.start()
        locationManager.startNavigationUpdates()
    }

    func pause() {
        guard state == .running else { return }
        state = .paused
        timer.pause()
    }

    func resume() {
        guard state == .paused else { return }
        state = .running
        timer.resume()
    }

    func stop() -> RunRecord {
        timer.pause()
        state = .finished
        RunSessionBackup.clear()

        let record = RunRecord(
            metrics: currentMetrics,
            routeCoordinates: recordedTrack.map(\.coordinate),
            splits: splits
        )

        return record
    }

    func cancel() {
        countdownTask?.cancel()
        timer.reset()
        recordedTrack = []
        smoothedRoute = []
        splits = []
        currentMetrics = RunMetrics()
        state = .idle
        RunSessionBackup.clear()
    }

    // MARK: - GPS update

    func addLocation(_ location: CLLocation) {
        guard state == .running else { return }

        recordedTrack.append(location)
        updateMetrics()
        checkSplit()
        appendToSmoothedRoute(location)
        saveBackupIfNeeded()
    }

    /// Saves a backup every ~10 GPS updates to reduce write frequency.
    private var backupCounter = 0

    private func saveBackupIfNeeded() {
        backupCounter += 1
        guard backupCounter % 10 == 0 else { return }

        let backup = RunSessionBackup(
            startDate: Date.now.addingTimeInterval(-timer.elapsed),
            elapsedTime: timer.elapsed,
            distance: currentMetrics.distance,
            routeLatitudes: smoothedRoute.map(\.latitude),
            routeLongitudes: smoothedRoute.map(\.longitude),
            splitCount: splits.count,
            weightKg: weightKg
        )
        RunSessionBackup.save(backup)
    }

    /// Only appends to the polyline when the point is accurate enough
    /// and far enough from the previous point to avoid visual jitter.
    private func appendToSmoothedRoute(_ location: CLLocation) {
        guard location.horizontalAccuracy <= maxPolylineAccuracy,
              location.horizontalAccuracy >= 0
        else { return }

        if let last = smoothedRoute.last {
            let lastLocation = CLLocation(latitude: last.latitude, longitude: last.longitude)
            let delta = location.distance(from: lastLocation)
            guard delta >= minPointDistance else { return }
        }

        smoothedRoute.append(location.coordinate)
    }

    // MARK: - Metrics calculation

    private func updateMetrics() {
        let distance = DistanceCalculator.totalDistance(of: recordedTrack)
        let duration = timer.elapsed
        let elevationGain = DistanceCalculator.elevationGain(of: recordedTrack)

        var pace: TimeInterval = 0
        if distance > 0 {
            // pace = seconds per km
            pace = (duration / distance) * 1000
        }

        var speed: Double = 0
        if duration > 0 {
            // speed = km/h
            speed = (distance / 1000) / (duration / 3600)
        }

        let calories = DistanceCalculator.estimateCalories(
            distanceMeters: distance,
            weightKg: weightKg
        )

        currentMetrics = RunMetrics(
            distance: distance,
            duration: duration,
            pace: pace,
            speed: speed,
            elevationGain: elevationGain,
            calories: calories
        )
    }

    private func checkSplit() {
        let distanceKm = currentMetrics.distance / 1000
        let nextSplitKm = Double(splitIndex + 1)

        guard distanceKm >= nextSplitKm else { return }

        let splitPace: TimeInterval
        let splitDistance = currentMetrics.distance - lastSplitDistance
        let splitTime = currentMetrics.duration - lastSplitTime

        if splitDistance > 0 {
            splitPace = (splitTime / splitDistance) * 1000
        } else {
            splitPace = 0
        }

        let split = RunSplit(
            id: splitIndex,
            kilometer: splitIndex + 1,
            pace: splitPace,
            cumulativeDistance: currentMetrics.distance,
            cumulativeTime: currentMetrics.duration
        )

        splits.append(split)
        lastSplitDistance = currentMetrics.distance
        lastSplitTime = currentMetrics.duration
        splitIndex += 1
    }
}
