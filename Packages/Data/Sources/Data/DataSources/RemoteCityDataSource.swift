import Foundation
import Core
import Networking

/// 원격 OpenWeatherMap Geocoding API를 통한 도시 검색 데이터 소스 구현체
/// 실제 앱에서 사용되는 CityDataSource 구현
public struct RemoteCityDataSource: CityDataSource {
    private let httpClient: any HTTPClientProtocol
    private let apiKey: String
    private let baseURL = "https://api.openweathermap.org"
    private let decoder = JSONDecoder.openWeatherMap

    public init(httpClient: any HTTPClientProtocol, apiKey: String) {
        self.httpClient = httpClient
        self.apiKey = apiKey
    }

    public func fetchCities(query: String) async throws -> CityResponseDTO {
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
            return try decoder.decode(CityResponseDTO.self, from: data)
        } catch {
            throw AppError.parsingError(error.localizedDescription)
        }
    }
}
