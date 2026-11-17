import Foundation
import SwiftData

extension Notification.Name {
    static let runDataDidChange = Notification.Name("runDataDidChange")
}

@MainActor
@Observable
final class RunRepository {

    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    private func notifyDataChanged() {
        NotificationCenter.default.post(name: .runDataDidChange, object: nil)
    }

    // MARK: - Create

    func save(_ record: RunRecord) {
        let sdRecord = SDRunRecord(from: record)
        modelContext.insert(sdRecord)
        try? modelContext.save()
        notifyDataChanged()
    }

    // MARK: - Read

    func fetchAll() -> [RunRecord] {
        let descriptor = FetchDescriptor<SDRunRecord>(
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )

        let results = (try? modelContext.fetch(descriptor)) ?? []
        return results.map { $0.toRunRecord() }
    }

    func fetchRecent(limit: Int = 5) -> [RunRecord] {
        var descriptor = FetchDescriptor<SDRunRecord>(
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        descriptor.fetchLimit = limit

        let results = (try? modelContext.fetch(descriptor)) ?? []
        return results.map { $0.toRunRecord() }
    }

    func fetch(id: UUID) -> RunRecord? {
        let descriptor = FetchDescriptor<SDRunRecord>(
            predicate: #Predicate { $0.id == id }
        )

        let result = try? modelContext.fetch(descriptor).first
        return result?.toRunRecord()
    }

    // MARK: - Delete

    func delete(id: UUID) {
        let descriptor = FetchDescriptor<SDRunRecord>(
            predicate: #Predicate { $0.id == id }
        )

        guard let record = try? modelContext.fetch(descriptor).first else {
            return
        }

        modelContext.delete(record)
        try? modelContext.save()
        notifyDataChanged()
    }

    func deleteAll() {
        let descriptor = FetchDescriptor<SDRunRecord>()
        guard let records = try? modelContext.fetch(descriptor) else { return }
        for record in records {
            modelContext.delete(record)
        }
        try? modelContext.save()
        notifyDataChanged()
    }

    // MARK: - Aggregation

    func totalDistance() -> Double {
        fetchAll().reduce(0) { $0 + $1.metrics.distance }
    }

    func totalRuns() -> Int {
        let descriptor = FetchDescriptor<SDRunRecord>()
        return (try? modelContext.fetchCount(descriptor)) ?? 0
    }

    func runsThisWeek() -> [RunRecord] {
        let calendar = Calendar.current
        let startOfWeek = calendar.dateInterval(of: .weekOfYear, for: .now)?.start ?? .now

        let descriptor = FetchDescriptor<SDRunRecord>(
            predicate: #Predicate { $0.date >= startOfWeek },
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )

        let results = (try? modelContext.fetch(descriptor)) ?? []
        return results.map { $0.toRunRecord() }
    }
}
