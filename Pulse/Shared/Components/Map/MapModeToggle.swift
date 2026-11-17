import SwiftUI

struct MapModeToggle: View {

    @Binding var mode: MapMode

    var body: some View {
        HStack(spacing: 0) {
            ForEach(MapMode.allCases, id: \.self) { option in
                Button(option.label) {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        mode = option
                    }
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(mode == option ? .black : .white)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background {
                    if mode == option {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.theme.primary)
                    }
                }
            }
        }
        .padding(4)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.theme.card)
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Map mode: \(mode.label)")
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment:
                mode = .realistic3D
            case .decrement:
                mode = .flat2D
            @unknown default:
                break
            }
        }
    }
}
