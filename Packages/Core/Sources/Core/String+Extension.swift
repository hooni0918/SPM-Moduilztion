//
//  String+Extension.swift
//  Core
//
//  Created by 이지훈 on 5/27/26.
//

import Foundation

public extension String {

    /// 앞뒤 공백과 개행을 제거한 문자열 반환.
    var trimmed: String {
        trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// 공백 제거 후 비어 있으면 `nil`, 아니면 `self` 반환.
    var nilIfEmpty: String? {
        let t = trimmed
        return t.isEmpty ? nil : t
    }

    /// 도시명 검색에서 사용하는 최소 글자 수 검증 (2자 이상).
    var isValidCityQuery: Bool {
        trimmed.count >= 2
    }
}
