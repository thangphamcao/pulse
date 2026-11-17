import SwiftUI

struct PermissionView: View {

    @Environment(AppRouter.self) private var router
    @Environment(LocationManager.self) private var locationManager

    var body: some View {

        VStack(spacing: 24) {

            Text("Permission")
                .font(.largeTitle)

            Button("Next") {
                locationManager.requestPermission()
            }
            .buttonStyle(.borderedProminent)
        }
        .navigationTitle("Permission")
    }
}
