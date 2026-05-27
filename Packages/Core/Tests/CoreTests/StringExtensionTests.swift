//
//  StringExtensionTests.swift
//  CoreTests
//
//  Created by 이지훈 on 5/27/26.
//

import Testing
@testable import Core

@Suite("String+Extension")
struct StringExtensionTests {

    // MARK: - happy path

    @Test("trimmed: 앞뒤 공백 제거")
    func trimmed_removesLeadingAndTrailingSpaces() {
        let input = "  Seoul  "
        #expect(input.trimmed == "Seoul")
    }

    @Test("isValidCityQuery: 2자 이상은 유효")
    func isValidCityQuery_twoOrMoreChars_returnsTrue() {
        #expect("Se".isValidCityQuery == true)
        #expect("Seoul".isValidCityQuery == true)
        #expect("서울".isValidCityQuery == true)
    }

    @Test("nilIfEmpty: 내용 있는 문자열은 self 반환")
    func nilIfEmpty_nonEmpty_returnsSelf() {
        let result = "Seoul".nilIfEmpty
        #expect(result == "Seoul")
    }

    // MARK: - failure path

    @Test("isValidCityQuery: 1자 이하는 무효")
    func isValidCityQuery_oneChar_returnsFalse() {
        #expect("S".isValidCityQuery == false)
        #expect("".isValidCityQuery == false)
    }

    @Test("nilIfEmpty: 공백만 있는 문자열은 nil 반환")
    func nilIfEmpty_whitespaceOnly_returnsNil() {
        let result = "   ".nilIfEmpty
        #expect(result == nil)
    }

    @Test("trimmed: 빈 문자열은 그대로 빈 문자열")
    func trimmed_emptyString_remainsEmpty() {
        #expect("".trimmed == "")
    }
}
