import SwiftUI

/// Animated splash shown after the system launch screen while the app loads.
///
/// It opens identical to `UILaunchScreen` in Info.plist (Background color,
/// LaunchLogo centered on the full screen), so the hand-off is invisible.
/// Then the logo rises and starts beating, the name appears, and the status
/// line follows the real startup steps.
struct SplashView: View {

    let step: LaunchStep

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isRevealed = false

    var body: some View {
        ZStack {
            PulsingLogo()
                .offset(y: isRevealed ? -32 : 0)

            // Animates its own letters in when revealed
            SplashWordmark(isRevealed: isRevealed)
                .offset(y: 80)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .overlay(alignment: .bottom) {
            statusLine
                .padding(.bottom, 48)
                .opacity(isRevealed ? 1 : 0)
        }
        .background(Color.theme.background)
        .ignoresSafeArea()
        .task {
            // Hold the frame that matches the system launch screen briefly,
            // so the rise and reveal are seen rather than skipped
            try? await Task.sleep(for: .milliseconds(250))
            withAnimation(reduceMotion ? .easeOut(duration: 0.3) : .spring(duration: 0.6, bounce: 0.25)) {
                isRevealed = true
            }
        }
    }

    private var statusLine: some View {
        HStack(spacing: 8) {
            if step == .ready {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(Color.theme.primary)
                    .transition(.scale.combined(with: .opacity))
            } else {
                ProgressView()
                    .controlSize(.small)
                    .tint(Color.theme.primary)
            }

            Text(step.message)
                .font(.subheadline)
                // Fixed light text: the splash is always dark, whatever the system appearance
                .foregroundStyle(.white.opacity(0.7))
                .contentTransition(.opacity)
        }
        .animation(.easeInOut(duration: 0.25), value: step)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    SplashView(step: .loadingRuns)
}
