import SwiftUI
import Domain
import FeatureSearch
import FeatureWeather
import Data
import Networking
import Core

/// 메인 컨텐츠 뷰 - NavigationStack을 통한 화면 전환 관리
struct ContentView: View {
    let apiKey: String
    @State private var selectedCity: City? = nil
    @State private var searchViewModel: SearchViewModel

    init(apiKey: String) {
        self.apiKey = apiKey
        let client = HTTPClient()
        let repo = WeatherRepositoryImpl(httpClient: client, apiKey: apiKey)
        let useCase = SearchCityUseCase(repository: repo)
        self._searchViewModel = State(initialValue: SearchViewModel(searchUseCase: useCase))
    }

    var body: some View {
        NavigationStack {
            SearchView(viewModel: searchViewModel) { city in
                selectedCity = city
            }
            .navigationDestination(item: $selectedCity) { city in
                WeatherView(
                    viewModel: makeWeatherViewModel(for: city)
                )
            }
        }
    }

    private func makeWeatherViewModel(for city: City) -> WeatherViewModel {
        let client = HTTPClient()
        let repo = WeatherRepositoryImpl(httpClient: client, apiKey: apiKey)
        let useCase = FetchWeatherUseCase(repository: repo)
        return WeatherViewModel(city: city, fetchWeatherUseCase: useCase)
    }
}
