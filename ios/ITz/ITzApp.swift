import SwiftUI

@main
struct ITzApp: App {
    @StateObject private var session = TelegramSession()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(session)
                .task { await session.start() }
        }
    }
}
