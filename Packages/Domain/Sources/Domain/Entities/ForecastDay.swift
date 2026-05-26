import Foundation

/// 하루 예보 엔티티
public struct ForecastDay: Sendable, Equatable, Identifiable {
    public var id: Date { date }

    /// 예보 날짜
    public let date: Date
    /// 최고 기온 (섭씨)
    public let highTemperature: Double
    /// 최저 기온 (섭씨)
    public let lowTemperature: Double
    /// 날씨 아이콘 코드
    public let iconCode: String
    /// 날씨 설명
    public let description: String

    public init(
        date: Date,
        highTemperature: Double,
        lowTemperature: Double,
        iconCode: String,
        description: String
    ) {
        self.date = date
        self.highTemperature = highTemperature
        self.lowTemperature = lowTemperature
        self.iconCode = iconCode
        self.description = description
    }
}
