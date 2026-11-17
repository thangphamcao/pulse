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
    var mapMode: MapMode = .flat2D
    var liveRoute: [CLLocationCoordinate2D] = []

    @Environment(LocationManager.self) private var locationManager
    @Environment(NavigationCameraDriver.self) private var cameraDriver

    private let focusDistance: CLLocationDistance
    private let focusPitch: CGFloat
    
    init(
        state: Binding<MapViewState>,
        mapMode: MapMode = .flat2D,
        liveRoute: [CLLocationCoordinate2D] = [],
        focusDistance: CLLocationDistance = 800,
        focusPitch: CGFloat = 70
    ) {
        self._state = state
        self.mapMode = mapMode
        self.liveRoute = liveRoute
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
        .onChange(of: state.route) {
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
            } else if mapMode == .realistic3D {
                cameraDriver.focusOnUser(
                    distance: mapMode.cameraDistance,
                    pitch: mapMode.cameraPitch
                )
            }
        }
        .onDisappear {
            cameraDriver.stop()
        }
    }
}

extension BaseMapView {
    var mapControls: some View {
        VStack {
            if mapMode == .flat2D {
                MapUserLocationButton(scope: mapScope).tint(Color.theme.primary)
            }
            MapCompass(scope: mapScope).mapControlVisibility(.visible)
        }
        .padding(.trailing, 10)
        .padding(.bottom, 10)
        .buttonBorderShape(.circle)
    }

    /// True before the run starts, while the planned route is on screen.
    private var isShowingPlannedRoute: Bool {
        state.route != nil && liveRoute.isEmpty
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
        
        // Show planned route only before run starts
        if let route = state.route, liveRoute.isEmpty {
            MapPolyline(route.polyline)
                .stroke(.blue, lineWidth: 5)
        }

        // Live GPS track while running
        if liveRoute.count > 1 {
            MapPolyline(coordinates: liveRoute)
                .stroke(
                    Color.theme.primary,
                    style: StrokeStyle(lineWidth: 5, lineCap: .round, lineJoin: .round)
                )
                .mapOverlayLevel(level: .aboveRoads)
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
