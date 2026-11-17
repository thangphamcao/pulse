import Foundation

enum HistoryRoute: Hashable {
    case history
    case historyDetail(id: UUID)
}
