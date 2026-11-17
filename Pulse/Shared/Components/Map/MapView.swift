import SwiftUI
import MapKit

struct InteractiveMapView: View {

    @Binding var state: MapViewState
    var mapMode: MapMode = .flat2D
    var liveRoute: [CLLocationCoordinate2D] = []

    var body: some View {
        BaseMapView(
            state: $state,
            mapMode: mapMode,
            liveRoute: liveRoute,
            focusDistance: mapMode.cameraDistance,
            focusPitch: mapMode.cameraPitch
        )
    }
}
