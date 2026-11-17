import SwiftUI
import SwiftData

@main
struct PulseApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            SDRunRecord.self,
            SDRunSplit.self,
        ])
        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false
        )

        do {
            return try ModelContainer(
                for: schema,
                configurations: [modelConfiguration]
            )
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    @State private var appState = AppState()
    @State private var routerState = AppRouter()
    @State private var appDIContainer = AppDIContainer()
    @State private var runRepository: RunRepository?

    var body: some Scene {
        @Bindable var router = self.routerState

        WindowGroup {
            Group {
                if let runRepository {
                    ZStack {
                        switch appState.flow {
                        case .auth:
                            AuthFlowView()
                                .transition(.opacity)

                        case .main:
                            TabViews()
                                .transition(.move(edge: .trailing))
                                .fullScreenCover(item: $router.presentedFlow) { flow in
                                    switch flow {
                                    case .tracking:
                                        TrackingFlowView()
                                    }
                                }
                        }
                    }
                    .animation(.easeInOut(duration: 0.3), value: appState.flow)
                    .environment(runRepository)
                } else {
                    LaunchScreen()
                }
            }
            .environment(routerState)
            .environment(appState)
            .environment(appDIContainer.locationManager)
            .environment(appDIContainer.cameraDriver)
            .task {
                if runRepository == nil {
                    runRepository = RunRepository(
                        modelContext: sharedModelContainer.mainContext
                    )
                }
                appState.resolveInitialFlow(
                    authorizationStatus: appDIContainer.locationManager.authorizationStatus
                )
            }
        }
        .modelContainer(sharedModelContainer)
    }
}
