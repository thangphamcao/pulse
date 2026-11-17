//
//  dev.swift
//  Pulse
//
//  Created by Phạm Cao Thắng on 17/7/26.
//
import SwiftUI
import MapKit

enum Developer{
    static let dev = Developer_Mock_Test_Model()
}

struct Developer_Mock_Test_Model {
    
    let demoRoute = [
        // Montgomery St BART Station
        CLLocationCoordinate2D(latitude: 37.789355, longitude: -122.401364),
        
        // Đi dọc Montgomery St
        CLLocationCoordinate2D(latitude: 37.789270, longitude: -122.400650),
        
        // Rẽ vào Mission St
        CLLocationCoordinate2D(latitude: 37.789420, longitude: -122.399900),
        
        CLLocationCoordinate2D(latitude: 37.789600, longitude: -122.398900),
        
        // Salesforce Tower
        CLLocationCoordinate2D(latitude: 37.789900, longitude: -122.396900)
    ]
    
    let morningRun: [CLLocationCoordinate2D] = [
        .init(latitude: 37.789355, longitude: -122.401364),
        .init(latitude: 37.789270, longitude: -122.400650),
        .init(latitude: 37.789420, longitude: -122.399900),
        .init(latitude: 37.789600, longitude: -122.398900),
        .init(latitude: 37.789900, longitude: -122.396900)
    ]
    
    let eveningRun: [CLLocationCoordinate2D] = [
        .init(latitude: 37.786500, longitude: -122.404500),
        .init(latitude: 37.786900, longitude: -122.403700),
        .init(latitude: 37.787500, longitude: -122.402900),
        .init(latitude: 37.788200, longitude: -122.401800),
        .init(latitude: 37.789100, longitude: -122.400600)
    ]
    
    let longRun: [CLLocationCoordinate2D] = [
        .init(latitude: 37.792000, longitude: -122.407000),
        .init(latitude: 37.792700, longitude: -122.405500),
        .init(latitude: 37.793400, longitude: -122.404000),
        .init(latitude: 37.794200, longitude: -122.402300),
        .init(latitude: 37.795000, longitude: -122.400800),
        .init(latitude: 37.796000, longitude: -122.399200)
    ]
    
    let recoveryRun: [CLLocationCoordinate2D] = [
        .init(latitude: 37.784000, longitude: -122.399500),
        .init(latitude: 37.784500, longitude: -122.398800),
        .init(latitude: 37.785100, longitude: -122.398000),
        .init(latitude: 37.785800, longitude: -122.397100),
        .init(latitude: 37.786400, longitude: -122.396300)
    ]
    
    let intervalRun: [CLLocationCoordinate2D] = [
        .init(latitude: 37.781000, longitude: -122.406000),
        .init(latitude: 37.781600, longitude: -122.405300),
        .init(latitude: 37.782300, longitude: -122.404600),
        .init(latitude: 37.782900, longitude: -122.403800),
        .init(latitude: 37.783600, longitude: -122.403000)
    ]
    
    var recentActivity: [[CLLocationCoordinate2D]] {
        [
            morningRun,
            eveningRun,
            longRun,
            recoveryRun,
            intervalRun
        ]
    }
    
    
    let listItemModel: [ListItemModel] = ListItemModel.createMockData(amount: 3)
    
    var makers: [MKMapItem] {

        let coordinates = [
            ("Coffee", 10.7769, 106.7009),
            ("Office", 10.7782, 106.6992),
            ("Restaurant", 10.7754, 106.7024)
        ]

        return coordinates.map { name, lat, lon in
            let item = MKMapItem(
                location: CLLocation(
                    latitude: lat,
                    longitude: lon
                ),
                address: nil
            )
            item.name = name
            return item
        }
    }

    
}
