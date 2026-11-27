import SwiftUI

struct RootView: View {
    @EnvironmentObject private var session: TelegramSession

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            content
                .frame(maxWidth: 520)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .preferredColorScheme(.dark)
    }

    @ViewBuilder
    private var content: some View {
        switch session.stage {
        case .starting:
            ProgressView().tint(.purple)

        case .needPhone, .needCode, .needPassword:
            LoginView()

        case .ready:
            ReadyView()

        case .failed(let message):
            VStack(spacing: 12) {
                Text("TDLib could not start")
                    .font(.headline)
                    .foregroundStyle(.white)
                Text(message)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(24)
        }
    }
}
