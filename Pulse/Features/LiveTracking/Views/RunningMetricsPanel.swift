import SwiftUI

struct RunningMetricsPanel: View {

    let metrics: RunMetrics
    @Binding var mapMode: MapMode
    let onPause: () -> Void

    @AppStorage("distanceUnit") private var distanceUnitRaw: String = DistanceUnit.kilometers.rawValue
    private var unit: DistanceUnit { DistanceUnit(rawValue: distanceUnitRaw) ?? .kilometers }

    var body: some View {
        VStack(spacing: 16) {
            if mapMode == .flat2D {
                expandedLayout
            } else {
                compactLayout
            }
        }
        .padding(20)
        .background(
            .ultraThinMaterial,
            in: RoundedRectangle(cornerRadius: 24)
        )
    }

    private var expandedLayout: some View {
        VStack(spacing: 20) {
            // Map mode toggle + pause
            HStack {
                MapModeToggle(mode: $mapMode)
                Spacer()
            }

            // Hero metrics row
            HStack {
                RunMetricView(
                    label: "Distance",
                    value: distanceValue,
                    unit: distanceUnitLabel,
                    style: .hero
                )

                RunMetricView(
                    label: "Duration",
                    value: metrics.formattedDuration,
                    unit: "",
                    style: .hero
                )
            }

            // Secondary metrics
            HStack(spacing: 12) {
                RunMetricView(
                    label: "Pace",
                    value: metrics.formattedPace,
                    unit: unit.paceLabel,
                    style: .compact
                )

                Divider()
                    .frame(height: 32)

                RunMetricView(
                    label: "Speed",
                    value: metrics.formattedSpeed,
                    unit: "",
                    style: .compact
                )
            }

            RunControlButton(variant: .pause, action: onPause)
        }
    }

    private var compactLayout: some View {
        VStack(spacing: 12) {
            HStack {
                MapModeToggle(mode: $mapMode)
                Spacer()
                RunControlButton(variant: .pause, action: onPause)
            }

            HStack(spacing: 20) {
                RunMetricView(
                    label: "Distance",
                    value: distanceValue,
                    unit: distanceUnitLabel,
                    style: .compact
                )
                RunMetricView(
                    label: "Duration",
                    value: metrics.formattedDuration,
                    unit: "",
                    style: .compact
                )
                RunMetricView(
                    label: "Pace",
                    value: metrics.formattedPace,
                    unit: unit.paceLabel,
                    style: .compact
                )
            }
        }
    }

    private var distanceValue: String {
        unit.convert(meters: metrics.distance)
            .formatted(.number.precision(.fractionLength(2)))
    }

    private var distanceUnitLabel: String {
        unit.abbreviation
    }
}
