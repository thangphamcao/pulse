import SwiftUI

struct CountdownOverlay: View {

    let remaining: Int
    let onComplete: () -> Void

    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0

    var body: some View {
        ZStack {
            Color.black.opacity(0.6)
                .ignoresSafeArea()

            Text(remaining > 0 ? "\(remaining)" : "GO!")
                .font(AppFont.displayLarge)
                .foregroundStyle(Color.theme.primary)
                .scaleEffect(scale)
                .opacity(opacity)
        }
        .onChange(of: remaining) {
            animateCount()
        }
        .onAppear {
            animateCount()
        }
    }

    private func animateCount() {
        scale = 0.5
        opacity = 0

        withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
            scale = 1.2
            opacity = 1
        }

        withAnimation(.easeOut(duration: 0.2).delay(0.5)) {
            scale = 0.8
            opacity = 0
        }
    }
}
