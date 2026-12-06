import SwiftUI

struct GPSSignalIndicator: View {

    let accuracy: Double?

    private var signalStrength: Int {
        guard let accuracy, accuracy >= 0 else { return 0 }
        switch accuracy {
        case 0..<5: return 5
        case 5..<10: return 4
        case 10..<20: return 3
        case 20..<50: return 2
        default: return 1
        }
    }

    private var signalColor: Color {
        switch signalStrength {
        case 4...5: Color.theme.primary
        case 3: .yellow
        case 1...2: .orange
        default: .red
        }
    }

    var body: some View {
        HStack(spacing: 3) {
            Image(systemName: "location.fill")
                .font(.system(size: 10))
                .foregroundStyle(signalColor)

            HStack(spacing: 2) {
                ForEach(1...5, id: \.self) { level in
                    RoundedRectangle(cornerRadius: 1)
                        .fill(level <= signalStrength ? signalColor : Color.primary.opacity(0.2))
                        .frame(width: 3, height: CGFloat(level) * 3)
                }
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(
            Capsule()
                .fill(.ultraThinMaterial)
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("GPS signal \(signalLabel)")
    }

    private var signalLabel: String {
        switch signalStrength {
        case 5: "excellent"
        case 4: "good"
        case 3: "fair"
        case 1...2: "weak"
        default: "no signal"
        }
    }
}
