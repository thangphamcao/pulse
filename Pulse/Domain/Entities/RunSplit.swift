import Foundation

struct RunSplit: Identifiable, Equatable {
    let id: Int
    let kilometer: Int
    let pace: TimeInterval
    let cumulativeDistance: Double
    let cumulativeTime: TimeInterval
}
