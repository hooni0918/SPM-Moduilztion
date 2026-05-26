import Foundation

public extension JSONDecoder {
    /// OpenWeatherMap API 응답에 최적화된 JSONDecoder
    static var openWeatherMap: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .secondsSince1970
        return decoder
    }
}
