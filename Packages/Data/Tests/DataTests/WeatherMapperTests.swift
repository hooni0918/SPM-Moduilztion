import Testing
@testable import Data
import Foundation

/// WeatherMapper 테스트
@Suite("WeatherMapper 테스트")
struct WeatherMapperTests {

    /// 해피패스: CurrentWeatherResponseDTO가 올바르게 Domain 엔티티로 매핑되는지 확인
    @Test("CurrentWeatherResponseDTO가 CurrentWeather 엔티티로 올바르게 매핑되어야 함")
    func currentWeatherDTOMapsToEntity() {
        let dto = CurrentWeatherResponseDTO(
            weather: [
                CurrentWeatherResponseDTO.WeatherConditionDTO(
                    id: 800,
                    main: "Clear",
                    description: "맑은 하늘",
                    icon: "01d"
                )
            ],
            main: CurrentWeatherResponseDTO.MainWeatherDTO(
                temp: 20.5,
                feelsLike: 18.3,
                tempMin: 17.0,
                tempMax: 22.0
            ),
            name: "Seoul"
        )

        let mapper = WeatherMapper()
        let entity = mapper.map(dto)

        #expect(entity.cityName == "Seoul")
        #expect(entity.temperature == 20.5)
        #expect(entity.iconCode == "01d")
        #expect(entity.description == "맑은 하늘")
    }

    /// 엣지 케이스: weather 배열이 비어있으면 기본값이 사용되는지 확인
    @Test("weather 배열이 빈 경우 기본값으로 매핑되어야 함")
    func emptyWeatherArrayUsesDefaults() {
        let dto = CurrentWeatherResponseDTO(
            weather: [],
            main: CurrentWeatherResponseDTO.MainWeatherDTO(
                temp: 15.0,
                feelsLike: 13.0,
                tempMin: 12.0,
                tempMax: 17.0
            ),
            name: "Busan"
        )

        let mapper = WeatherMapper()
        let entity = mapper.map(dto)

        #expect(entity.cityName == "Busan")
        #expect(entity.iconCode == "")
        #expect(entity.description == "")
    }
}
