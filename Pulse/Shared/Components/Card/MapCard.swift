import SwiftUI
import MapKit

struct MapCard: View {

    let record: RunRecord
    let onTap: () -> Void

    @AppStorage("distanceUnit") private var distanceUnitRaw: String = DistanceUnit.kilometers.rawValue
    private var unit: DistanceUnit { DistanceUnit(rawValue: distanceUnitRaw) ?? .kilometers }

    var body: some View {
        Button(action: onTap) {
            VStack {
                ZStack(alignment: .bottomTrailing) {
                    MapSnapshotView(route: record.routeCoordinates)
                        .clipShape(
                            .rect(
                                topLeadingRadius: 20,
                                topTrailingRadius: 20
                            )
                        )
                        .contentShape(Rectangle())

                    Text(record.date.formatted(date: .abbreviated, time: .omitted))
                        .font(.subheadline)
                        .bold()
                        .foregroundStyle(.primary)
                        .padding(8)
                        .background(
                            RoundedRectangle(cornerRadius: 6)
                                .fill(Color.theme.card.opacity(0.7))
                        )
                        .padding(4)
                }

                descriptionView
            }
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.theme.card)
            )
        }
        .buttonStyle(.plain)
    }

    private var descriptionView: some View {
        VStack(spacing: 12) {
            HStack {
                Text(timeOfDayLabel)
                    .font(.headline)
                    .fontWeight(.regular)
                    .foregroundStyle(.primary)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 16))
                    .foregroundStyle(.secondary)
            }

            HStack {
                VStack(alignment: .leading) {
                    Text("Distance")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text(distanceText)
                        .font(.title3)
                        .foregroundStyle(Color.theme.primary)
                        .bold()
                }
                Spacer()
                VStack(alignment: .trailing) {
                    Text("Time")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text(record.metrics.formattedDuration)
                        .font(.title3)
                        .foregroundStyle(.primary)
                        .bold()
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 16)
    }

    private var distanceText: String {
        let value = unit.convert(meters: record.metrics.distance)
        return value.formatted(.number.precision(.fractionLength(2))) + " " + unit.abbreviation
    }

    private var timeOfDayLabel: String {
        let hour = Calendar.current.component(.hour, from: record.date)
        switch hour {
        case 5..<12: return "Morning Run"
        case 12..<17: return "Afternoon Run"
        case 17..<21: return "Evening Run"
        default: return "Night Run"
        }
    }
}
