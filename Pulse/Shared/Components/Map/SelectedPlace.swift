import Foundation
import MapKit

struct SelectedPlace: Identifiable {
    let id = UUID()
    let item: MKMapItem
}
