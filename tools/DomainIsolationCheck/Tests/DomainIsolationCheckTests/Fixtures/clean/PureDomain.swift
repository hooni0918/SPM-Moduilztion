// Fixture: Clean Domain source. Only allowed dependencies (Foundation).
import Foundation

public struct CityName: Equatable, Sendable {
    public let value: String
    public init(_ value: String) { self.value = value }
}
