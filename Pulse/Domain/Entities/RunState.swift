import Foundation

enum RunState: Equatable {
    case idle
    case countdown(remaining: Int)
    case running
    case paused
    case finished
}
