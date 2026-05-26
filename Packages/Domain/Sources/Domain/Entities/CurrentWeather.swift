import Foundation

/// 현재 날씨 엔티티
public struct CurrentWeather: Sendable, Equatable {
    /// 현재 기온 (섭씨)
    public let temperature: Double
    /// 체감 온도 (섭씨)
    public let feelsLike: Double
    /// 최고 기온 (섭씨)
    public let tempMax: Double
    /// 최저 기온 (섭씨)
    public let tempMin: Double
    /// 날씨 설명 (예: "맑음")
    public let description: String
    /// 날씨 아이콘 코드 (예: "01d")
    public let iconCode: String
    /// 도시명
    public let cityName: String

    public init(
        temperature: Double,
        feelsLike: Double,
        tempMax: Double,
        tempMin: Double,
        description: String,
        iconCode: String,
        cityName: String
    ) {
        self.temperature = temperature
        self.feelsLike = feelsLike
        self.tempMax = tempMax
        self.tempMin = tempMin
        self.description = description
        self.iconCode = iconCode
        self.cityName = cityName
    }

    /// 아이콘 URL 생성
    public var iconURL: URL? {
        URL(string: "https://openweathermap.org/img/wn/\(iconCode)@2x.png")
    }
}
