import Foundation

/// OpenWeatherMap 5일 예보 API 응답 DTO
/// API 엔드포인트: GET https://api.openweathermap.org/data/2.5/forecast
public struct ForecastResponseDTO: Decodable, Sendable {
    public let list: [ForecastItemDTO]
    public let city: ForecastCityDTO

    public struct ForecastItemDTO: Decodable, Sendable {
        public let dt: TimeInterval
        public let main: MainDTO
        public let weather: [WeatherDTO]
        public let dtTxt: String

        enum CodingKeys: String, CodingKey {
            case dt
            case main
            case weather
            case dtTxt = "dt_txt"
        }

        public struct MainDTO: Decodable, Sendable {
            public let temp: Double
            public let tempMin: Double
            public let tempMax: Double

            enum CodingKeys: String, CodingKey {
                case temp
                case tempMin = "temp_min"
                case tempMax = "temp_max"
            }
        }

        public struct WeatherDTO: Decodable, Sendable {
            public let icon: String
            public let description: String
        }
    }

    public struct ForecastCityDTO: Decodable, Sendable {
        public let name: String
        public let country: String
    }
}
