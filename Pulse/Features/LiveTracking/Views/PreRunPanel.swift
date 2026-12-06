import SwiftUI
import MapKit

/// Bottom sheet shown before the run: the chosen route (tap to change) and Start.
/// Without a destination it only shows Start, since the top search bar
/// already offers destination search.
struct PreRunPanel: View {

    let destination: MKMapItem?
    let route: MKRoute?
    let onStartRun: () -> Void
    let onSearchDestination: () -> Void

    @AppStorage("distanceUnit") private var distanceUnitRaw: String = DistanceUnit.kilometers.rawValue
    private var unit: DistanceUnit { DistanceUnit(rawValue: distanceUnitRaw) ?? .kilometers }

    var body: some View {
        RunBottomSheet {
            VStack(spacing: 16) {
                if let destination {
                    Button(action: onSearchDestination) {
                        routeRow(destination: destination)
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint("Choose a different destination")
                }

                RunControlButton(variant: .start, action: onStartRun)
            }
        }
    }

    private func routeRow(destination: MKMapItem) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "flag.fill")
                .foregroundStyle(.red)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 4) {
                Text(destination.name ?? "Destination")
                    .font(.headline)
                    .foregroundStyle(.primary)
                    .lineLimit(1)

                Text(routeSummary)
                    .font(.custom("JetBrains Mono", size: 12, relativeTo: .caption))
                    .foregroundStyle(Color.theme.primary)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)
        }
        .contentShape(.rect)
    }

    /// "2.1 km · 25 min", or a placeholder while the route is calculated.
    private var routeSummary: String {
        guard let route else { return "Calculating route…" }
        return "\(formattedRouteDistance(route.distance)) · \(formattedDuration(route.expectedTravelTime))"
    }

    /// Formats the route distance in the user's preferred unit.
    /// Short metric routes are shown in meters for readability.
    private func formattedRouteDistance(_ meters: Double) -> String {
        let distance = Measurement(value: meters, unit: UnitLength.meters)

        return switch unit {
        case .kilometers where meters < 1000:
            distance.formatted(.measurement(
                width: .abbreviated,
                usage: .asProvided,
                numberFormatStyle: .number.precision(.fractionLength(0))
            ))
        case .kilometers:
            distance.converted(to: .kilometers).formatted(.measurement(
                width: .abbreviated,
                usage: .asProvided,
                numberFormatStyle: .number.precision(.fractionLength(1))
            ))
        case .miles:
            distance.converted(to: .miles).formatted(.measurement(
                width: .abbreviated,
                usage: .asProvided,
                numberFormatStyle: .number.precision(.fractionLength(1))
            ))
        }
    }

    private func formattedDuration(_ seconds: TimeInterval) -> String {
        let minutes = Int(seconds) / 60
        if minutes < 60 {
            return "\(minutes) min"
        }
        let hours = minutes / 60
        let remainingMinutes = minutes % 60
        return "\(hours)h \(remainingMinutes)m"
    }
}
