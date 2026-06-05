//
//  SearchViewModel.swift
//  FeatureSearch
//
//  Created by 이지훈 on 5/27/26.
//

import Foundation
import Observation
import Domain

/// 도시 검색 화면의 상태와 로직을 담당하는 ViewModel.
/// `@Observable` + `@MainActor`로 Swift 6 strict concurrency를 준수한다.
@MainActor
@Observable
public final class SearchViewModel {

    // MARK: - State

    /// 사용자 입력 텍스트.
    public var query: String = ""

    /// 검색 결과로 선택된 도시명.
    public var selectedCity: String?

    /// 로딩 중 여부.
    public var isLoading: Bool = false

    /// 에러 메시지 (nil이면 에러 없음).
    public var errorMessage: String?

    // MARK: - Dependencies (프로토콜 타입으로만 참조)

    private let fetchCurrentWeather: FetchCurrentWeatherUseCase

    public init(fetchCurrentWeather: FetchCurrentWeatherUseCase) {
        self.fetchCurrentWeather = fetchCurrentWeather
    }

    // MARK: - Derived state

    /// 현재 입력이 검색 가능한 도시명인지 여부.
    /// 도메인 규칙(`CityName` 생성 가능 여부)을 단일 진실의 원천으로 재사용한다 — UI 버튼 활성화에 사용.
    public var canSubmit: Bool {
        (try? CityName(query)) != nil
    }

    // MARK: - Actions

    /// 현재 쿼리로 날씨를 조회한다.
    public func search() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            // 검증은 UseCase 내부의 CityName 생성이 담당한다.
            let weather = try await fetchCurrentWeather.execute(cityName: query)
            selectedCity = weather.city.value
        } catch let error as DomainError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = DomainError.weatherUnavailable(reason: error.localizedDescription).errorDescription
        }
    }

    /// 검색어를 초기화한다.
    public func clear() {
        query = ""
        selectedCity = nil
        errorMessage = nil
    }
}
