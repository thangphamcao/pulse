import SwiftUI

/// Bottom sheet shown while running: three glanceable metrics and pause,
/// with speed, calories and elevation one swipe up. Pause hides while the
/// details are open, so the metrics get the full width.
struct RunningMetricsPanel: View {

    /// Read here rather than in the parent, so only this sheet re-renders
    /// as the timer ticks, not the whole map screen.
    let runSession: RunSession
    let onPause: () -> Void

    @State private var showsDetails: Bool

    @AppStorage("distanceUnit") private var distanceUnitRaw: String = DistanceUnit.kilometers.rawValue
    private var unit: DistanceUnit { DistanceUnit(rawValue: distanceUnitRaw) ?? .kilometers }

    init(runSession: RunSession, onPause: @escaping () -> Void, showsDetails: Bool = false) {
        self.runSession = runSession
        self.onPause = onPause
        _showsDetails = State(initialValue: showsDetails)
    }

    var body: some View {
        let metrics = runSession.currentMetrics

        RunBottomSheet(isExpanded: $showsDetails) {
            HStack(spacing: 16) {
                RunMetricView(
                    label: "Distance",
                    value: distanceValue(metrics),
                    unit: unit.abbreviation,
                    style: .sheet,
                    isAccent: true
                )
                RunMetricView(
                    label: "Time",
                    value: metrics.formattedDuration,
                    unit: "",
                    style: .sheet
                )
                RunMetricView(
                    label: "Pace",
                    value: metrics.formattedPace,
                    unit: unit.paceLabel,
                    style: .sheet
                )

                if !showsDetails {
                    RunControlButton(variant: .pause, action: onPause)
                        .transition(.scale.combined(with: .opacity))
                }
            }
        } details: {
            VStack(spacing: 12) {
                Divider()
                    .overlay(Color.primary.opacity(0.1))

                HStack(spacing: 16) {
                    RunMetricView(
                        label: "Speed",
                        value: metrics.speed.formatted(.number.precision(.fractionLength(1))),
                        unit: "km/h",
                        style: .sheet
                    )
                    RunMetricView(
                        label: "Calories",
                        value: "\(metrics.calories)",
                        unit: "kcal",
                        style: .sheet
                    )
                    RunMetricView(
                        label: "Elevation",
                        value: metrics.elevationGain.formatted(.number.precision(.fractionLength(0))),
                        unit: "m",
                        style: .sheet
                    )
                }
            }
        }
    }

    private func distanceValue(_ metrics: RunMetrics) -> String {
        unit.convert(meters: metrics.distance)
            .formatted(.number.precision(.fractionLength(2)))
    }
}

#Preview {
    VStack {
        Spacer()
        RunningMetricsPanel(
            runSession: RunSession(locationManager: LocationManager()),
            onPause: {},
            showsDetails: true
        )
    }
    .background(Color.gray.opacity(0.4))
    .preferredColorScheme(.dark)
}
