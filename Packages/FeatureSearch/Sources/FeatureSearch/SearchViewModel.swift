import Foundation
import SwiftUI
import Core
import Domain

// MARK: - ViewState 열거형

/// 검색 화면의 UI 상태를 나타내는 열거형
/// Clean Architecture Presentation 레이어의 상태 머신
public enum SearchViewState: Equatable {
    /// 초기 상태 (검색 전)
    case idle
    /// 검색 진행 중
    case loading
    /// 검색 완료 - 도시 목록 포함
    case loaded([City])
    /// 오류 발생 - 오류 메시지 포함
    case error(String)

    public static func == (lhs: SearchViewState, rhs: SearchViewState) -> Bool {
        switch (lhs, rhs) {
        case (.idle, .idle): return true
        case (.loading, .loading): return true
        case (.loaded(let a), .loaded(let b)): return a == b
        case (.error(let a), .error(let b)): return a == b
        default: return false
        }
    }
}

// MARK: - SearchViewModel

/// 도시 검색 화면의 ViewModel
/// @Observable + MainActor를 사용한 UI 상태 관리
/// SearchViewModelRepresentable 프로토콜을 채택하여 테스트 가능한 인터페이스 제공
@MainActor
@Observable
public final class SearchViewModel: SearchViewModelRepresentable {
    // MARK: - Published State

    /// 현재 검색 상태 (state machine)
    public var state: SearchViewState = .idle

    /// 검색어 (UI 바인딩용)
    public var searchQuery: String = ""

    // MARK: - Derived State (하위 호환)

    /// 현재 검색 결과 목록 (state에서 파생)
    /// SearchViewModelRepresentable 프로토콜 준수를 위한 `results` 프로퍼티
    public var results: [City] {
        if case .loaded(let cities) = state { return cities }
        return []
    }

    /// 하위 호환을 위한 별칭 (SearchView에서 사용)
    public var searchResults: [City] { results }

    /// 로딩 여부 (state에서 파생)
    public var isLoading: Bool {
        state == .loading
    }

    /// 오류 메시지 (state에서 파생)
    public var errorMessage: String? {
        if case .error(let message) = state { return message }
        return nil
    }

    // MARK: - Dependencies
    private let searchUseCase: SearchCityUseCase
    private var searchTask: Task<Void, Never>?

    public init(searchUseCase: SearchCityUseCase) {
        self.searchUseCase = searchUseCase
    }

    // MARK: - Actions

    /// 즉시 검색 수행 (디바운스 없음)
    /// Sub-AC 3: state를 .loading → .loaded([City]) 순으로 전이
    /// - Parameter query: 검색어
    public func search(query: String) async {
        guard query.trimmingCharacters(in: .whitespaces).count >= 2 else {
            state = .idle
            return
        }

        state = .loading

        do {
            let cities = try await searchUseCase.execute(query: query)
            state = .loaded(cities)
        } catch let error as AppError {
            state = .error(error.errorDescription ?? error.localizedDescription)
        } catch {
            state = .error(error.localizedDescription)
        }
    }

    /// 검색어 변경 시 호출 (디바운스 적용)
    public func onQueryChanged(_ query: String) {
        searchTask?.cancel()
        searchTask = Task {
            try? await Task.sleep(for: .milliseconds(300))
            guard !Task.isCancelled else { return }
            await search(query: query)
        }
    }

    /// 검색 초기화
    public func clearSearch() {
        searchQuery = ""
        state = .idle
        searchTask?.cancel()
    }
}
