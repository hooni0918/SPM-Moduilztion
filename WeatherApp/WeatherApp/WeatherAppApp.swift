import SwiftUI
import FeatureSearch
import FeatureWeather
import Domain
import Data
import Networking
import Core

/// 앱 진입점 및 Composition Root
/// 수동 의존성 주입(Manual DI)을 통해 모든 의존성을 최상위에서 조립합니다.
@main
struct WeatherAppApp: App {
    /// API 키는 Secrets.xcconfig → Info.plist를 통해 주입됩니다
    private let apiKey: String = {
        Bundle.main.object(forInfoDictionaryKey: "OPENWEATHERMAP_API_KEY") as? String ?? ""
    }()

    var body: some Scene {
        WindowGroup {
            AppCompositionRoot(apiKey: apiKey)
        }
    }
}

/// Composition Root - 의존성 그래프를 조립하는 최상위 뷰
/// Clean Architecture에서 Composition Root는 모든 구현체를 알고 있는 유일한 장소입니다.
struct AppCompositionRoot: View {
    let apiKey: String

    // MARK: - Composition Root (Manual DI)
    // 1. Infrastructure layer
    private var httpClient: HTTPClient { HTTPClient() }

    // 2. Data layer
    private var weatherRepository: WeatherRepositoryImpl {
        WeatherRepositoryImpl(httpClient: httpClient, apiKey: apiKey)
    }

    // 3. Domain layer (Use Cases)
    private var searchCityUseCase: SearchCityUseCase {
        SearchCityUseCase(repository: weatherRepository)
    }

    private var fetchWeatherUseCase: FetchWeatherUseCase {
        FetchWeatherUseCase(repository: weatherRepository)
    }

    // 4. Presentation layer (ViewModels)
    @State private var searchViewModel: SearchViewModel

    init(apiKey: String) {
        self.apiKey = apiKey
        let httpClient = HTTPClient()
        let repository = WeatherRepositoryImpl(httpClient: httpClient, apiKey: apiKey)
        let searchUseCase = SearchCityUseCase(repository: repository)
        self._searchViewModel = State(initialValue: SearchViewModel(searchUseCase: searchUseCase))
    }

    var body: some View {
        if apiKey.isEmpty {
            apiKeyMissingView
        } else {
            mainNavigationView
        }
    }

    private var apiKeyMissingView: some View {
        VStack(spacing: 20) {
            Image(systemName: "key.fill")
                .font(.system(size: 60))
                .foregroundStyle(.orange)
            Text("API 키가 설정되지 않았습니다")
                .font(.title2)
            Text("Secrets.xcconfig에 OPENWEATHERMAP_API_KEY를 설정하세요.")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding()
        }
    }

    private var mainNavigationView: some View {
        NavigationStack {
            SearchView(viewModel: searchViewModel) { city in
                // Navigation to WeatherView is handled here
                // This demonstrates the Composition Root assembling the navigation
            }
        }
    }
}
