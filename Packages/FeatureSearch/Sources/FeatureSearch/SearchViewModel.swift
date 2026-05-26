import Foundation
import SwiftUI
import Core
import Domain

/// 도시 검색 화면의 ViewModel
/// @Observable + MainActor를 사용한 UI 상태 관리
@MainActor
@Observable
public final class SearchViewModel {
    // MARK: - Published State
    public var searchQuery: String = ""
    public var searchResults: [City] = []
    public var isLoading: Bool = false
    public var errorMessage: String? = nil

    // MARK: - Dependencies
    private let searchUseCase: SearchCityUseCase
    private var searchTask: Task<Void, Never>?

    public init(searchUseCase: SearchCityUseCase) {
        self.searchUseCase = searchUseCase
    }

    // MARK: - Actions

    /// 검색어 변경 시 호출 (디바운스 적용)
    public func onQueryChanged(_ query: String) {
        searchTask?.cancel()
        searchTask = Task {
            try? await Task.sleep(for: .milliseconds(300))
            guard !Task.isCancelled else { return }
            await performSearch(query: query)
        }
    }

    /// 검색 수행
    private func performSearch(query: String) async {
        guard query.count >= 2 else {
            searchResults = []
            return
        }

        isLoading = true
        errorMessage = nil

        do {
            searchResults = try await searchUseCase.execute(query: query)
        } catch let error as AppError {
            errorMessage = error.errorDescription
            searchResults = []
        } catch {
            errorMessage = error.localizedDescription
            searchResults = []
        }

        isLoading = false
    }

    /// 검색 초기화
    public func clearSearch() {
        searchQuery = ""
        searchResults = []
        errorMessage = nil
        searchTask?.cancel()
    }
}
