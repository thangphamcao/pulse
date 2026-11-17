//
//  LocationDetailSheetView.swift
//  Pulse
//
//  Created by Phạm Cao Thắng on 31/7/26.
//

import SwiftUI
import MapKit

struct LocationDetailSheet: View {

    @Environment(\.dismiss) private var dismiss
    @Environment(LocationManager.self) private var locationManager
    @Environment(TrackingFlowViewModel.self) private var viewModel

    let place: MKMapItem?

    @State private var detailPlace: MKMapItem?
    @State private var showLookAround = false
    @State private var lookAroundScene: MKLookAroundScene?

    enum LoadState {
        case loading
        case loaded(MKMapItem)
        case failed
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {

                header

                addressCard

                informationCard

                actionSection
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 24)
        }
        .scrollIndicators(.hidden)
        .presentationDetents([.height(450), .large])
        .presentationDragIndicator(.visible)
        .task {
            await loadAddress()
            await loadLookAround()
        }
        .lookAroundViewer(
            isPresented: $showLookAround,
            initialScene: lookAroundScene
        )
    }
}

// MARK: - Header

private extension LocationDetailSheet {

    var header: some View {
        HStack(alignment: .center, spacing: 14) {

            ZStack {
                RoundedRectangle(cornerRadius: 14)
                    .fill(.blue.gradient)

                Image(systemName: "mappin.and.ellipse")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(.white)
            }
            .frame(width: 52, height: 52)

            VStack(alignment: .leading, spacing: 4) {

                Text(place?.name ?? detailPlace?.name ?? "Unknown Location")
                    .font(.title3.weight(.bold))
                    .lineLimit(2)

                Text("Location")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 13, weight: .bold))
                    .frame(width: 34, height: 34)
            }
            .buttonStyle(.glass)
            .buttonBorderShape(.circle)
        }
    }
}

// MARK: - Address

private extension LocationDetailSheet {

    var addressCard: some View {
        VStack(alignment: .leading, spacing: 10) {

            Label {
                Text("Address")
                    .font(.subheadline.weight(.semibold))
            } icon: {
                Image(systemName: "mappin.and.ellipse")
                    .foregroundStyle(.blue)
            }

            Text(formattedAddress)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(3)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(.thinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }
}

// MARK: - Information

private extension LocationDetailSheet {

    var informationCard: some View {
        VStack(spacing: 0) {

            coordinateRow

            if let category = detailPlace?.pointOfInterestCategory {
                Divider()
                    .padding(.leading, 42)

                categoryRow(category)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(.thinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }

    var coordinateRow: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 4) {
                Image(systemName: "location")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.blue)
                    .frame(width: 24)

                Text("Coordinate")
                    .font(.subheadline.weight(.semibold))
            }
            Text(coordinate)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .truncationMode(.middle)
        }
        
    }
    
    func categoryRow(
        _ category: MKPointOfInterestCategory
    ) -> some View {
        HStack(spacing: 12) {

            Image(systemName: "tag.fill")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.blue)
                .frame(width: 24)

            Text("Category")
                .font(.subheadline)

            Spacer()

            Text(category.rawValue)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
        .frame(height: 48)
    }

    var coordinate: String {
        guard let coordinate = place?.location.coordinate else {
            return "--"
        }

        let latitude = coordinate.latitude
        let longitude = coordinate.longitude

        let latDirection = latitude >= 0 ? "N" : "S"
        let lonDirection = longitude >= 0 ? "E" : "W"

        let latFormatted = abs(latitude).formatted(.number.precision(.fractionLength(6)))
        let lonFormatted = abs(longitude).formatted(.number.precision(.fractionLength(6)))

        return "\(latFormatted)° \(latDirection), \(lonFormatted)° \(lonDirection)"
    }
}

// MARK: - Actions

private extension LocationDetailSheet {

    var actionSection: some View {
        VStack(spacing: 16) {

            HStack(spacing: 10) {

                secondaryAction(
                    title: "Open Maps",
                    icon: "map"
                ) {
                    openMaps()
                }

                if lookAroundScene != nil {
                    secondaryAction(
                        title: "Look Around",
                        icon: "binoculars"
                    ) {
                        showLookAround = true
                    }
                }
            }
            
            AppButton(
                title: "Directions",
                leftIcon: "arrow.triangle.turn.up.right.diamond.fill"
            ) {
                startDirections()
            }
        }
    }

    func secondaryAction(
        title: String,
        icon: String,
        tint: Color = .primary,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Label(title, systemImage: icon)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity)
                .padding(8)
        }
        .buttonStyle(.bordered)
        .buttonBorderShape(.roundedRectangle(radius: 14))
        .tint(.secondary)
        .foregroundStyle(.secondary)
    }
}

// MARK: - Actions

private extension LocationDetailSheet {

    func startDirections() {
        guard
            let userLocation = locationManager.userLocation,
            let destination = place
        else {
            return
        }

        let source = MKMapItem(
            location: userLocation,
            address: nil
        )

        Task {
            await viewModel.fetchDirection(
                from: source,
                to: destination
            )

            dismiss()
        }
    }

    func openMaps() {
        guard let place else {
            return
        }

        place.openInMaps(
            launchOptions: [
                MKLaunchOptionsDirectionsModeKey:
                    MKLaunchOptionsDirectionsModeDriving
            ]
        )
    }
}

// MARK: - Address

private extension LocationDetailSheet {

    var formattedAddress: String {
        detailPlace?.address?.fullAddress
            ?? "No address available"
    }
}

// MARK: - Reverse Geocoding / Look Around

private extension LocationDetailSheet {

    @MainActor
    func loadLookAround() async {
        guard let coordinate = place?.location.coordinate else {
            return
        }

        let request = MKLookAroundSceneRequest(
            coordinate: coordinate
        )

        lookAroundScene = try? await request.scene
    }

    @MainActor
    func loadAddress() async {
        guard let location = place?.location else {
            return
        }

        guard let request = MKReverseGeocodingRequest(
            location: location
        ) else {
            return
        }

        do {
            detailPlace = try await request.mapItems.first
        } catch {
            detailPlace = nil
        }
    }
}


#Preview("Location Detail") {
    LocationDetailSheet(
        place: {
            let coordinate = CLLocationCoordinate2D(
                latitude: 10.8231,
                longitude: 106.6297
            )

            let item = MKMapItem(
                location: CLLocation(
                    latitude: coordinate.latitude,
                    longitude: coordinate.longitude
                ),
                address: nil
            )

            item.name = "Ben Thanh Market"

            return item
        }()
    )
    .environment({
        let lm = LocationManager()
        return lm
    }())
    .environment({
        let lm = LocationManager()
        return TrackingFlowViewModel(locationManager: lm)
    }())
}
