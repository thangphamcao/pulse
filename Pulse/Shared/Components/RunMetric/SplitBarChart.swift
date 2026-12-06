import SwiftUI

struct SplitBarChart: View {

    let splits: [RunSplit]

    private var maxPace: TimeInterval {
        splits.map(\.pace).max() ?? 1
    }

    var body: some View {
        if splits.isEmpty {
            Text("No splits yet")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity)
                .padding()
        } else {
            VStack(alignment: .leading, spacing: 8) {
                Text("Splits")
                    .font(.headline)
                    .foregroundStyle(.primary)

                ForEach(splits) { split in
                    splitRow(split)
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.theme.card)
            )
        }
    }

    private func splitRow(_ split: RunSplit) -> some View {
        HStack(spacing: 12) {
            Text("KM \(split.kilometer)")
                .font(.custom("JetBrains Mono", size: 12))
                .foregroundStyle(.secondary)
                .frame(width: 48, alignment: .leading)

            GeometryReader { proxy in
                let ratio = maxPace > 0 ? split.pace / maxPace : 0
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.theme.primary)
                    .frame(width: max(proxy.size.width * ratio, 20))
            }
            .frame(height: 20)

            Text(formattedPace(split.pace))
                .font(.custom("JetBrains Mono", size: 12))
                .foregroundStyle(.primary)
                .frame(width: 48, alignment: .trailing)
        }
    }

    private func formattedPace(_ pace: TimeInterval) -> String {
        guard pace > 0, pace.isFinite else { return "--:--" }
        let totalSeconds = Int(pace)
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}
