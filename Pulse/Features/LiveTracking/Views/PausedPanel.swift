import SwiftUI

struct PausedPanel: View {

    let metrics: RunMetrics
    let onResume: () -> Void
    let onStop: () -> Void

    @AppStorage("distanceUnit") private var distanceUnitRaw: String = DistanceUnit.kilometers.rawValue
    private var unit: DistanceUnit { DistanceUnit(rawValue: distanceUnitRaw) ?? .kilometers }

    var body: some View {
        VStack(spacing: 20) {
            // Frozen metrics
            HStack {
                VStack(spacing: 4) {
                    Text(distanceValue)
                        .font(.custom("JetBrains Mono", size: 36).weight(.bold))
                        .foregroundStyle(Color.theme.primary)
                    Text(unit.abbreviation)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                VStack(spacing: 4) {
                    Text(metrics.formattedDuration)
                        .font(.custom("JetBrains Mono", size: 36).weight(.bold))
                        .foregroundStyle(.white)
                    Text("Duration")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }

            // Paused indicator
            HStack(spacing: 8) {
                Circle()
                    .fill(.red)
                    .frame(width: 8, height: 8)
                Text("PAUSED")
                    .font(.custom("JetBrains Mono", size: 12).weight(.bold))
                    .foregroundStyle(.red)
            }

            // Controls
            HStack(spacing: 16) {
                RunControlButton(variant: .stop, action: onStop)

                RunControlButton(variant: .resume, action: onResume)
            }
        }
        .padding(20)
        .background(
            .ultraThinMaterial,
            in: RoundedRectangle(cornerRadius: 24)
        )
    }

    private var distanceValue: String {
        unit.convert(meters: metrics.distance)
            .formatted(.number.precision(.fractionLength(2)))
    }
}
