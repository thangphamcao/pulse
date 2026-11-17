import Foundation
import SwiftData

@Model
final class SDRunSplit {
    var splitId: Int
    var kilometer: Int
    var pace: TimeInterval
    var cumulativeDistance: Double
    var cumulativeTime: TimeInterval

    var record: SDRunRecord?

    init(
        splitId: Int = 0,
        kilometer: Int = 0,
        pace: TimeInterval = 0,
        cumulativeDistance: Double = 0,
        cumulativeTime: TimeInterval = 0
    ) {
        self.splitId = splitId
        self.kilometer = kilometer
        self.pace = pace
        self.cumulativeDistance = cumulativeDistance
        self.cumulativeTime = cumulativeTime
    }
}

// MARK: - Conversion
extension SDRunSplit {

    convenience init(from split: RunSplit) {
        self.init(
            splitId: split.id,
            kilometer: split.kilometer,
            pace: split.pace,
            cumulativeDistance: split.cumulativeDistance,
            cumulativeTime: split.cumulativeTime
        )
    }

    func toRunSplit() -> RunSplit {
        RunSplit(
            id: splitId,
            kilometer: kilometer,
            pace: pace,
            cumulativeDistance: cumulativeDistance,
            cumulativeTime: cumulativeTime
        )
    }
}
