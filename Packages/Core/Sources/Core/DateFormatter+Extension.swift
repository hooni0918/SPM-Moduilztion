//
//  DateFormatter+Extension.swift
//  Core
//
//  Created by 이지훈 on 5/27/26.
//

import Foundation

/// 날씨 앱 전용 DateFormatter 확장.
/// 모듈 간 날짜 표현 일관성을 위해 Core에 한 번만 정의한다.
public extension DateFormatter {

    /// 5일 예보 카드용: "월 dd" 형식 (e.g. "5월 27")
    static let forecastDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ko_KR")
        formatter.dateFormat = "M월 dd"
        return formatter
    }()

    /// 현재 날씨 상세용: "yyyy년 M월 dd일 HH:mm" (e.g. "2024년 5월 27일 14:30")
    static let currentWeatherFull: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ko_KR")
        formatter.dateFormat = "yyyy년 M월 dd일 HH:mm"
        return formatter
    }()
}

public extension Date {
    /// 예보 카드 레이블 문자열 반환.
    func forecastLabel() -> String {
        DateFormatter.forecastDate.string(from: self)
    }
}
