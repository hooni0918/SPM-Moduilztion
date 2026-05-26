import Foundation
import Core
import Networking
import Domain

/// WeatherRepository 프로토콜의 실제 구현체
/// Networking 레이어를 통해 OpenWeatherMap API를 호출하고
/// DTO를 Domain 엔티티로 변환합니다.
public final class WeatherRepositoryImpl: WeatherRepository {
    private let httpClient: any HTTPClientProtocol
    private let apiKey: String
    private let baseURL = "https://api.openweathermap.org"
    private let decoder = JSONDecoder.openWeatherMap
    private let cityMapper = CityMapper()
    private let weatherMapper = WeatherMapper()

    public init(httpClient: any HTTPClientProtocol, apiKey: String) {
        self.httpClient = httpClient
        self.apiKey = apiKey
    }

    public func searchCities(query: String) async throws -> [Domain.City] {
        let request = APIRequest(
            baseURL: baseURL,
            path: "/geo/1.0/direct",
            queryItems: [
                URLQueryItem(name: "q", value: query),
                URLQueryItem(name: "limit", value: "5")
            ],
            apiKey: apiKey
        )

        let urlRequest = try request.toURLRequest()
        let (data, _) = try await httpClient.data(for: urlRequest)

        do {
            let dto = try decoder.decode(CityResponseDTO.self, from: data)
            return cityMapper.map(dto)
        } catch {
            throw AppError.parsingError(error.localizedDescription)
        }
    }

    public func fetchCurrentWeather(latitude: Double, longitude: Double) async throws -> Domain.CurrentWeather {
        let request = APIRequest(
            baseURL: baseURL,
            path: "/data/2.5/weather",
            queryItems: [
                URLQueryItem(name: "lat", value: String(latitude)),
                URLQueryItem(name: "lon", value: String(longitude)),
                URLQueryItem(name: "units", value: "metric"),
                URLQueryItem(name: "lang", value: "kr")
            ],
            apiKey: apiKey
        )

        let urlRequest = try request.toURLRequest()
        let (data, _) = try await httpClient.data(for: urlRequest)

        do {
            let dto = try decoder.decode(CurrentWeatherResponseDTO.self, from: data)
            return weatherMapper.map(dto)
        } catch {
            throw AppError.parsingError(error.localizedDescription)
        }
    }

    public func fetchForecast(latitude: Double, longitude: Double) async throws -> [Domain.ForecastDay] {
        let request = APIRequest(
            baseURL: baseURL,
            path: "/data/2.5/forecast",
            queryItems: [
                URLQueryItem(name: "lat", value: String(latitude)),
                URLQueryItem(name: "lon", value: String(longitude)),
                URLQueryItem(name: "units", value: "metric"),
                URLQueryItem(name: "lang", value: "kr")
            ],
            apiKey: apiKey
        )

        let urlRequest = try request.toURLRequest()
        let (data, _) = try await httpClient.data(for: urlRequest)

        do {
            let dto = try decoder.decode(ForecastResponseDTO.self, from: data)
            return weatherMapper.map(dto)
        } catch {
            throw AppError.parsingError(error.localizedDescription)
        }
    }
}
