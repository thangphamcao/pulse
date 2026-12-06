//
//  SearchState.swift
//  Pulse
//
//  Created by Phạm Cao Thắng on 2/8/26.
//

import SwiftUI

@MainActor
@Observable
final class SearchState<Result> {

    var text = ""

    var results: [Result] = []

    /// The query `results` belong to; nil until a search completes.
    var resultsQuery: String?

    var isFocused = false

    /// `text` without surrounding whitespace, as sent to the search service.
    var query: String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var isSearching: Bool {
        !query.isEmpty
    }

    /// True from the first keystroke until results for the current text
    /// arrive, including the debounce delay, so there's never a gap where
    /// an empty result list is shown.
    var isAwaitingResults: Bool {
        isSearching && resultsQuery != query
    }

    func clear() {
        text = ""
        results = []
        resultsQuery = nil
    }
}
