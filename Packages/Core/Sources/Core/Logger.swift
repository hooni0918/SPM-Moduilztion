import Foundation
import os

/// 앱 전역 로거
/// OSLog를 활용한 구조화된 로깅
public struct AppLogger: Sendable {
    private let logger: Logger

    public init(subsystem: String = Bundle.main.bundleIdentifier ?? "WeatherApp",
                category: String) {
        self.logger = Logger(subsystem: subsystem, category: category)
    }

    public func debug(_ message: String) {
        logger.debug("\(message)")
    }

    public func info(_ message: String) {
        logger.info("\(message)")
    }

    public func error(_ message: String) {
        logger.error("\(message)")
    }
}
