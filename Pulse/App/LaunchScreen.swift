import SwiftUI

struct LaunchScreen: View {

    var body: some View {
        ZStack {
            Color.theme.background
                .ignoresSafeArea()

            VStack(spacing: 16) {
                Image(systemName: "heart.fill")
                    .font(.system(size: 64))
                    .foregroundStyle(Color.theme.primary)
                    .symbolEffect(.pulse, options: .repeating)

                Text("Pulse")
                    .font(.custom("Anybody", size: 40).weight(.heavy))
                    .foregroundStyle(.white)

                Text("Run. Track. Improve.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
