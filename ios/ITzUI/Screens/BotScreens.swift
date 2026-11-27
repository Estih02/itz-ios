import SwiftUI

// MARK: - Bot marketplace

struct BotMarketplaceScreen: View {
    @State private var query = ""
    @State private var category = "Featured"

    private let categories = ["Featured", "Writing", "Language", "Business", "Creative", "Study"]

    private var bots: [MockBot] {
        var list = ITzMock.bots
        if category != "Featured" { list = list.filter { $0.category == category } }
        if !query.isEmpty {
            list = list.filter { $0.name.localizedCaseInsensitiveContains(query) || $0.tagline.localizedCaseInsensitiveContains(query) }
        }
        return list
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                header
                ITzField(title: "Search", placeholder: "Find a bot", text: $query, icon: "magnifyingglass")
                FlowChips(items: categories) { item in category = item }

                if category == "Featured" && query.isEmpty {
                    ITzSectionHeader(title: "Featured")
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(ITzMock.bots.filter(\.featured)) { bot in
                                NavigationLink(value: ITzRoute.botChat(bot)) {
                                    featuredCard(bot)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }

                ITzSectionHeader(title: "All bots")
                if bots.isEmpty {
                    ITzEmptyState(icon: "square.grid.2x2", title: "No bots here", message: "Try another category or a different search.")
                } else {
                    ForEach(bots) { bot in
                        NavigationLink(value: ITzRoute.botChat(bot)) {
                            botRow(bot)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)
            .padding(.bottom, 110)
        }
        .scrollIndicators(.hidden)
        .itzScreen()
        .toolbar(.hidden, for: .navigationBar)
        .itzDestinations()
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text("Bots")
                .font(ITz.Fonts.display)
                .foregroundStyle(ITz.textPrimary)
            Text("Assistants built for the way you work")
                .font(ITz.Fonts.caption)
                .foregroundStyle(ITz.textTertiary)
        }
    }

    private func featuredCard(_ bot: MockBot) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            ITzAvatar(symbol: bot.symbol, accent: bot.accent, size: 44)
            Text(bot.name)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(ITz.textPrimary)
            Text(bot.tagline)
                .font(.system(size: 11.5))
                .foregroundStyle(ITz.textSecondary)
                .lineLimit(2)
                .frame(height: 32, alignment: .top)
            ITzBadge(text: bot.category)
        }
        .frame(width: 168, alignment: .leading)
        .padding(14)
        .background(ITz.brandSoft, in: RoundedRectangle(cornerRadius: ITz.Radius.lg, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: ITz.Radius.lg, style: .continuous)
                .strokeBorder(ITz.primary.opacity(0.28), lineWidth: 1)
        )
    }

    private func botRow(_ bot: MockBot) -> some View {
        HStack(spacing: 12) {
            ITzAvatar(symbol: bot.symbol, accent: bot.accent, size: 46)
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(bot.name)
                        .font(.system(size: 14.5, weight: .semibold))
                        .foregroundStyle(ITz.textPrimary)
                    Text(bot.handle)
                        .font(.system(size: 11))
                        .foregroundStyle(ITz.textTertiary)
                }
                Text(bot.tagline)
                    .font(ITz.Fonts.caption)
                    .foregroundStyle(ITz.textSecondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 6)
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(ITz.textTertiary)
        }
        .padding(.vertical, 8)
        .contentShape(Rectangle())
    }
}

// MARK: - Bot chat

struct BotChatScreen: View {
    let bot: MockBot
    @State private var draft = ""

