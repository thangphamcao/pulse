import SwiftUI
import CoreLocation

struct SettingsView: View {

    @AppStorage("distanceUnit") private var distanceUnit: String = DistanceUnit.kilometers.rawValue
    @AppStorage("dailyGoal") private var dailyGoal: Double = 5.0
    @AppStorage("defaultMapMode") private var defaultMapMode: String = MapMode.flat2D.rawValue
    @AppStorage("weight") private var weight: Double = 70.0

    @Environment(AppRouter.self) private var router
    @Environment(LocationManager.self) private var locationManager
    @Environment(RunRepository.self) private var repository

    @State private var showDeleteAllConfirmation = false

    var body: some View {
        ZStack {
            Color.theme.background
                .ignoresSafeArea()

            List {
                unitsSection
                goalsSection
                mapSection
                profileSection
                dataSection
                aboutSection
            }
            .scrollContentBackground(.hidden)
        }
        .navigationTitle("Settings")
    }
}

// MARK: - Sections
extension SettingsView {

    private var unitsSection: some View {
        Section {
            Picker("Distance Unit", selection: $distanceUnit) {
                ForEach(DistanceUnit.allCases, id: \.rawValue) { unit in
                    Text(unit.rawValue).tag(unit.rawValue)
                }
            }
        } header: {
            Text("Units")
        }
        .listRowBackground(Color.theme.card)
    }

    private var goalsSection: some View {
        Section {
            VStack(alignment: .leading, spacing: 8) {
                LabeledContent("Daily Goal") {
                    Text(dailyGoal.formatted(.number.precision(.fractionLength(1))) + " " + unitAbbreviation)
                        .font(.custom("JetBrains Mono", size: 14))
                        .foregroundStyle(Color.theme.primary)
                }

                Slider(
                    value: $dailyGoal,
                    in: 1...50,
                    step: 0.5
                )
                .tint(Color.theme.primary)
            }
        } header: {
            Text("Goals")
        }
        .listRowBackground(Color.theme.card)
    }

    private var mapSection: some View {
        Section {
            Picker("Default Map Mode", selection: $defaultMapMode) {
                ForEach(MapMode.allCases, id: \.rawValue) { mode in
                    Text(mode.label).tag(mode.rawValue)
                }
            }
        } header: {
            Text("Map")
        }
        .listRowBackground(Color.theme.card)
    }

    private var profileSection: some View {
        Section {
            VStack(alignment: .leading, spacing: 8) {
                LabeledContent("Weight") {
                    Text(weight.formatted(.number.precision(.fractionLength(0))) + " kg")
                        .font(.custom("JetBrains Mono", size: 14))
                        .foregroundStyle(Color.theme.primary)
                }

                Slider(
                    value: $weight,
                    in: 30...200,
                    step: 1
                )
                .tint(Color.theme.primary)
            }

            HStack {
                Label("Location Permission", systemImage: "location.fill")
                Spacer()
                Text(locationStatusText)
                    .foregroundStyle(.secondary)
            }
        } header: {
            Text("Profile")
        }
        .listRowBackground(Color.theme.card)
    }

    private var dataSection: some View {
        Section {
            Button(role: .destructive) {
                showDeleteAllConfirmation = true
            } label: {
                Label("Delete All Run Data", systemImage: "trash")
                    .foregroundStyle(.red)
            }
            .confirmationDialog(
                "Delete all run data?",
                isPresented: $showDeleteAllConfirmation,
                titleVisibility: .visible
            ) {
                Button("Delete All", role: .destructive) {
                    repository.deleteAll()
                }
                Button("Cancel", role: .cancel) { }
            } message: {
                Text("This will permanently delete all your recorded runs. This action cannot be undone.")
            }
        } header: {
            Text("Data")
        }
        .listRowBackground(Color.theme.card)
    }

    private var aboutSection: some View {
        Section {
            LabeledContent("Version") {
                Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                    .foregroundStyle(.secondary)
            }

            LabeledContent("Build") {
                Text(Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1")
                    .foregroundStyle(.secondary)
            }
        } header: {
            Text("About")
        }
        .listRowBackground(Color.theme.card)
    }
}

// MARK: - Helpers
extension SettingsView {

    private var unitAbbreviation: String {
        (DistanceUnit(rawValue: distanceUnit) ?? .kilometers).abbreviation
    }

    private var locationStatusText: String {
        switch locationManager.authorizationStatus {
        case .authorizedAlways: "Always"
        case .authorizedWhenInUse: "While Using"
        case .denied: "Denied"
        case .restricted: "Restricted"
        case .notDetermined: "Not Set"
        @unknown default: "Unknown"
        }
    }
}
