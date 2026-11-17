import SwiftUI
import MapKit

struct LiveTrackingView: View {
    @Environment(AppRouter.self) private var router
    @Environment(TrackingFlowViewModel.self) private var viewModel
    @Environment(LocationManager.self) private var locationManager
    @Environment(NavigationCameraDriver.self) private var cameraDriver

    var body: some View {
        @Bindable var vm = viewModel

        // Panels are safe-area insets so the map frames routes and places
        // its controls in the visible area, while still drawing beneath them.
        InteractiveMapView(
            state: $vm.mapState,
            mapMode: vm.mapMode,
            liveRoute: liveRouteWithTip
        )
        .safeAreaInset(edge: .top) {
            topOverlay
        }
        .safeAreaInset(edge: .bottom) {
            bottomPanel
        }
        .overlay {
            if case .countdown(let remaining) = vm.runSession.state {
                CountdownOverlay(remaining: remaining) {}
            }
        }
        .navigationTitle("Live tracking")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbarVisibility(.hidden, for: .navigationBar)
        .onChange(of: locationManager.userLocation) { _, newLocation in
            guard let location = newLocation else { return }

            // RunSession records fixes itself via LocationManager.onLocationsUpdate.
            // Rerouting only matters while the map is on screen.
            Task {
                await vm.checkAndRerouteIfNeeded(userLocation: location)
            }
        }
        .onChange(of: vm.runSession.state) { oldState, newState in
            handleStateChange(from: oldState, to: newState)
        }
        .sensoryFeedback(trigger: vm.runSession.state, runStateFeedback)
        .sensoryFeedback(trigger: vm.runSession.splits.count) { oldCount, newCount in
            // Only when a new split is completed, not when splits reset
            newCount > oldCount ? .impact(weight: .light) : nil
        }
    }
}

// MARK: - Live Route with trailing tip
extension LiveTrackingView {

    /// Appends the user's current coordinate to the smoothed route so the
    /// polyline visually "chases" the user dot in real-time instead of
    /// jumping in chunks when a new GPS fix is accepted.
    private var liveRouteWithTip: [CLLocationCoordinate2D] {
        let base = viewModel.runSession.smoothedRoute
        guard viewModel.runSession.state == .running,
              !base.isEmpty,
              let current = locationManager.userLocation?.coordinate
        else {
            return base
        }
        return base + [current]
    }

}

// MARK: - Top Overlay
extension LiveTrackingView {

    @ViewBuilder
    private var topOverlay: some View {
        VStack(spacing: 12) {
            // Top bar: GPS + cancel/close
            HStack {
                GPSSignalIndicator(accuracy: locationManager.userLocation?.horizontalAccuracy)

                Spacer()

                // Cancel / close button — always visible
                Button("Close", systemImage: "xmark") {
                    if viewModel.runSession.state != .idle {
                        viewModel.discardRun()
                    }
                    router.dismiss(fullScreen: .tracking)
                }
                .labelStyle(.iconOnly)
                .font(.body.bold())
                .foregroundStyle(.white)
                .frame(width: 44, height: 44)
                .background(.ultraThinMaterial, in: .circle)
            }

            // Search bar only in idle and without destination set
            if viewModel.runSession.state == .idle,
               viewModel.mapState.destination == nil {
                MapSearchBar(
                    destination: ""
                ) {
                    onSelectDestination()
                }
                .transition(.move(edge: .top).combined(with: .opacity))
            }

            // Reroute banner
            if viewModel.isRerouting {
                HStack(spacing: 8) {
                    ProgressView()
                        .tint(.white)
                    Text("Recalculating route...")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.white)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(.ultraThinMaterial, in: Capsule())
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .animation(.easeInOut(duration: 0.3), value: viewModel.runSession.state)
        .animation(.easeInOut(duration: 0.3), value: viewModel.isRerouting)
    }
}

// MARK: - Bottom Panel
extension LiveTrackingView {

    @ViewBuilder
    private var bottomPanel: some View {
        @Bindable var vm = viewModel

        Group {
            switch viewModel.runSession.state {
            case .idle:
                PreRunPanel(
                    destination: viewModel.mapState.destination,
                    route: viewModel.mapState.route,
                    mapMode: $vm.mapMode,
                    onStartRun: { viewModel.beginRun() },
                    onSearchDestination: onSelectDestination
                )

            case .countdown:
                EmptyView()

            case .running:
                RunningMetricsPanel(
                    metrics: viewModel.runSession.currentMetrics,
                    mapMode: $vm.mapMode,
                    onPause: { viewModel.pauseRun() }
                )

            case .paused:
                PausedPanel(
                    metrics: viewModel.runSession.currentMetrics,
                    onResume: { viewModel.resumeRun() },
                    onStop: { viewModel.stopRun() }
                )

            case .finished:
                EmptyView()
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 16)
    }
}

// MARK: - Actions
extension LiveTrackingView {

    private func onSelectDestination() {
        router.tracking.navigate(screen: .searchDestination)
    }

    /// Maps run state transitions to haptic feedback.
    private func runStateFeedback(from oldState: RunState, to newState: RunState) -> SensoryFeedback? {
        switch (oldState, newState) {
        case (_, .countdown): .impact(weight: .medium)
        case (.paused, .running): .impact(weight: .medium)
        case (_, .running): .success
        case (_, .paused): .impact(weight: .heavy)
        case (_, .finished): .success
        default: nil
        }
    }

    private func handleStateChange(from oldState: RunState, to newState: RunState) {
        switch newState {
        case .running:
            // Focus camera on user when run starts (especially for mock runs)
            cameraDriver.focusOnUser(
                distance: viewModel.mapMode.cameraDistance,
                pitch: viewModel.mapMode.cameraPitch
            )

        case .finished:
            if viewModel.completedRecord != nil {
                router.tracking.navigate(screen: .runSummary)
            }

        default:
            break
        }
    }
}
