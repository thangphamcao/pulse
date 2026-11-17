//
//  DestinationSearchService.swift
//  Pulse
//
//  Created by Phạm Cao Thắng on 2/8/26.
//

import MapKit

final class DestinationSearchService : SearchService {
    func search(keyword: String) async throws -> [MKMapItem] {
        try await MapManager.searchPlace(keyword)
    }
}
