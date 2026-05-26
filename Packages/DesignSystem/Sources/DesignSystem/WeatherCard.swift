import SwiftUI

/// 날씨 정보 카드 뷰 컴포넌트
public struct WeatherCard<Content: View>: View {
    private let content: Content

    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        content
            .padding()
            .background(Color.weatherCard)
            .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

#Preview {
    WeatherCard {
        Text("날씨 카드")
            .foregroundStyle(Color.weatherText)
    }
    .padding()
    .background(Color.weatherPrimary)
}
