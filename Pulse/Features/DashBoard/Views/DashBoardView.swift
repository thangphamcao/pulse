import SwiftUI
import MapKit

struct DashBoardView: View {
    @Environment(AppRouter.self) private var router
    @Environment(RunRepository.self) private var repository

    @AppStorage("dailyGoal") private var dailyGoal: Double = 5.0
    @AppStorage("distanceUnit") private var distanceUnitRaw: String = DistanceUnit.kilometers.rawValue

    @State private var recentRuns: [RunRecord] = []
    @State private var weeklyDistance: Double = 0

    private var unit: DistanceUnit { DistanceUnit(rawValue: distanceUnitRaw) ?? .kilometers }

    var body: some View {
        ZStack {
            Color.theme.background
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 36) {
                    overviewSection
                    recentActivitySection
                }
                .padding(.top, 24)
                .padding(.bottom, 32)
                .padding(.horizontal, 16)
            }
        }
        .navigationTitle("Pulse")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                topBarLeadingItem
            }

            ToolbarItem(placement: .topBarTrailing) {
                topBarTrailingItem
            }
        }
        .task {
            refreshData()
        }
        .onReceive(NotificationCenter.default.publisher(for: .runDataDidChange)) { _ in
            refreshData()
        }
    }

    private func refreshData() {
        recentRuns = repository.fetchRecent(limit: 5)

        let weekRuns = repository.runsThisWeek()
        weeklyDistance = unit.convert(
            meters: weekRuns.reduce(0) { $0 + $1.metrics.distance }
        )
    }
}

extension DashBoardView {

    var topBarLeadingItem: some View {
        Image(systemName: "person.crop.circle.fill")
            .resizable()
            .scaledToFit()
            .foregroundStyle(.secondary)
            .frame(width: 36, height: 36)
            .clipShape(Circle())
            .overlay(
                Circle()
                    .stroke(Color.theme.primary, lineWidth: 1)
            )
    }

    var topBarTrailingItem: some View {
        Button("Settings", systemImage: "gearshape") {
            router.selectedTab = .settings
        }
    }

    var summary: some View {
        VStack {
            HStack {
                CardView(
                    title: "Avg Pace",
                    value: averagePace,
                    icon: "figure.run"
                )
                CardView(
                    title: "Total Runs",
                    value: "\(repository.totalRuns())",
                    icon: "heart.fill"
                )
            }

            HStack {
                CardView(
                    title: "Distance",
                    value: weeklyDistance.formatted(.number.precision(.fractionLength(1))) + " " + unit.abbreviation,
                    icon: "location.fill"
                )

                CardView(
                    title: "Duration",
                    value: totalDuration,
                    icon: "timer"
                )
            }
        }
    }

    var overviewSection: some View {
        VStack(spacing: 24) {
            CircleProgressView(
                progress: todayProgress,
                current: todayDistanceKm,
                target: dailyGoal
            )

            summary

            AppButton(
                title: "Start New Run",
                leftIcon: "play.circle.fill"
            ) {
                router.present(fullScreen: .tracking)
            }
        }
    }

    var recentActivitySection: some View {
        VStack {
            HStack {
                Text("Recent Activity").font(.title3).bold()
                Spacer()
                Button("View All") {
                    router.selectedTab = .history
                }
                .font(.subheadline)
                .foregroundStyle(Color.theme.primary)
            }

            if recentRuns.isEmpty {
                ContentUnavailableView(
                    "No Runs Yet",
                    systemImage: "figure.run",
                    description: Text("Start your first run to see activity here.")
                )
                .frame(height: 200)
            } else {
                ScrollView(.horizontal) {
                    HStack(spacing: 16) {
                        ForEach(recentRuns) { run in
                            MapCard(record: run) {
                                router.selectedTab = .history
                                router.history.navigate(
                                    screen: .historyDetail(id: run.id)
                                )
                            }
                            .containerRelativeFrame(.horizontal) { width, _ in
                                width * 4 / 5
                            }
                        }
                    }
                    .scrollTargetLayout()
                }
                .scrollIndicators(.hidden)
                .scrollTargetBehavior(.viewAligned)
                .frame(height: 300)
            }
        }
    }
}

// MARK: - Computed values
extension DashBoardView {

    private var todayDistanceKm: Double {
        let todayRuns = recentRuns.filter {
            Calendar.current.isDateInToday($0.date)
        }
        return unit.convert(
            meters: todayRuns.reduce(0) { $0 + $1.metrics.distance }
        )
    }

    private var todayProgress: Double {
        guard dailyGoal > 0 else { return 0 }
        return min(todayDistanceKm / dailyGoal, 1.0)
    }

    private var averagePace: String {
        let allRuns = recentRuns.filter { $0.metrics.pace > 0 }
        guard !allRuns.isEmpty else { return "--:--" }
        let avgPace = allRuns.reduce(0.0) { $0 + $1.metrics.pace } / Double(allRuns.count)
        let minutes = Int(avgPace) / 60
        let seconds = Int(avgPace) % 60
        return "\(minutes):\(seconds.formatted(.number.precision(.integerLength(2))))" + " " + unit.paceLabel
    }

    private var totalDuration: String {
        let total = recentRuns.reduce(0.0) { $0 + $1.metrics.duration }
        let hours = Int(total) / 3600
        let minutes = (Int(total) % 3600) / 60
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        }
        return "\(minutes) min"
    }
}

#Preview {
    DashBoardView()
        .environment(AppRouter())
}
