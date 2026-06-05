//
//  ErrorView.swift
//  DesignSystem
//
//  Created by 이지훈 on 5/27/26.
//

import SwiftUI

/// 에러 상태를 표시하는 공통 컴포넌트.
public struct ErrorView: View {
    private let message: String
    private let onRetry: (() -> Void)?

    public init(message: String, onRetry: (() -> Void)? = nil) {
        self.message = message
        self.onRetry = onRetry
    }

    public var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 40))
                .foregroundStyle(.orange)

            Text(message)
                .font(WeatherTypography.description)
                .foregroundStyle(WeatherColors.fallbackPrimary)
                .multilineTextAlignment(.center)

            if let retry = onRetry {
                Button("다시 시도", action: retry)
                    .buttonStyle(.borderedProminent)
            }
        }
        .padding()
    }
}
