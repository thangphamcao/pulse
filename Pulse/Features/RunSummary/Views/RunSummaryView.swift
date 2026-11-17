import SwiftUI
import MapKit

/// Reusable content view for displaying run summary metrics.
/// Used by both the post-run screen (with save/discard actions) and history detail.
struct RunSummaryContent: View {

    let record: RunRecord

    @AppStorage("distanceUnit") private var distanceUnitRaw: String = DistanceUnit.kilometers.rawValue
    private var unit: DistanceUnit { DistanceUnit(rawValue: distanceUnitRaw) ?? .kilometers }

    var body: some View {
        VStack(spacing: 24) {

            // Route map
            MapSnapshotView(route: record.routeCoordinates)
                .frame(height: 200)
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .accessibilityLabel("Run route map")

            // Hero distance
            VStack(spacing: 4) {
                Text(distanceDisplay)
                    .font(.custom("Anybody", size: 48).weight(.heavy))
                    .foregroundStyle(Color.theme.primary)
                Text(unit.rawValue.lowercased())
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Distance: \(distanceDisplay) \(unit.rawValue)")

            // Date
            Text(record.date.formatted(date: .abbreviated, time: .shortened))
                .font(.subheadline)
                .foregroundStyle(.secondary)

            // Metric cards grid
            metricsGrid

            // Splits
            SplitBarChart(splits: record.splits)
        }
        .padding(20)
    }

    private var metricsGrid: some View {
        let columns = [
            GridItem(.flexible(), spacing: 12),
            GridItem(.flexible(), spacing: 12),
            GridItem(.flexible(), spacing: 12)
        ]

        return LazyVGrid(columns: columns, spacing: 12) {
            RunMetricView(
                label: "Duration",
                value: record.metrics.formattedDuration,
                unit: "",
                style: .card
            )
            RunMetricView(
                label: "Avg Pace",
                value: record.metrics.formattedPace,
                unit: unit.paceLabel,
                style: .card
            )
            RunMetricView(
                label: "Speed",
                value: record.metrics.formattedSpeed,
                unit: "",
                style: .card
            )
            RunMetricView(
                label: "Elevation",
                value: record.metrics.formattedElevation,
                unit: "",
                style: .card
            )
            RunMetricView(
                label: "Calories",
                value: record.metrics.formattedCalories,
                unit: "",
                style: .card
            )
            RunMetricView(
                label: "Splits",
                value: "\(record.splits.count)",
                unit: unit.abbreviation,
                style: .card
            )
        }
    }

    private var distanceDisplay: String {
        unit.convert(meters: record.metrics.distance)
            .formatted(.number.precision(.fractionLength(2)))
    }
}

/// Post-run summary screen with save/discard actions.
struct RunSummaryView: View {

    let record: RunRecord
    let onSave: () -> Void
    let onDiscard: () -> Void

    @State private var saveTapCount = 0

    private var shareText: String {
        let distance = record.metrics.formattedDistance
        let duration = record.metrics.formattedDuration
        let pace = record.metrics.formattedPace
        return "I just ran \(distance) in \(duration) with an average pace of \(pace) min/km! 🏃‍♂️ #Pulse"
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                RunSummaryContent(record: record)

                // Actions
                VStack(spacing: 12) {
                    AppButton(title: "Save Run", leftIcon: "checkmark.circle.fill", onPress: save)
                        .sensoryFeedback(.impact(weight: .light), trigger: saveTapCount)

                    ShareLink(
                        item: shareText,
                        subject: Text("My Run"),
                        message: Text("Check out my run on Pulse!")
                    ) {
                        HStack(spacing: 8) {
                            Image(systemName: "square.and.arrow.up")
                            Text("Share")
                                .font(.body.weight(.semibold))
                        }
                        .foregroundStyle(Color.theme.primary)
                        .frame(maxWidth: .infinity)
                        .padding(16)
                    }

                    Button("Discard", role: .destructive) {
                        onDiscard()
                    }
                    .font(.body.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(16)
                }
                .padding(.horizontal, 20)
            }
        }
        .background(Color.theme.background.ignoresSafeArea())
        .navigationTitle("Run Summary")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
    }

    private func save() {
        saveTapCount += 1
        onSave()
    }
}
