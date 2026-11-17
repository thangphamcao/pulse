import Foundation

@MainActor
@Observable
final class RunTimer {

    private(set) var elapsed: TimeInterval = 0
    private var timerTask: Task<Void, Never>?
    private var startDate: Date?
    private var accumulatedBeforePause: TimeInterval = 0

    var isRunning: Bool { timerTask != nil }

    func start() {
        guard timerTask == nil else { return }
        startDate = .now
        timerTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(100))
                guard !Task.isCancelled, let self, let start = self.startDate else { break }
                self.elapsed = self.accumulatedBeforePause + Date.now.timeIntervalSince(start)
            }
        }
    }

    func pause() {
        timerTask?.cancel()
        timerTask = nil
        accumulatedBeforePause = elapsed
        startDate = nil
    }

    func resume() {
        start()
    }

    func reset() {
        timerTask?.cancel()
        timerTask = nil
        elapsed = 0
        accumulatedBeforePause = 0
        startDate = nil
    }
}
