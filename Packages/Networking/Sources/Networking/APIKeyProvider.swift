//
//  APIKeyProvider.swift
//  Networking
//
//  Created by 이지훈 on 5/27/26.
//

import Foundation
import Core

/// API 키를 앱 환경(Info.plist 또는 ProcessInfo)에서 읽어오는 유틸리티.
///
/// 우선순위:
///   1. `Bundle.main.infoDictionary["OPENWEATHER_API_KEY"]` — Xcode App 타겟에서 Secrets.xcconfig로 주입
///   2. `ProcessInfo.processInfo.environment["OPENWEATHER_API_KEY"]` — SPM test 환경 지원
public enum APIKeyProvider {
    /// 현재 환경에서 API 키를 반환한다.
    /// - Throws: `WeatherError.missingAPIKey` 키를 찾을 수 없을 때.
    public static func apiKey() throws -> String {
        // 1. Info.plist (App 타겟)
        if let key = Bundle.main.infoDictionary?["OPENWEATHER_API_KEY"] as? String,
           !key.isEmpty, key != "$(OPENWEATHER_API_KEY)" {
            return key
        }
        // 2. 환경변수 (SPM 테스트 / CI)
        if let key = ProcessInfo.processInfo.environment["OPENWEATHER_API_KEY"],
           !key.isEmpty {
            return key
        }
        throw WeatherError.missingAPIKey
    }
}
