import Foundation

/// OpenWeatherMap 현재 날씨 API 응답 DTO
public struct CurrentWeatherResponseDTO: Decodable, Sendable {
    public let weather: [WeatherConditionDTO]
    public let main: MainWeatherDTO
    public let name: String

    public init(weather: [WeatherConditionDTO], main: MainWeatherDTO, name: String) {
        self.weather = weather
        self.main = main
        self.name = name
    }

    public struct WeatherConditionDTO: Decodable, Sendable {
        public let id: Int
        public let main: String
        public let description: String
        public let icon: String

        public init(id: Int, main: String, description: String, icon: String) {
            self.id = id
            self.main = main
            self.description = description
            self.icon = icon
        }
    }

    public struct MainWeatherDTO: Decodable, Sendable {
        public let temp: Double
        public let feelsLike: Double
        public let tempMin: Double
        public let tempMax: Double

        public init(temp: Double, feelsLike: Double, tempMin: Double, tempMax: Double) {
            self.temp = temp
            self.feelsLike = feelsLike
            self.tempMin = tempMin
            self.tempMax = tempMax
        }

        enum CodingKeys: String, CodingKey {
            case temp
            case feelsLike = "feels_like"
            case tempMin = "temp_min"
            case tempMax = "temp_max"
        }
    }
}
