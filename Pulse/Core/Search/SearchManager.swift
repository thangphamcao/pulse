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
        
        guard state.isSearching else {
            state.results = []
            onResultsUpdated?([])
            return
        }
        
        
        searchTask = Task {
            
            try? await Task.sleep(for: .milliseconds(300))
            
            guard !Task.isCancelled else {
                return
            }
            
            state.isLoading = true
            
            do {
                
                let results = try await service.search(
                    keyword: text
                )
                
                
                guard !Task.isCancelled else {
                    state.isLoading = false
                    return
                }
                
                
                state.results = results
                state.isLoading = false
                
                onResultsUpdated?(results)
                
                
            } catch {
                state.isLoading = false
                state.results = []
                onResultsUpdated?([])
            }
        }
    }
    
    func submit() {
        state.hasSubmitted = true
        clear()
    }
    
    func clear() {
        searchTask?.cancel()
        state.clear()
        state.hasSubmitted = true
    }
}
