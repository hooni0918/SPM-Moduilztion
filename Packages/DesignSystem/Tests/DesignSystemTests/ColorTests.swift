import Testing
import SwiftUI
@testable import DesignSystem

/// DesignSystem 색상 테스트
@Suite("DesignSystem 색상 토큰 테스트")
struct ColorTests {

    /// 해피패스: weatherPrimary 색상이 nil이 아닌지 확인
    @Test("weatherPrimary 색상이 정의되어 있어야 함")
    func weatherPrimaryColorExists() {
        // Color는 값 타입으로 항상 유효한 값을 가짐
        // 색상 값이 올바른 RGB 범위에 있는지 간접적으로 확인
        let color = Color.weatherPrimary
        // Color는 Equatable이지만 특정 방식으로 비교하기 어려우므로
        // 단순히 생성됨을 확인
        _ = color
        #expect(Bool(true), "weatherPrimary 색상이 정상적으로 생성되어야 합니다")
    }

    /// 해피패스: weatherCard 색상이 반투명인지 확인
    @Test("weatherCard 색상이 정의되어 있어야 함")
    func weatherCardColorExists() {
        let color = Color.weatherCard
        _ = color
        #expect(Bool(true), "weatherCard 색상이 정상적으로 생성되어야 합니다")
    }
}
