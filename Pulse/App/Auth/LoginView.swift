import SwiftUI

struct LoginView: View {

    @Environment(AppRouter.self) private var router
    @Environment(AppState.self) private var appState

    var body: some View {

        VStack(spacing: 24) {

            Text("Login")
                .font(.largeTitle)

            Button("Close Auth Flow") {
                appState.flow = .main
            }
            .buttonStyle(.borderedProminent)
        }
        .navigationTitle("Login")
    }
}
