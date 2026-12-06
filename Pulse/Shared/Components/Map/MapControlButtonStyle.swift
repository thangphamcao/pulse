import SwiftUI

/// Circular glass button used for the floating map controls.
struct MapControlButtonStyle: ButtonStyle {

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.bold))
            .foregroundStyle(.primary)
            .frame(width: 44, height: 44)
            .background(.regularMaterial, in: .circle)
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

extension ButtonStyle where Self == MapControlButtonStyle {
    static var mapControl: MapControlButtonStyle { MapControlButtonStyle() }
}
