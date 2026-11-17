import SwiftUI

struct RunMetricView: View {

    enum Style {
        case hero
        case card
        case compact
    }

    let label: String
    let value: String
    let unit: String
    let style: Style

    var body: some View {
        Group {
            switch style {
            case .hero:
                heroView
            case .card:
                cardView
            case .compact:
                compactView
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(label): \(value) \(unit)")
    }

    private var heroView: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.custom("JetBrains Mono", size: 48).weight(.bold))
                .foregroundStyle(Color.theme.primary)
            Text(label)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    private var cardView: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(.custom("Lexend", size: 12))
                .foregroundStyle(.secondary)
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(value)
                    .font(.custom("JetBrains Mono", size: 20).weight(.semibold))
                    .foregroundStyle(.white)
                Text(unit)
                    .font(.custom("JetBrains Mono", size: 12))
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.theme.card)
        )
    }

    private var compactView: some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.custom("JetBrains Mono", size: 16).weight(.semibold))
                .foregroundStyle(.white)
            Text(label)
                .font(.custom("Lexend", size: 10))
                .foregroundStyle(.secondary)
        }
    }
}
