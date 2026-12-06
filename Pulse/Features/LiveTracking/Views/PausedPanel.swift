import SwiftUI

/// Bottom sheet shown while paused: frozen metrics with stop and resume.
struct PausedPanel: View {

    let runSession: RunSession
    let onResume: () -> Void
    let onStop: () -> Void

    @AppStorage("distanceUnit") private var distanceUnitRaw: String = DistanceUnit.kilometers.rawValue
    private var unit: DistanceUnit { DistanceUnit(rawValue: distanceUnitRaw) ?? .kilometers }

    var body: some View {
        let metrics = runSession.currentMetrics

        RunBottomSheet {
            VStack(alignment: .leading, spacing: 16) {
                Label("Paused", systemImage: "pause.circle.fill")
                    .font(.custom("JetBrains Mono", size: 12, relativeTo: .caption).weight(.bold))
                    .textCase(.uppercase)
                    .foregroundStyle(.red)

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
                }

                HStack(spacing: 16) {
                    RunControlButton(variant: .stop, action: onStop)
                    RunControlButton(variant: .resume, action: onResume)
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
        PausedPanel(
            runSession: RunSession(locationManager: LocationManager()),
            onResume: {},
            onStop: {}
        )
    }
    .background(Color.gray.opacity(0.4))
    .preferredColorScheme(.dark)
}
