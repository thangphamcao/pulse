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

    var isLoading = false

    var isFocused = false

    var hasSubmitted = false

    var isSearching: Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    func clear() {
        text = ""
        results = []
        hasSubmitted = false
        isLoading = false
    }
}