    var body: some View {
        VStack(spacing: 0) {
            header
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    ITzCard {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(bot.tagline)
                                .font(ITz.Fonts.body)
                                .foregroundStyle(ITz.textPrimary)
                            HStack(spacing: 8) {
                                ITzBadge(text: bot.category)
                                ITzBadge(text: "Bot", tint: ITz.textSecondary)
                            }
                        }
                    }
                    ForEach(Array(ITzMock.aiTurns.enumerated()), id: \.offset) { _, turn in
                        HStack {
                            if turn.role == "user" { Spacer(minLength: 40) }
                            Text(turn.text)
                                .font(ITz.Fonts.body)
                                .foregroundStyle(turn.role == "user" ? .white : ITz.textPrimary)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 10)
                                .background {
                                    if turn.role == "user" {
                                        ITz.brand
                                    } else {
                                        ITz.elevated
                                    }
                                }
                                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                            if turn.role != "user" { Spacer(minLength: 40) }
                        }
                    }
                }
                .padding(16)
            }
            .scrollIndicators(.hidden)
            MessageComposer(text: $draft, placeholder: "Message \(bot.name)")
        }
        .itzScreen()
        .toolbar(.hidden, for: .navigationBar)
        .itzDestinations()
    }

    private var header: some View {
        HStack(spacing: 12) {
            ITzAvatar(symbol: bot.symbol, accent: bot.accent, size: 40)
            VStack(alignment: .leading, spacing: 1) {
                Text(bot.name)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(ITz.textPrimary)
                Text(bot.handle + " · bot")
                    .font(.system(size: 11.5))
                    .foregroundStyle(ITz.primarySoft)
            }
            Spacer()
            Menu {
                Button("Bot profile", systemImage: "info.circle") {}
                Button("Add to favourites", systemImage: "star") {}
                Button("Stop bot", systemImage: "trash", role: .destructive) {}
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(ITz.textSecondary)
                    .frame(width: 34, height: 34)
                    .background(ITz.elevated, in: Circle())
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }
}

// MARK: - Contacts

struct ContactsScreen: View {
    @State private var query = ""

    private var contacts: [MockContact] {
        query.isEmpty ? ITzMock.contacts : ITzMock.contacts.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }

    private var online: [MockContact] { contacts.filter(\.online) }
    private var offline: [MockContact] { contacts.filter { !$0.online } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Contacts")
                    .font(ITz.Fonts.display)
                    .foregroundStyle(ITz.textPrimary)

                ITzField(title: "Search", placeholder: "Name or handle", text: $query, icon: "magnifyingglass")

                if !online.isEmpty {
                    ITzSectionHeader(title: "Online")
                    ForEach(online) { contact in row(contact) }
                }

                ITzSectionHeader(title: "All contacts")
                ForEach(offline) { contact in row(contact) }

                ITzButton("Invite a friend", icon: "person.badge.plus", kind: .secondary) {}
                    .padding(.top, 8)
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)
            .padding(.bottom, 110)
        }
        .scrollIndicators(.hidden)
        .itzScreen()
        .toolbar(.hidden, for: .navigationBar)
        .itzDestinations()
    }

    private func row(_ contact: MockContact) -> some View {
        HStack(spacing: 12) {
            ZStack(alignment: .bottomTrailing) {
                ITzAvatar(symbol: contact.symbol, accent: contact.accent, size: 44)
                if contact.online {
                    Circle()
                        .fill(ITz.success)
                        .frame(width: 10, height: 10)
                        .overlay(Circle().strokeBorder(ITz.background, lineWidth: 2))
                }
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(contact.name)
                    .font(.system(size: 14.5, weight: .medium))
                    .foregroundStyle(ITz.textPrimary)
                Text(contact.handle)
                    .font(ITz.Fonts.caption)
                    .foregroundStyle(ITz.textTertiary)
            }
            Spacer()
            Image(systemName: "bubble.left")
                .font(.system(size: 14))
                .foregroundStyle(ITz.primarySoft)
        }
        .padding(.vertical, 7)
        .contentShape(Rectangle())
        .contextMenu {
            Button("Message", systemImage: "bubble.left") {}
            Button("Call", systemImage: "phone") {}
            Button("Block", systemImage: "hand.raised", role: .destructive) {}
        }
    }
}
