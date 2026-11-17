import SwiftUI

struct HistoryRowView: View {

    let record: RunRecord

    @AppStorage("distanceUnit") private var distanceUnitRaw: String = DistanceUnit.kilometers.rawValue
    private var unit: DistanceUnit { DistanceUnit(rawValue: distanceUnitRaw) ?? .kilometers }

    var body: some View {
        HStack(spacing: 16) {
            // Map thumbnail
            MapSnapshotView(route: record.routeCoordinates)
                .frame(width: 72, height: 72)
                .clipShape(RoundedRectangle(cornerRadius: 12))

            // Details
            VStack(alignment: .leading, spacing: 4) {
                Text(record.date.formatted(date: .abbreviated, time: .shortened))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Text(distanceText)
                    .font(.custom("JetBrains Mono", size: 20).weight(.bold))
                    .foregroundStyle(Color.theme.primary)

                HStack(spacing: 12) {
                    Label(record.metrics.formattedDuration, systemImage: "clock")
                    Label(record.metrics.formattedPace + " " + unit.paceLabel, systemImage: "speedometer")
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .foregroundStyle(Color.secondary)
                .font(.caption)
        }
        .padding(.vertical, 8)
    }

    private var distanceText: String {
        let value = unit.convert(meters: record.metrics.distance)
        return value.formatted(.number.precision(.fractionLength(2))) + " " + unit.abbreviation
    }
}
