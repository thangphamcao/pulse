import SwiftUI

struct WelcomeView: View {

    @Environment(AppRouter.self) private var router

    var body: some View {

        VStack(spacing: 24) {

            Text("Welcome")
                .font(.largeTitle)

            Button("Go to Permission") {
                router.auth.navigate(screen: .permission)
            }
            .buttonStyle(.borderedProminent)
        }
        .navigationTitle("Welcome")
    }
}
