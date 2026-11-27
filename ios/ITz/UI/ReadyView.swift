import SwiftUI

struct ReadyView: View {
    @EnvironmentObject private var session: TelegramSession

    var body: some View {
        VStack(spacing: 16) {
            Text("Connected")
                .font(.title2.bold())
                .foregroundStyle(.white)

            Text(session.account)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Text("network: \(session.connection)")
                .font(.footnote)
                .foregroundStyle(.secondary)

            Button("Sign out") {
                Task { await session.signOut() }
            }
            .buttonStyle(.bordered)
            .tint(.purple)
        }
        .padding(24)
    }
}
