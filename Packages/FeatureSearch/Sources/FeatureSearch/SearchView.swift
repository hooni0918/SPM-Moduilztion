import SwiftUI
import Domain
import DesignSystem

/// 도시 검색 화면
public struct SearchView: View {
    @State private var viewModel: SearchViewModel
    public let onCitySelected: (City) -> Void

    public init(viewModel: SearchViewModel, onCitySelected: @escaping (City) -> Void) {
        self._viewModel = State(initialValue: viewModel)
        self.onCitySelected = onCitySelected
    }

    public var body: some View {
        ZStack {
            LinearGradient(
                colors: [.weatherPrimary, .weatherSecondary],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                searchBarSection
                contentSection
            }
        }
        .navigationTitle("도시 검색")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.large)
        #endif
    }

    // MARK: - Sections

    private var searchBarSection: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(Color.weatherSubtext)
            TextField("도시명을 입력하세요", text: $viewModel.searchQuery)
                .foregroundStyle(Color.weatherText)
                .onChange(of: viewModel.searchQuery) { _, newValue in
                    viewModel.onQueryChanged(newValue)
                }
        }
        .padding()
        .background(Color.weatherCard)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .padding()
    }

    @ViewBuilder
    private var contentSection: some View {
        if viewModel.isLoading {
            LoadingView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if let error = viewModel.errorMessage {
            ErrorView(message: error) {
                viewModel.onQueryChanged(viewModel.searchQuery)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if viewModel.searchResults.isEmpty && viewModel.searchQuery.count >= 2 {
            emptyResultsView
        } else {
            searchResultsList
        }
    }

    private var emptyResultsView: some View {
        VStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 40))
                .foregroundStyle(Color.weatherSubtext)
            Text("검색 결과가 없습니다")
                .font(.weatherDescription)
                .foregroundStyle(Color.weatherSubtext)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var searchResultsList: some View {
        ScrollView {
            LazyVStack(spacing: 8) {
                ForEach(viewModel.searchResults, id: \.name) { city in
                    cityRow(city)
                }
            }
            .padding(.horizontal)
        }
    }

    private func cityRow(_ city: City) -> some View {
        Button {
            onCitySelected(city)
        } label: {
            WeatherCard {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(city.name)
                            .font(.headline)
                            .foregroundStyle(Color.weatherText)
                        Text(city.country)
                            .font(.weatherDescription)
                            .foregroundStyle(Color.weatherSubtext)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .foregroundStyle(Color.weatherSubtext)
                }
            }
        }
    }
}
