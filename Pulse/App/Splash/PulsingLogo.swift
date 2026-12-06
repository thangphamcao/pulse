import SwiftUI

/// The launch logo with a heartbeat: a strong "lub-dub" double beat with a
/// lime glow, then a rest, while a GPS-style ring ripples out from the pin
/// head on every beat. Stays still when Reduce Motion is on.
struct PulsingLogo: View {

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Matches the LaunchLogo asset, so it lines up with the system launch screen.
    private let size: CGFloat = 120
    /// The pin head is a circle 3/4 of the image wide, slightly above center.
    private var headDiameter: CGFloat { size * 0.75 }
    private var headOffset: CGFloat { -size * 0.106 }

    /// One heartbeat cycle; the beat, the ripple and the wordmark sweep share it
    /// so they stay in sync.
    static let beatPeriod: TimeInterval = 1.2
    private static let maxRingScale: CGFloat = 2.4

    var body: some View {
        if reduceMotion {
            logo
        } else {
            logo
                .background { pingRing }
                .keyframeAnimator(initialValue: 1.0, repeating: true) { content, scale in
                    content
                        .scaleEffect(scale)
                        // Glow swells with each beat
                        .shadow(color: Color.theme.primary.opacity(max(0, scale - 1) * 3), radius: 24)
                } keyframes: { _ in
                    CubicKeyframe(1.18, duration: 0.14)
                    CubicKeyframe(0.94, duration: 0.14)
                    CubicKeyframe(1.12, duration: 0.14)
                    CubicKeyframe(1.0, duration: 0.22)
                    LinearKeyframe(1.0, duration: Self.beatPeriod - 0.64)
                }
        }
    }

    private var logo: some View {
        Image(.launchLogo)
            .accessibilityLabel("Pulse")
    }

    /// Expands steadily and fades as it grows, then restarts on the next beat.
    private var pingRing: some View {
        Circle()
            .stroke(Color.theme.primary, lineWidth: 3)
            .frame(width: headDiameter, height: headDiameter)
            .keyframeAnimator(initialValue: 1.0, repeating: true) { ring, scale in
                ring
                    .scaleEffect(scale)
                    .opacity(0.9 * (Self.maxRingScale - scale) / (Self.maxRingScale - 1))
            } keyframes: { _ in
                LinearKeyframe(Self.maxRingScale, duration: Self.beatPeriod - 0.05)
                MoveKeyframe(1.0)
                LinearKeyframe(1.0, duration: 0.05)
            }
            .offset(y: headOffset)
            .accessibilityHidden(true)
    }
}

#Preview {
    PulsingLogo()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.theme.background)
}
