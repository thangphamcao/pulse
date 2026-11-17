import MapKit
import SwiftUI

struct MapViewState {

    var interactionModes: MapInteractionModes = .all

    var destination: MKMapItem?

    var route: MKRoute?

    var markers: [MKMapItem] = []

    var showsUserLocation: Bool = true
}
