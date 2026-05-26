import SwiftUI

/// 로딩 상태 뷰
public struct LoadingView: View {
    public init() {}

    public var body: some View {
        VStack(spacing: 16) {
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: .weatherText))
                .scaleEffect(1.5)
            Text("날씨 정보를 불러오는 중...")
                .font(.weatherDescription)
                .foregroundStyle(Color.weatherSubtext)
        }
    }
}
