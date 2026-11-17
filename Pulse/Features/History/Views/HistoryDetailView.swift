import SwiftUI

struct HistoryDetailView: View {
    let id: UUID

    @Environment(AppRouter.self) private var router
    @Environment(RunRepository.self) private var repository
    @State private var record: RunRecord?
    @State private var showDeleteConfirmation = false

    var body: some View {
        Group {
            if let record {
                ScrollView {
                    RunSummaryContent(record: record)
                }
                .background(Color.theme.background.ignoresSafeArea())
                .navigationTitle("Run Details")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Menu {
                            ShareLink(
                                item: shareText(for: record),
                                subject: Text("My Run"),
                                message: Text("Check out my run on Pulse!")
                            ) {
                                Label("Share", systemImage: "square.and.arrow.up")
                            }

                            Button(role: .destructive) {
                                showDeleteConfirmation = true
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        } label: {
                            Image(systemName: "ellipsis.circle")
                        }
                    }
                }
                .confirmationDialog(
                    "Delete this run?",
                    isPresented: $showDeleteConfirmation,
                    titleVisibility: .visible
                ) {
                    Button("Delete", role: .destructive) {
                        repository.delete(id: id)
                        router.history.goBack()
                    }
                    Button("Cancel", role: .cancel) { }
                } message: {
                    Text("This action cannot be undone.")
                }
            } else {
                ContentUnavailableView(
                    "Run Not Found",
                    systemImage: "questionmark.circle",
                    description: Text("This run could not be loaded.")
                )
            }
        }
        .task {
            record = repository.fetch(id: id)
        }
    }

    private func shareText(for record: RunRecord) -> String {
        let distance = record.metrics.formattedDistance
        let duration = record.metrics.formattedDuration
        let pace = record.metrics.formattedPace
        return "I just ran \(distance) in \(duration) with an average pace of \(pace) min/km! 🏃‍♂️ #Pulse"
    }
}
