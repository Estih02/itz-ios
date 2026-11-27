import SwiftUI

enum ITzLaunchStage {
    case splash, onboarding, auth, main
}

enum ITzTab: String, CaseIterable, Identifiable {
    case chats, contacts, ai, bots, settings

    var id: String { rawValue }

    var title: String {
        switch self {
        case .chats: return "Chats"
        case .contacts: return "Contacts"
        case .ai: return "AI"
        case .bots: return "Bots"
        case .settings: return "Settings"
        }
    }

    var icon: String {
        switch self {
        case .chats: return "bubble.left.and.bubble.right.fill"
        case .contacts: return "person.2.fill"
        case .ai: return "sparkles"
        case .bots: return "square.grid.2x2.fill"
        case .settings: return "gearshape.fill"
        }
    }
}

enum ITzRoute: Hashable {
    case chat(MockChat)
    case media(MockChat)
    case botChat(MockBot)
    case profile
    case premium
    case saved
    case search
    case folders
    case aiAssistant
    case photoStudio
    case voiceAI
    case botMarketplace
}

struct ITzRootView: View {
    @State private var stage: ITzLaunchStage = .splash
    @State private var tab: ITzTab = .chats

    var body: some View {
        ZStack {
            switch stage {
            case .splash:
                ITzSplashView {
                    withAnimation(.easeInOut(duration: 0.35)) { stage = .onboarding }
                }
            case .onboarding:
                ITzOnboardingView {
                    withAnimation(.easeInOut(duration: 0.35)) { stage = .auth }
                }
            case .auth:
                ITzAuthFlowView {
                    withAnimation(.easeInOut(duration: 0.35)) { stage = .main }
                }
            case .main:
                mainTabs
            }
        }
        .preferredColorScheme(.dark)
    }

    private var mainTabs: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch tab {
                case .chats:
                    NavigationStack { ChatListScreen() }
                case .contacts:
                    NavigationStack { ContactsScreen() }
                case .ai:
                    NavigationStack { AIAssistantScreen() }
                case .bots:
                    NavigationStack { BotMarketplaceScreen() }
                case .settings:
                    NavigationStack { SettingsScreen() }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            ITzTabBar(selection: $tab)
        }
        .itzScreen()
    }
}

struct ITzTabBar: View {
    @Binding var selection: ITzTab

    var body: some View {
        HStack(spacing: 0) {
            ForEach(ITzTab.allCases) { item in
                Button {
                    ITzHaptic.select()
                    withAnimation(.spring(response: 0.32, dampingFraction: 0.86)) {
                        selection = item
                    }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: item.icon)
                            .font(.system(size: 18, weight: .semibold))
                        Text(item.title)
                            .font(.system(size: 9.5, weight: .semibold))
                    }
                    .foregroundStyle(selection == item ? ITz.primarySoft : ITz.textTertiary)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 11)
                    .padding(.bottom, 7)
                    .background {
                        if selection == item {
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(ITz.primary.opacity(0.10))
                                .padding(.horizontal, 7)
                        }
                    }
                }
                .buttonStyle(.plain)
                .accessibilityLabel(item.title)
            }
        }
        .padding(.horizontal, 8)
        .padding(.bottom, 2)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(ITz.hairline, lineWidth: 1)
        )
        .padding(.horizontal, 14)
        .padding(.bottom, 4)
    }
}

extension View {
    /// Every stack shares one destination table, so a route works from any tab.
    func itzDestinations() -> some View {
        navigationDestination(for: ITzRoute.self) { route in
            switch route {
            case .chat(let chat): ChatDetailScreen(chat: chat)
            case .media(let chat): MediaGalleryScreen(chat: chat)
            case .botChat(let bot): BotChatScreen(bot: bot)
            case .profile: ProfileScreen()
            case .premium: PremiumScreen()
            case .saved: SavedMessagesScreen()
            case .search: SearchScreen()
            case .folders: ChatFoldersScreen()
            case .aiAssistant: AIAssistantScreen()
            case .photoStudio: PhotoStudioScreen()
            case .voiceAI: VoiceAIScreen()
            case .botMarketplace: BotMarketplaceScreen()
            }
        }
    }
}
