//
//  MapSnapShot.swift
//  Pulse
//
//  Created by Phạm Cao Thắng on 17/7/26.
//
import SwiftUI
import MapKit

struct MapSnapshotView: View {

    let route: [CLLocationCoordinate2D]

    @State
    private var image: UIImage?

    var body: some View {
        GeometryReader { proxy in
            Group {
                if let image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                } else {
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(.gray.opacity(0.15))
                }
            }
            .task {
                image = await snapshot(
                    size: proxy.size
                )
            }
        }
    }
}


private extension MapSnapshotView {

    func snapshot(size: CGSize) async -> UIImage? {

        guard !route.isEmpty else { return nil }

        let options = MKMapSnapshotter.Options()
        
        let config = MKStandardMapConfiguration()
        config.elevationStyle = .flat
        
        options.preferredConfiguration = config
        options.size = size
        options.mapRect = mapRect()
        options.pointOfInterestFilter =
            .excludingAll
        options.traitCollection = UITraitCollection(
            userInterfaceStyle: .dark
        )

        let snapshotter = MKMapSnapshotter(options: options)

        do {

            let snapshot = try await snapshotter.start()

            return drawRoute(
                on: snapshot
            )

        } catch {

            print(error)

            return nil
        }
    }
}


private extension MapSnapshotView {

    private func mapRect() -> MKMapRect {

        guard !route.isEmpty else {
            return .world
        }

        let polyline = MKPolyline(
            coordinates: route,
            count: route.count
        )

        let rect = polyline.boundingMapRect

        let padding = 0.5

        return rect.insetBy(
            dx: -rect.size.width * padding,
            dy: -rect.size.height * padding
        )
    }
}

private extension MapSnapshotView {

    func drawRoute(
        on snapshot: MKMapSnapshotter.Snapshot
    ) -> UIImage {

        let renderer = UIGraphicsImageRenderer(
            size: snapshot.image.size
        )

        return renderer.image { context in

            snapshot.image.draw(at: .zero)

            guard route.count > 1 else { return }

            let path = UIBezierPath()

            for (index, coordinate) in route.enumerated() {

                let point = snapshot.point(for: coordinate)

                if index == 0 {
                    path.move(to: point)
                } else {
                    path.addLine(to: point)
                }
            }

            UIColor.systemBlue.setStroke()

            path.lineWidth = 6
            path.lineJoinStyle = .round
            path.lineCapStyle = .round
            path.stroke()
            
            drawStart(snapshot)
            drawFinish(snapshot)
        }
    }
}


private extension MapSnapshotView {

    func drawStart(_ snapshot: MKMapSnapshotter.Snapshot) {
        guard let start = route.first else { return }

        drawMarker(
            snapshot,
            coordinate: start,
            systemName: "figure.run.circle.fill",
            tintColor: .systemGreen
        )
    }

    func drawFinish(_ snapshot: MKMapSnapshotter.Snapshot) {
        guard let end = route.last else { return }

        drawMarker(
            snapshot,
            coordinate: end,
            systemName: "flag.fill",
            tintColor: .systemRed
        )
    }
}

private extension MapSnapshotView {

    func drawMarker(
        _ snapshot: MKMapSnapshotter.Snapshot,
        coordinate: CLLocationCoordinate2D,
        systemName: String,
        tintColor: UIColor
    ) {

        let point = snapshot.point(for: coordinate)

        let config = UIImage.SymbolConfiguration(
            pointSize: 22,
            weight: .bold
        )

        guard let image = UIImage(
            systemName: systemName,
            withConfiguration: config
        )?.withTintColor(
            tintColor,
            renderingMode: .alwaysOriginal
        ) else {
            return
        }

        let origin = CGPoint(
            x: point.x - image.size.width / 2,
            y: point.y - image.size.height
        )

        image.draw(at: origin)
    }
}
