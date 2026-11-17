import SwiftUI

struct HistoryView: View {
    @Environment(AppRouter.self) private var router
    @Environment(RunRepository.self) private var repository

    @State private var runs: [RunRecord] = []

    var body: some View {
        Group {
            if runs.isEmpty {
                ContentUnavailableView(
                    "No Runs Yet",
                    systemImage: "figure.run",
                    description: Text("Your completed runs will appear here.")
                )
            } else {
                runList
            }
        }
        .navigationTitle("History")
        .task {
            runs = repository.fetchAll()
        }
        .onReceive(NotificationCenter.default.publisher(for: .runDataDidChange)) { _ in
            runs = repository.fetchAll()
        }
    }

    private var runList: some View {
        List {
            ForEach(runs) { run in
                Button {
                    router.history.navigate(screen: .historyDetail(id: run.id))
                } label: {
                    HistoryRowView(record: run)
                }
                .listRowBackground(Color.theme.card)
            }
            .onDelete { indexSet in
                for index in indexSet {
                    repository.delete(id: runs[index].id)
                }
                runs = repository.fetchAll()
            }
        }
        .listStyle(.plain)
    }
}
