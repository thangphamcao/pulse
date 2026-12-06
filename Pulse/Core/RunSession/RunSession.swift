import CoreLocation
import SwiftUI

@MainActor
@Observable
final class RunSession {

    // MARK: - State

    private(set) var state: RunState = .idle
    private(set) var recordedTrack: [CLLocation] = []
    private(set) var splits: [RunSplit] = []

    /// Thinned run coordinates (≥ 1.5 m apart), saved in the crash backup.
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

    /// Running totals, updated per accepted fix instead of re-walking the track.
    private var totalDistance: CLLocationDistance = 0
    private var totalElevationGain: CLLocationDistance = 0

    /// Last accepted fix of the current segment. Cleared on pause so the
    /// distance covered while paused is never added.
    private var lastAcceptedLocation: CLLocation?

    /// Minimum meters between consecutive polyline points to reduce jitter.
    private let minPointDistance: CLLocationDistance = 1.5
    /// Fixes less accurate than this are ignored for distance and the polyline.
    private let maxAcceptedAccuracy: CLLocationAccuracy = 20.0
    /// Implied speed above this (180 km/h) is a GPS jump. Generous on purpose:
    /// the Simulator's Freeway Drive moves at ~30 m/s and must still record.
    private let maxPlausibleSpeed: CLLocationSpeed = 50
    /// After this many jumps in a row the position is real (for example after
    /// a long GPS outage), so the next fix starts a new segment instead.
    private let maxConsecutiveJumps = 3
    private var consecutiveJumps = 0

    init(locationManager: LocationManager, weightKg: Double = 70) {
        self.locationManager = locationManager
        self.weightKg = weightKg

        // Receive fixes directly so tracking keeps working in the background
        locationManager.onLocationsUpdate = { [weak self] locations in
            for location in locations {
                self?.addLocation(location)
            }
        }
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
        totalDistance = 0
        totalElevationGain = 0
        lastAcceptedLocation = nil
        consecutiveJumps = 0
        timer.reset()
        timer.start()
        locationManager.startNavigationUpdates()
        locationManager.setBackgroundTracking(true)
    }

    func pause() {
        guard state == .running else { return }
        state = .paused
        timer.pause()
        // Start a new segment on resume
        lastAcceptedLocation = nil
        consecutiveJumps = 0
    }

    func resume() {
        guard state == .paused else { return }
        state = .running
        timer.resume()
    }

    func stop() -> RunRecord {
        timer.pause()
        state = .finished
        locationManager.setBackgroundTracking(false)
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
        totalDistance = 0
        totalElevationGain = 0
        lastAcceptedLocation = nil
        consecutiveJumps = 0
        state = .idle
        locationManager.setBackgroundTracking(false)
        RunSessionBackup.clear()
    }

    // MARK: - GPS update

    private func addLocation(_ location: CLLocation) {
        guard state == .running, acceptFix(location) else { return }

        // Only add distance within a segment; the first fix after start or
        // resume just anchors the new segment.
        if let previous = lastAcceptedLocation {
            totalDistance += location.distance(from: previous)

            let climb = location.altitude - previous.altitude
            if climb > 0, location.verticalAccuracy >= 0 {
                totalElevationGain += climb
            }
        }
        lastAcceptedLocation = location

        recordedTrack.append(location)
        checkSplit()
        appendToSmoothedRoute(location)
        saveBackupIfNeeded()
    }

    /// Rejects inaccurate fixes, out-of-order fixes, and GPS jumps that
    /// imply an impossible speed. Repeated jumps re-anchor the segment so
    /// recording can never get stuck rejecting every fix.
    private func acceptFix(_ location: CLLocation) -> Bool {
        guard location.horizontalAccuracy >= 0,
              location.horizontalAccuracy <= maxAcceptedAccuracy
        else { return false }

        guard let previous = lastAcceptedLocation else { return true }

        let elapsed = location.timestamp.timeIntervalSince(previous.timestamp)
        guard elapsed > 0 else { return false }

        guard location.distance(from: previous) / elapsed > maxPlausibleSpeed else {
            consecutiveJumps = 0
            return true
        }

        consecutiveJumps += 1
        guard consecutiveJumps >= maxConsecutiveJumps else { return false }

        // Start a new segment here without counting the jump itself
        consecutiveJumps = 0
        lastAcceptedLocation = nil
        return true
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

    /// Only appends to the polyline when the point is far enough from the
    /// previous point to avoid visual jitter. Accuracy is checked in `acceptFix`.
    private func appendToSmoothedRoute(_ location: CLLocation) {
        if let last = smoothedRoute.last {
            let lastLocation = CLLocation(latitude: last.latitude, longitude: last.longitude)
            let delta = location.distance(from: lastLocation)
            guard delta >= minPointDistance else { return }
        }

        smoothedRoute.append(location.coordinate)
    }

    // MARK: - Metrics calculation

    /// Live metrics. Duration comes from the timer, so time and pace keep
    /// updating between GPS fixes, not only when a fix is accepted.
    var currentMetrics: RunMetrics {
        let distance = totalDistance
        let duration = timer.elapsed
        let elevationGain = totalElevationGain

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

        return RunMetrics(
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
