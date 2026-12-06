import SwiftUI
import MapKit

struct InteractiveMapView: View {

    @Binding var state: MapViewState
    @Binding var mapMode: MapMode
    var remainingRoute: [CLLocationCoordinate2D] = []
    var isFollowingUser = false

    var body: some View {
        BaseMapView(
            state: $state,
            mapMode: $mapMode,
            remainingRoute: remainingRoute,
            isFollowingUser: isFollowingUser,
            focusDistance: mapMode.cameraDistance,
            focusPitch: mapMode.cameraPitch
        )
    }
}
