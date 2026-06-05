//
//  ContentView.swift
//  WeatherApp
//
//  Created by 이지훈 on 5/27/26.
//

import SwiftUI
import FeatureSearch
import FeatureWeather
import Domain

/// 앱 루트 뷰: 검색 탭과 날씨 탭을 TabView로 구성한다.
struct ContentView: View {
    private let dependencies: AppDependencies

    @State private var selectedCity: String = "Seoul"
    @State private var searchViewModel: SearchViewModel
    @State private var weatherViewModel: WeatherViewModel

    init(dependencies: AppDependencies) {
        self.dependencies = dependencies

        // ViewModel에 UseCase 주입 (Composition Root에서 수행)
        let searchVM = SearchViewModel(
            fetchCurrentWeather: dependencies.fetchCurrentWeather
        )
        let weatherVM = WeatherViewModel(
            cityName: "Seoul",
            fetchCurrentWeather: dependencies.fetchCurrentWeather,
            fetchForecast: dependencies.fetchForecast
        )
        _searchViewModel = State(initialValue: searchVM)
        _weatherViewModel = State(initialValue: weatherVM)
    }

    var body: some View {
        TabView {
            NavigationStack {
                SearchView(viewModel: searchViewModel)
                    .navigationTitle("도시 검색")
                    .navigationBarTitleDisplayMode(.inline)
            }
            .tabItem {
                Label("검색", systemImage: "magnifyingglass")
            }

            NavigationStack {
                WeatherRootView(viewModel: weatherViewModel)
                    .navigationTitle(weatherViewModel.cityName)
                    .navigationBarTitleDisplayMode(.inline)
            }
            .tabItem {
                Label("날씨", systemImage: "cloud.sun.fill")
            }
        }
        .onChange(of: searchViewModel.selectedCity) { _, newCity in
            guard let city = newCity else { return }
            Task {
                await weatherViewModel.switchCity(to: city)
            }
        }
    }
}
