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
}
