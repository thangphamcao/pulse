//
//  BaseMapView.swift
//  Pulse
//
//  Created by Phạm Cao Thắng on 17/7/26.
//

import SwiftUI
import MapKit

struct BaseMapView: View {
    
    @Binding var state: MapViewState
    @Binding var mapMode: MapMode
    /// Route still ahead of the user while following; drawn instead of the full route.
    var remainingRoute: [CLLocationCoordinate2D] = []
    /// True once a run starts: the camera follows the user and route
    /// changes (such as reroutes) no longer reframe the map.
    var isFollowingUser = false

    @Environment(LocationManager.self) private var locationManager
    @Environment(NavigationCameraDriver.self) private var cameraDriver

    private let focusDistance: CLLocationDistance
    private let focusPitch: CGFloat
    
    init(
        state: Binding<MapViewState>,
        mapMode: Binding<MapMode>,
        remainingRoute: [CLLocationCoordinate2D] = [],
        isFollowingUser: Bool = false,
        focusDistance: CLLocationDistance = 800,
        focusPitch: CGFloat = 70
    ) {
        self._state = state
        self._mapMode = mapMode
        self.remainingRoute = remainingRoute
        self.isFollowingUser = isFollowingUser
        self.focusDistance = focusDistance
        self.focusPitch = focusPitch
    }
        
    @State private var mapSelection: MKMapItem?
    @State private var selectedPlace: SelectedPlace?
    
    @State private var isReady = false
        
    @Namespace private var mapScope

    var body: some View {
        @Bindable var driver = cameraDriver

        ZStack {
            Map(
                position: $driver.position,
                interactionModes: state.interactionModes,
                selection: $mapSelection,
                scope: mapScope
            ) {
                mapContent
            }
            .mapStyle(mapMode == .realistic3D
                ? .standard(elevation: .realistic, pointsOfInterest: .including([.restaurant, .cafe, .park, .museum]))
                : .standard(elevation: .flat, emphasis: .muted)
            )
            .mapControls { }
        }
        .overlay(alignment: .bottomTrailing) {
            mapControls
        }
        .mapScope(mapScope)
        .task {
            await Task.yield()
            isReady = true
        }
        .onChange(of: mapSelection) { _, item in
            handleMapSelection(item)
        }
        .onChange(of: state.markers) { _, newMarkers in
            focusFirstSearchResult(from: newMarkers)
        }
        .onChange(of: isFollowingUser, initial: true) {
            // Lower third during a run, so more of the road ahead is visible
            cameraDriver.userScreenPosition = isFollowingUser
                ? NavigationConstants.runningUserScreenPosition
                : NavigationConstants.centeredUserScreenPosition
        }
        .onChange(of: state.route) {
            // A reroute mid-run must not pull the camera off the user
            guard !isFollowingUser else { return }
            focusRoute()
        }
        .task(id: state.destination) {
            focusDestination()
        }
        .onChange(of: mapMode) {
            // Before the run, keep the planned route framed in either mode
            if isShowingPlannedRoute {
                focusRoute()
                return
            }
            withAnimation(.easeInOut(duration: 0.8)) {
                cameraDriver.focusOnUser(
                    distance: mapMode.cameraDistance,
                    pitch: mapMode.cameraPitch
                )
            }
        }
        .sheet(item: $selectedPlace, onDismiss: resetMapSelection) { place in
            LocationDetailSheet(place: place.item)
        }
        .simultaneousGesture(
            DragGesture().onChanged { _ in cameraDriver.yieldToUserGesture() }
        )
        .simultaneousGesture(
            MagnifyGesture().onChanged { _ in cameraDriver.yieldToUserGesture() }
        )
        .onAppear {
            cameraDriver.start()
            if isShowingPlannedRoute {
                focusRoute()
            } else {
                // Follow heading-up in both modes, like turn-by-turn navigation
                recenterOnUser()
            }
        }
        .onDisappear {
            cameraDriver.stop()
        }
    }
}

extension BaseMapView {
    var mapControls: some View {
        VStack(spacing: 8) {
            MapCompass(scope: mapScope).mapControlVisibility(.visible)

            Button(mapMode == .flat2D ? "3D" : "2D", action: toggleMapMode)
                .buttonStyle(.mapControl)
                .accessibilityLabel(mapMode == .flat2D ? "Switch to 3D map" : "Switch to 2D map")

            // Replaces MapUserLocationButton, which hands off to north-up
            // system follow; this keeps heading-up navigation in both modes.
            Button("Re-center", systemImage: "location.fill", action: recenterOnUser)
                .labelStyle(.iconOnly)
                .buttonStyle(.mapControl)
                .foregroundStyle(Color.theme.primary)
        }
        .padding(.trailing, 12)
        .padding(.bottom, 16)
    }

    private func toggleMapMode() {
        mapMode = mapMode == .flat2D ? .realistic3D : .flat2D
    }

    private func recenterOnUser() {
        cameraDriver.focusOnUser(
            distance: mapMode.cameraDistance,
            pitch: mapMode.cameraPitch
        )
    }

    /// True before the run starts, while the planned route is on screen.
    private var isShowingPlannedRoute: Bool {
        state.route != nil && !isFollowingUser
    }
    
    var routeSheetView: some View {
        VStack {
            AppButton(title: "Start Route") {
                cameraDriver.focusOnUser()
            }
        }
    }
}


extension BaseMapView {
    @MapContentBuilder
    private var mapContent: some MapContent {
        
        ForEach(
            state.markers,
            id: \.self
        ) { item in
            return Marker(item: item)
                .tag(item)
        }
        
        if let destination = state.destination {
            Marker(
                destination.name ?? "Destination",
                systemImage: "flag.fill",
                coordinate: destination.location.coordinate
            )
            .tint(.red)
            .tag(destination)
        }
        
        // While following, only the part ahead of the user is drawn,
        // so the line disappears behind them as they move.
        if isFollowingUser, remainingRoute.count > 1 {
            MapPolyline(coordinates: remainingRoute)
                .stroke(.blue, style: StrokeStyle(lineWidth: 6, lineCap: .round, lineJoin: .round))
        } else if let route = state.route {
            MapPolyline(route.polyline)
                .stroke(.blue, lineWidth: 5)
        }
        
        if state.showsUserLocation {
            UserAnnotation()
        }
    }
}

extension BaseMapView {
    
    private func resetMapSelection() {
        mapSelection = nil
        selectedPlace = nil
    }
    
    private func handleMapSelection(_ item: MKMapItem?) {
        guard let item else {
            return
        }
                
        selectedPlace = SelectedPlace(item: item)
    }
}

extension BaseMapView {
    
    private func focusFirstSearchResult(
        from markers: [MKMapItem]
    ) {
           
        guard !markers.isEmpty,
               state.destination == nil
         else {
             return
        }
      
        resetMapSelection()
        cameraDriver.fitAllItems(markers)
    }
    
    private func focusDestination()  {

        guard let destination = state.destination else {
            return
        }
        
        mapSelection = destination
        cameraDriver.focusOnDestination(on: destination, mode: .detail)
    }
    
    private func focusRoute() {
        guard let route = state.route else {
            return
        }
        resetMapSelection()
        cameraDriver.fitRoute(route, pitch: mapMode.cameraPitch)
    }
}
