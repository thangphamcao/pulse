//
//  SearchManager.swift
//  Pulse
//
//  Created by Phạm Cao Thắng on 15/7/26.
//

import SwiftUI
import MapKit


protocol SearchService {
    
    associatedtype Result
    
    func search(keyword: String) async throws -> [Result]
}

@MainActor
@Observable
final class SearchManager<Service: SearchService> {
    
    var state = SearchState<Service.Result>()
    
    private let service: Service
    
    private var searchTask: Task<Void, Never>?
    
    var onResultsUpdated: (([Service.Result]) -> Void)?
    
    init(service: Service) {
        self.service = service
    }
    
    func updateText(_ text: String) {
        state.text = text

        searchTask?.cancel()

        let query = state.query
        guard !query.isEmpty else {
            state.results = []
            state.resultsQuery = nil
            onResultsUpdated?([])
            return
        }

        searchTask = Task {
            // Debounce so a search isn't sent for every keystroke
            try? await Task.sleep(for: .milliseconds(300))
            guard !Task.isCancelled else { return }

            let results = (try? await service.search(keyword: query)) ?? []

            // A newer keystroke owns the state now
            guard !Task.isCancelled else { return }

            state.results = results
            state.resultsQuery = query
            onResultsUpdated?(results)
        }
    }

    func submit() {
        clear()
    }

    func clear() {
        searchTask?.cancel()
        state.clear()
    }
}
