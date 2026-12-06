import SwiftUI

struct RunControlButton: View {

    enum Variant {
        case start
        case pause
        case resume
        case stop
    }

    let variant: Variant
    let action: () -> Void

    /// Diameter of the round pause button, shared so sheet rows can align with it.
    static let pauseSize: CGFloat = 52

    @State private var stopProgress: CGFloat = 0
    @GestureState private var isLongPressing = false

    var body: some View {
        switch variant {
        case .start, .resume:
            primaryButton
        case .pause:
            pauseButton
        case .stop:
            stopButton
        }
    }

    private var primaryButton: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: "play.fill")
                Text(variant == .start ? "Start Run" : "Resume")
                    .font(.body.weight(.semibold))
            }
            .foregroundStyle(Color.theme.onPrimary)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.theme.primary)
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(variant == .start ? "Start Run" : "Resume Run")
    }

    private var pauseButton: some View {
        Button(action: action) {
            Image(systemName: "pause.fill")
                .font(.title2)
                .foregroundStyle(.primary)
                .frame(width: Self.pauseSize, height: Self.pauseSize)
                .background(
                    Circle()
                        .fill(Color.theme.surface)
                )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Pause Run")
    }

    private var stopButton: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .stroke(Color.red.opacity(0.3), lineWidth: 4)

                Circle()
                    .trim(from: 0, to: stopProgress)
                    .stroke(Color.red, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                    .rotationEffect(.degrees(-90))

                Image(systemName: "stop.fill")
                    .font(.title3)
                    .foregroundStyle(.red)
            }
            .frame(width: 56, height: 56)
        }
        .buttonStyle(.plain)
        .simultaneousGesture(
            LongPressGesture(minimumDuration: 2.0)
                .updating($isLongPressing) { value, gestureState, _ in
                    gestureState = value
                }
                .onEnded { _ in
                    action()
                }
        )
        .onChange(of: isLongPressing) { _, pressing in
            if pressing {
                withAnimation(.linear(duration: 2.0)) {
                    stopProgress = 1.0
                }
            } else {
                withAnimation(.easeOut(duration: 0.2)) {
                    stopProgress = 0
                }
            }
        }
        .accessibilityLabel("Stop Run")
        .accessibilityHint("Long press for 2 seconds to stop")
    }
}
