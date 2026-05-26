import Foundation
import Domain

/// 날씨 DTO → Domain 엔티티 변환 매퍼
public struct WeatherMapper: Sendable {
    public init() {}

    /// CurrentWeatherResponseDTO를 CurrentWeather 엔티티로 변환
    public func map(_ dto: CurrentWeatherResponseDTO) -> Domain.CurrentWeather {
        let condition = dto.weather.first
        return Domain.CurrentWeather(
            temperature: dto.main.temp,
            feelsLike: dto.main.feelsLike,
            tempMax: dto.main.tempMax,
            tempMin: dto.main.tempMin,
            description: condition?.description ?? "",
            iconCode: condition?.icon ?? "",
            cityName: dto.name
        )
    }

    /// ForecastResponseDTO를 ForecastDay 배열로 변환
    /// OpenWeatherMap은 3시간 간격 데이터를 반환하므로 하루 단위로 집계
    public func map(_ dto: ForecastResponseDTO) -> [Domain.ForecastDay] {
        let calendar = Calendar.current
        var dayMap: [DateComponents: (temps: [Double], minTemps: [Double], maxTemps: [Double], icon: String, description: String)] = [:]

        for item in dto.list {
            let date = Date(timeIntervalSince1970: item.dt)
            let components = calendar.dateComponents([.year, .month, .day], from: date)

            let temp = item.main.temp
            let icon = item.weather.first?.icon ?? ""
            let desc = item.weather.first?.description ?? ""

            if var existing = dayMap[components] {
                existing.temps.append(temp)
                existing.minTemps.append(item.main.tempMin)
                existing.maxTemps.append(item.main.tempMax)
                dayMap[components] = existing
            } else {
                dayMap[components] = ([temp], [item.main.tempMin], [item.main.tempMax], icon, desc)
            }
        }

        return dayMap.compactMap { components, data in
            guard let date = calendar.date(from: components) else { return nil }
            return Domain.ForecastDay(
                date: date,
                highTemperature: data.maxTemps.max() ?? 0,
                lowTemperature: data.minTemps.min() ?? 0,
                iconCode: data.icon,
                description: data.description
            )
        }.sorted { $0.date < $1.date }
    }
}
