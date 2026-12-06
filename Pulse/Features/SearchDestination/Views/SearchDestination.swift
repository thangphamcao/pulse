import SwiftUI
import MapKit

struct SearchDestination: View {
    @Environment(AppRouter.self) private var router
    @Environment(TrackingFlowViewModel.self) private var viewModel
    
    var body: some View {
        @Bindable var searchState = viewModel.destinationSearch.state
        let isSearching = searchState.isSearching
        let results = searchState.results
        
        VStack(spacing: 24) {
            
            SearchView(
                text: $searchState.text,
                submitLabel: .search,
                onSubmit: {
                    viewModel.mapState.destination = nil
                    viewModel.destinationSearch.submit()
                    router.tracking.goBack()
                }
            )
            .onChange(of: searchState.text) { _, newValue in
                viewModel.destinationSearch.updateText(newValue)
            }
            
            
            if !isSearching {
                ScrollView {
                    searchPromptSection
                }
                .scrollIndicators(.hidden)

            } else if !results.isEmpty {
                // Keep the previous results while the next ones load,
                // so the list doesn't flash empty on every keystroke.
                ScrollView {
                    if searchState.isAwaitingResults {
                        ProgressView()
                            .frame(maxWidth: .infinity)
                            .padding(.bottom, 8)
                    }
                    searchResultSection
                }
                .scrollIndicators(.hidden)
                .scrollDismissesKeyboard(.immediately)

            } else if searchState.isAwaitingResults {
                ProgressView("Searching...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

            } else {
                ContentUnavailableView.search(text: searchState.query)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .padding(.horizontal)
        .safeAreaPadding(.top)
        .safeAreaPadding(.bottom)
        .navigationTitle("Destination")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Close", systemImage: "xmark.circle.fill") {
                    router.tracking.goBack()
                }
                .foregroundStyle(.secondary)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: isSearching)
    }
}

private extension SearchDestination {
    
    @ViewBuilder
    var searchResultSection: some View {
        let results = viewModel.destinationSearch.state.results

        LazyVStack(alignment: .leading, spacing: 16) {
            ForEach(results, id: \.self) { item in
                searchResultRow(item, results: results)
            }
        }
        .padding()
        .background(Color.theme.card)
        .clipShape(.rect(cornerRadius: 16))
    }

    @ViewBuilder
    private func searchResultRow(
        _ item: MKMapItem,
        results: [MKMapItem]
    ) -> some View {

        Button {
            viewModel.selectDestination(item)
            viewModel.destinationSearch.clear()
            router.tracking.goBack()
        } label: {
            SearchResultRow(
                item: item,
                showsDivider: item != results.last,
                title: { place in
                    place.name ?? "Unknown"
                },
                subtitle: { place in
                    place.address?.fullAddress ?? ""
                }
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
    
    var searchPromptSection: some View {
        VStack(spacing: 24) {
            Spacer()
                .frame(height: 40)
            
            Image(systemName: "map")
                .font(.system(size: 48))
                .foregroundStyle(Color.secondary.opacity(0.5))
            
            Text("Search for a destination")
                .font(.title3.weight(.semibold))
                .foregroundStyle(.secondary)
            
            Text("Find parks, landmarks, or any place\nyou'd like to run to.")
                .font(.subheadline)
                .foregroundStyle(Color.secondary.opacity(0.7))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    SearchDestination().environment(AppRouter())
}
