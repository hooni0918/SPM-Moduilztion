import SwiftUI
import Domain
import DesignSystem

/// 날씨 상세 화면
public struct WeatherView: View {
    @State private var viewModel: WeatherViewModel

    public init(viewModel: WeatherViewModel) {
        self._viewModel = State(initialValue: viewModel)
    }

    public var body: some View {
        ZStack {
            LinearGradient(
                colors: [.weatherPrimary, .weatherSecondary],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            switch viewModel.state {
            case .idle, .loading:
                LoadingView()
            case .loaded(let weather, let forecast):
                weatherContent(weather: weather, forecast: forecast)
            case .error(let message):
                ErrorView(message: message) {
                    Task { await viewModel.loadWeather() }
                }
            }
        }
        .navigationTitle(viewModel.city.name)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.large)
        #endif
        .task {
            await viewModel.loadWeather()
        }
    }

    // MARK: - Content Views

    private func weatherContent(weather: CurrentWeather, forecast: [ForecastDay]) -> some View {
        ScrollView {
            VStack(spacing: 16) {
                currentWeatherSection(weather)
                forecastSection(forecast: forecast)
            }
            .padding()
        }
    }

    private func currentWeatherSection(_ weather: CurrentWeather) -> some View {
        WeatherCard {
            VStack(spacing: 8) {
                Text(weather.cityName)
                    .font(.title2)
                    .foregroundStyle(Color.weatherText)

                Text("\(Int(weather.temperature))°")
                    .font(.temperatureLarge)
                    .foregroundStyle(Color.weatherText)

                Text(weather.description)
                    .font(.weatherDescription)
                    .foregroundStyle(Color.weatherSubtext)

                HStack(spacing: 16) {
                    Label("\(Int(weather.tempMax))°", systemImage: "arrow.up")
                    Label("\(Int(weather.tempMin))°", systemImage: "arrow.down")
                }
                .font(.forecastDate)
                .foregroundStyle(Color.weatherSubtext)
            }
            .frame(maxWidth: .infinity)
        }
    }

    private func forecastSection(forecast: [ForecastDay]) -> some View {
        WeatherCard {
            VStack(spacing: 12) {
                ForEach(forecast) { day in
                    forecastRow(day)
                    if day.id != forecast.last?.id {
                        Divider().background(Color.weatherSubtext)
                    }
                }
            }
        }
    }

    private func forecastRow(_ day: ForecastDay) -> some View {
        HStack {
            Text(day.date, format: .dateTime.weekday(.wide))
                .font(.forecastDate)
                .foregroundStyle(Color.weatherText)
                .frame(width: 80, alignment: .leading)

            Spacer()

            Text("\(Int(day.highTemperature))° / \(Int(day.lowTemperature))°")
                .font(.forecastDate)
                .foregroundStyle(Color.weatherSubtext)
        }
    }
}
