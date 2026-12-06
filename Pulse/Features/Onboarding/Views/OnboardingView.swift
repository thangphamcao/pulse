import SwiftUI
import CoreLocation

struct OnboardingView: View {

    @Environment(AppState.self) private var appState
    @Environment(LocationManager.self) private var locationManager

    @State private var currentPage = 0
    @State private var isShowingAlert = false

    private let pages: [OnboardingPage] = [
        OnboardingPage(
            icon: "figure.run",
            title: "Track Your Runs",
            description: "Real-time GPS tracking with live route mapping in 2D or immersive 3D mode."
        ),
        OnboardingPage(
            icon: "chart.bar.fill",
            title: "Analyze Progress",
            description: "View distance, pace, splits, and streaks to understand your improvement over time."
        ),
        OnboardingPage(
            icon: "location.fill",
            title: "Enable Location",
            description: "Pulse needs location access to track your running route and calculate distance accurately."
        )
    ]

    var body: some View {
        ZStack {
            Color.theme.background
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Page content
                TabView(selection: $currentPage) {
                    ForEach(Array(pages.enumerated()), id: \.offset) { index, page in
                        onboardingPageView(page)
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut(duration: 0.3), value: currentPage)

                // Page indicator + action
                VStack(spacing: 24) {
                    // Dots
                    HStack(spacing: 8) {
                        ForEach(0..<pages.count, id: \.self) { index in
                            Circle()
                                .fill(index == currentPage ? Color.theme.primary : Color.theme.surface)
                                .frame(width: 8, height: 8)
                                .animation(.easeInOut, value: currentPage)
                        }
                    }

                    // Action button
                    AppButton(
                        title: currentPage < pages.count - 1 ? "Continue" : "Get Started",
                        rightIcon: currentPage < pages.count - 1 ? "chevron.right" : nil
                    ) {
                        if currentPage < pages.count - 1 {
                            withAnimation { currentPage += 1 }
                        } else {
                            requestLocationOrProceed()
                        }
                    }
                    .accessibilityHint(currentPage < pages.count - 1 ? "Go to next page" : "Request location permission and start using the app")

                    // Skip for first 2 pages
                    if currentPage < pages.count - 1 {
                        Button("Skip") {
                            withAnimation { currentPage = pages.count - 1 }
                        }
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 48)
            }
        }
        .onChange(of: locationManager.authorizationStatus) { _, status in
            if status == .authorizedAlways || status == .authorizedWhenInUse {
                appState.flow = .main
            }
        }
        .alert(
            "Location Permission Required",
            isPresented: $isShowingAlert
        ) {
            Button("Cancel", role: .cancel) { }
            Button("Settings") {
                UIApplication.openAppSettings()
            }
        } message: {
            Text("Pulse needs location access to track your runs. Please enable it in Settings.")
        }
    }

    private func requestLocationOrProceed() {
        switch locationManager.authorizationStatus {
        case .notDetermined:
            locationManager.requestPermission()
        case .denied, .restricted:
            isShowingAlert = true
        case .authorizedAlways, .authorizedWhenInUse:
            appState.flow = .main
        @unknown default:
            break
        }
    }

    private func onboardingPageView(_ page: OnboardingPage) -> some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: page.icon)
                .font(.system(size: 80))
                .foregroundStyle(Color.theme.primary)
                .symbolRenderingMode(.hierarchical)
                .accessibilityHidden(true)

            Text(page.title)
                .font(.custom("Anybody", size: 28).weight(.bold))
                .foregroundStyle(.primary)
                .multilineTextAlignment(.center)

            Text(page.description)
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)

            Spacer()
            Spacer()
        }
    }
}

private struct OnboardingPage {
    let icon: String
    let title: String
    let description: String
}
