import SwiftUI
import MapKit

struct PreRunPanel: View {

    let destination: MKMapItem?
    let route: MKRoute?
    @Binding var mapMode: MapMode
    let onStartRun: () -> Void
    let onSearchDestination: () -> Void

    @AppStorage("distanceUnit") private var distanceUnitRaw: String = DistanceUnit.kilometers.rawValue
    private var unit: DistanceUnit { DistanceUnit(rawValue: distanceUnitRaw) ?? .kilometers }

    var body: some View {
        VStack(spacing: 16) {

            if let route, let destination {
                Button(action: onSearchDestination) {
                    routeInfo(destination: destination, route: route)
                }
                .buttonStyle(.plain)
            } else {
                searchDestinationButton
            }

            HStack {
                MapModeToggle(mode: $mapMode)
                Spacer()
            }

            RunControlButton(variant: .start, action: onStartRun)
        }
        .padding(20)
        .background(
            .ultraThinMaterial,
            in: RoundedRectangle(cornerRadius: 24)
        )
    }

    private var searchDestinationButton: some View {
        Button(action: onSearchDestination) {
            HStack(spacing: 12) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(Color.theme.primary)
                Text("Search destination...")
                    .foregroundStyle(.secondary)
                Spacer()
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.theme.card)
            )
        }
        .buttonStyle(.plain)
    }

    private func routeInfo(destination: MKMapItem, route: MKRoute) -> some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text(destination.name ?? "Destination")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .lineLimit(1)

                Text(formattedRouteDistance(route.distance))
                    .font(.custom("JetBrains Mono", size: 14))
                    .foregroundStyle(Color.theme.primary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text("Est. Time")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text(formattedDuration(route.expectedTravelTime))
                    .font(.custom("JetBrains Mono", size: 14))
                    .foregroundStyle(.white)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.theme.card)
        )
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
