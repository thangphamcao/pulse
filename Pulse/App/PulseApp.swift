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
    @State private var launchStep: LaunchStep = .gettingReady
    @State private var isLaunching = true

    /// Each splash status stays up at least this long, so it can be read and
    /// the splash animation has time to play even when startup is instant.
    private static let minimumLaunchStepDuration: Duration = .milliseconds(500)

    var body: some Scene {
        @Bindable var router = self.routerState

        WindowGroup {
            Group {
                if let runRepository, !isLaunching {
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
                    SplashView(step: launchStep)
                        .transition(.opacity)
                }
            }
            .animation(.easeOut(duration: 0.4), value: isLaunching)
            .environment(routerState)
            .environment(appState)
            .environment(appDIContainer.locationManager)
            .environment(appDIContainer.cameraDriver)
            .task {
                await runLaunchSequence()
            }
        }
        .modelContainer(sharedModelContainer)
    }

    // MARK: - Launch

    /// Runs startup work behind the splash, updating its status line per step.
    private func runLaunchSequence() async {
        await perform(.gettingReady) {}

        await perform(.loadingRuns) {
            if runRepository == nil {
                runRepository = RunRepository(
                    modelContext: sharedModelContainer.mainContext
                )
            }
        }

        await perform(.checkingLocation) {
            appState.resolveInitialFlow(
                authorizationStatus: appDIContainer.locationManager.authorizationStatus
            )
        }

        await perform(.ready) {}
        isLaunching = false
    }

    /// Shows `step` on the splash, runs its work, and keeps it visible for
    /// at least `minimumLaunchStepDuration`.
    private func perform(_ step: LaunchStep, work: () -> Void) async {
        launchStep = step
        let started = ContinuousClock.now
        work()
        let remaining = Self.minimumLaunchStepDuration - (ContinuousClock.now - started)
        if remaining > .zero {
            try? await Task.sleep(for: remaining)
        }
    }
}



func sum(a: Numeric, b: Numeric) {
    
}
