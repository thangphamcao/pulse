import SwiftUI
import Charts

struct AnalyticsView: View {
    @Environment(AppRouter.self) private var router
    @Environment(RunRepository.self) private var repository

    @State private var selectedPeriod: AnalyticsPeriod = .week
    @State private var allRuns: [RunRecord] = []

    var body: some View {
        ZStack {
            Color.theme.background
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {
                    periodPicker

                    if filteredRuns.isEmpty {
                        ContentUnavailableView(
                            "No Data",
                            systemImage: "chart.bar.xaxis",
                            description: Text("No runs recorded for this period. Start running to see your analytics!")
                        )
                        .frame(maxHeight: .infinity)
                    } else {
                        summaryCards

                        distanceChart

                        paceChart

                        streakSection
                    }
                }
                .padding(16)
            }
        }
        .navigationTitle("Analytics")
        .task {
            allRuns = repository.fetchAll()
        }
        .onReceive(NotificationCenter.default.publisher(for: .runDataDidChange)) { _ in
            allRuns = repository.fetchAll()
        }
    }
}

// MARK: - Period
enum AnalyticsPeriod: String, CaseIterable {
    case week = "Week"
    case month = "Month"
    case year = "Year"
}

// MARK: - Chart data
struct ChartDataPoint: Identifiable {
    let id = UUID()
    let label: String
    let value: Double
}

// MARK: - Subviews
extension AnalyticsView {

    private var periodPicker: some View {
        Picker("Period", selection: $selectedPeriod) {
            ForEach(AnalyticsPeriod.allCases, id: \.self) { period in
                Text(period.rawValue).tag(period)
            }
        }
        .pickerStyle(.segmented)
    }

    private var summaryCards: some View {
        HStack(spacing: 12) {
            analyticCard(
                title: "Total Distance",
                value: totalDistanceText,
                icon: "location.fill"
            )
            analyticCard(
                title: "Total Runs",
                value: "\(filteredRuns.count)",
                icon: "figure.run"
            )
            analyticCard(
                title: "Avg Pace",
                value: averagePaceText,
                icon: "speedometer"
            )
        }
    }

    private func analyticCard(title: String, value: String, icon: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(Color.theme.primary)

            Text(value)
                .font(.custom("JetBrains Mono", size: 16).weight(.bold))
                .foregroundStyle(.primary)

            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.theme.card)
        )
    }

    private var distanceChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Distance")
                .font(.headline)

            Chart(distanceDataPoints) { point in
                BarMark(
                    x: .value("Day", point.label),
                    y: .value("Distance", point.value)
                )
                .foregroundStyle(Color.theme.primary.gradient)
                .cornerRadius(4)
            }
            .chartYAxisLabel("km")
            .frame(height: 200)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.theme.card)
        )
    }

    private var paceChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Pace Trend")
                .font(.headline)

            Chart(paceDataPoints) { point in
                LineMark(
                    x: .value("Day", point.label),
                    y: .value("Pace", point.value)
                )
                .foregroundStyle(Color.theme.primary)
                .interpolationMethod(.catmullRom)

                PointMark(
                    x: .value("Day", point.label),
                    y: .value("Pace", point.value)
                )
                .foregroundStyle(Color.theme.primary)
            }
            .chartYAxisLabel("min/km")
            .frame(height: 200)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.theme.card)
        )
    }

    private var streakSection: some View {
        HStack(spacing: 16) {
            VStack(spacing: 4) {
                Text("\(currentStreak)")
                    .font(.custom("JetBrains Mono", size: 36).weight(.bold))
                    .foregroundStyle(Color.theme.primary)
                Text("Current Streak")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.theme.card)
            )

            VStack(spacing: 4) {
                Text("\(longestStreak)")
                    .font(.custom("JetBrains Mono", size: 36).weight(.bold))
                    .foregroundStyle(.primary)
                Text("Longest Streak")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.theme.card)
            )
        }
    }
}

// MARK: - Data computation
extension AnalyticsView {

    private var filteredRuns: [RunRecord] {
        let calendar = Calendar.current
        let now = Date.now

        switch selectedPeriod {
        case .week:
            let start = calendar.dateInterval(of: .weekOfYear, for: now)?.start ?? now
            return allRuns.filter { $0.date >= start }

        case .month:
            let start = calendar.dateInterval(of: .month, for: now)?.start ?? now
            return allRuns.filter { $0.date >= start }

        case .year:
            let start = calendar.dateInterval(of: .year, for: now)?.start ?? now
            return allRuns.filter { $0.date >= start }
        }
    }

    private var totalDistanceText: String {
        let km = filteredRuns.reduce(0.0) { $0 + $1.metrics.distance } / 1000
        return km.formatted(.number.precision(.fractionLength(1))) + " km"
    }

    private var averagePaceText: String {
        let withPace = filteredRuns.filter { $0.metrics.pace > 0 }
        guard !withPace.isEmpty else { return "--:--" }
        let avg = withPace.reduce(0.0) { $0 + $1.metrics.pace } / Double(withPace.count)
        let minutes = Int(avg) / 60
        let seconds = Int(avg) % 60
        return "\(minutes):\(String(format: "%02d", seconds))"
    }

    private var distanceDataPoints: [ChartDataPoint] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: filteredRuns) { run in
            calendar.startOfDay(for: run.date)
        }

        let sorted = grouped.sorted { $0.key < $1.key }
        return sorted.map { date, runs in
            let km = runs.reduce(0.0) { $0 + $1.metrics.distance } / 1000
            let label = date.formatted(.dateTime.month(.abbreviated).day())
            return ChartDataPoint(label: label, value: km)
        }
    }

    private var paceDataPoints: [ChartDataPoint] {
        let calendar = Calendar.current
        let withPace = filteredRuns.filter { $0.metrics.pace > 0 }
        let grouped = Dictionary(grouping: withPace) { run in
            calendar.startOfDay(for: run.date)
        }

        let sorted = grouped.sorted { $0.key < $1.key }
        return sorted.map { date, runs in
            let avgPace = runs.reduce(0.0) { $0 + $1.metrics.pace } / Double(runs.count)
            let paceMinutes = avgPace / 60
            let label = date.formatted(.dateTime.month(.abbreviated).day())
            return ChartDataPoint(label: label, value: paceMinutes)
        }
    }

    private var currentStreak: Int {
        let calendar = Calendar.current
        let runDates = Set(allRuns.map { calendar.startOfDay(for: $0.date) })
        var streak = 0
        var checkDate = calendar.startOfDay(for: .now)

        while runDates.contains(checkDate) {
            streak += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: checkDate) else {
                break
            }
            checkDate = previous
        }
        return streak
    }

    private var longestStreak: Int {
        let calendar = Calendar.current
        let sortedDates = Set(allRuns.map { calendar.startOfDay(for: $0.date) })
            .sorted()

        guard !sortedDates.isEmpty else { return 0 }

        var longest = 1
        var current = 1

        for i in 1..<sortedDates.count {
            let diff = calendar.dateComponents(
                [.day],
                from: sortedDates[i - 1],
                to: sortedDates[i]
            ).day ?? 0

            if diff == 1 {
                current += 1
                longest = max(longest, current)
            } else {
                current = 1
            }
        }
        return longest
    }
}
