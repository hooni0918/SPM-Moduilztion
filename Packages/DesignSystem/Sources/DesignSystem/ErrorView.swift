import SwiftUI

/// 에러 상태 뷰
public struct ErrorView: View {
    public let message: String
    public let retryAction: () -> Void

    public init(message: String, retryAction: @escaping () -> Void) {
        self.message = message
        self.retryAction = retryAction
    }

    public var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 48))
                .foregroundStyle(Color.yellow)

            Text(message)
                .font(.weatherDescription)
                .foregroundStyle(Color.weatherText)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            Button("다시 시도") {
                retryAction()
            }
            .buttonStyle(.bordered)
            .tint(.white)
        }
    }
}
