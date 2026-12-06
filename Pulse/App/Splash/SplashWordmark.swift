import SwiftUI

/// The "Pulse" name on the splash. Letters rise in one after another, then a
/// lime band sweeps across the word on every heartbeat, like a signal on a
/// heart monitor. With Reduce Motion, the word simply fades in.
struct SplashWordmark: View {

    let isRevealed: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let letters = Array("Pulse")

    var body: some View {
        word
            .overlay {
                if !reduceMotion {
                    sweep.mask { word }
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Pulse")
    }

    private var word: some View {
        HStack(spacing: 0) {
            ForEach(letters.enumerated(), id: \.offset) { index, letter in
                Text(String(letter))
                    .opacity(isRevealed ? 1 : 0)
                    .offset(y: isRevealed || reduceMotion ? 0 : 14)
                    .blur(radius: isRevealed || reduceMotion ? 0 : 6)
                    .animation(
                        reduceMotion
                            ? .easeOut(duration: 0.3)
                            : .spring(duration: 0.5, bounce: 0.35).delay(0.15 + Double(index) * 0.07),
                        value: isRevealed
                    )
            }
        }
        .font(.system(.largeTitle, design: .rounded, weight: .heavy))
        .foregroundStyle(.white)
    }

    /// A narrow lime band whose position runs from before the first letter to
    /// past the last one, then rests until the next beat.
    private var sweep: some View {
        Rectangle()
            .keyframeAnimator(initialValue: -0.3, repeating: true) { band, position in
                band.foregroundStyle(
                    LinearGradient(
                        stops: [
                            .init(color: .clear, location: clamped(position - 0.18)),
                            .init(color: Color.theme.primary, location: clamped(position)),
                            .init(color: .clear, location: clamped(position + 0.18))
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
            } keyframes: { _ in
                LinearKeyframe(1.3, duration: 0.7)
                MoveKeyframe(-0.3)
                LinearKeyframe(-0.3, duration: PulsingLogo.beatPeriod - 0.7)
            }
    }

    private func clamped(_ location: Double) -> Double {
        min(max(location, 0), 1)
    }
}

#Preview {
    SplashWordmark(isRevealed: true)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.theme.background)
}
