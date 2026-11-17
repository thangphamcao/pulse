import SwiftUI

struct TrackingFlowView: View {

    @Environment(AppRouter.self) private var router
    @Environment(LocationManager.self) private var locationManager
    @Environment(RunRepository.self) private var runRepository

    @AppStorage("defaultMapMode") private var defaultMapMode: String = MapMode.flat2D.rawValue
    @AppStorage("weight") private var weight: Double = 70.0

    @State private var trackingVM: TrackingFlowViewModel?

    var body: some View {
        @Bindable var router = router

        Group {
            if let trackingVM {
                LiveTrackingView()
                    .navigation(
                        path: $router.tracking.path,
                        route: TrackingRoute.self
                    ) { route in
                        switch route {
                        case .searchDestination:
                            SearchDestination()

                        case .liveTracking:
                            LiveTrackingView()

                        case .runSummary:
                            runSummaryDestination(vm: trackingVM)
                        }
                    }
                    .environment(trackingVM)
            } else {
                ProgressView()
            }
        }
        .onAppear {
            if trackingVM == nil {
                trackingVM = TrackingFlowViewModel(
                    locationManager: locationManager,
                    defaultMapMode: MapMode(rawValue: defaultMapMode) ?? .flat2D,
                    weightKg: weight
                )
            }
        }
    }

    @ViewBuilder
    private func runSummaryDestination(vm: TrackingFlowViewModel) -> some View {
        if let record = vm.completedRecord {
            RunSummaryView(
                record: record,
                onSave: {
                    runRepository.save(record)
                    router.dismiss(fullScreen: .tracking)
                },
                onDiscard: {
                    vm.discardRun()
                    router.dismiss(fullScreen: .tracking)
                }
            )
        } else {
            ContentUnavailableView(
                "No Run Data",
                systemImage: "figure.run",
                description: Text("Something went wrong. Please try again.")
            )
        }
    }
}
