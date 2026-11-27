import SwiftUI

// MARK: - Chat list

struct ChatListScreen: View {
    @State private var folder = "all"

    private var chats: [MockChat] { ITzMock.chats }

    private var pinned: [MockChat] { chats.filter(\.pinned) }
    private var rest: [MockChat] { chats.filter { !$0.pinned } }

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 0, pinnedViews: []) {
                header
                folderStrip
                if chats.isEmpty {
                    ITzEmptyState(icon: "bubble.left", title: "No chats yet", message: "Start a conversation and it will appear here.")
                } else {
                    if !pinned.isEmpty {
                        sectionLabel("Pinned")
                        rows(pinned)
                    }
                    sectionLabel("All chats")
                    rows(rest)
                }
            }
            .padding(.bottom, 96)
        }
        .scrollIndicators(.hidden)
        .itzScreen()
        .toolbar(.hidden, for: .navigationBar)
        .itzDestinations()
    }

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 3) {
                Text("Chats")
                    .font(ITz.Fonts.display)
                    .foregroundStyle(ITz.textPrimary)
                Text("8 conversations")
                    .font(ITz.Fonts.caption)
                    .foregroundStyle(ITz.textTertiary)
            }
            Spacer()
            NavigationLink(value: ITzRoute.search) {
                iconButton("magnifyingglass")
            }
            NavigationLink(value: ITzRoute.folders) {
                iconButton("folder")
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 14)
    }

    private func iconButton(_ name: String) -> some View {
        Image(systemName: name)
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(ITz.textSecondary)
            .frame(width: 38, height: 38)
            .background(ITz.elevated, in: Circle())
            .overlay(Circle().strokeBorder(ITz.hairline, lineWidth: 1))
    }

    private var folderStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(ITzMock.folders) { item in
                    Button {
                        ITzHaptic.select()
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) { folder = item.id }
                    } label: {
                        HStack(spacing: 6) {
                            Text(item.name)
                                .font(.system(size: 12.5, weight: .semibold))
                            Text("\(item.count)")
                                .font(.system(size: 10.5, weight: .bold))
                                .padding(.horizontal, 5)
                                .padding(.vertical, 1)
                                .background(
                                    (folder == item.id ? Color.white.opacity(0.22) : ITz.raised),
                                    in: Capsule()
                                )
                        }
                        .foregroundStyle(folder == item.id ? .white : ITz.textSecondary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background {
                            if folder == item.id {
                                Capsule().fill(ITz.brand)
                            } else {
                                Capsule().fill(ITz.elevated)
                            }
                        }
                        .overlay(Capsule().strokeBorder(ITz.hairline, lineWidth: folder == item.id ? 0 : 1))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 8)
        }
    }

    private func sectionLabel(_ text: String) -> some View {
        Text(text.uppercased())
            .font(.system(size: 10.5, weight: .semibold))
            .tracking(1.5)
            .foregroundStyle(ITz.textTertiary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 22)
            .padding(.top, 16)
            .padding(.bottom, 4)
    }

    private func rows(_ items: [MockChat]) -> some View {
        ForEach(items) { chat in
            NavigationLink(value: ITzRoute.chat(chat)) {
                ChatRowView(chat: chat)
            }
            .buttonStyle(.plain)
        }
    }
}

struct ChatRowView: View {
    let chat: MockChat

    var body: some View {
        HStack(spacing: 12) {
            ITzAvatar(symbol: chat.symbol, accent: chat.accent, size: 50)

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 5) {
                    Text(chat.title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(ITz.textPrimary)
                        .lineLimit(1)
                    if chat.pinned {
                        Image(systemName: "pin.fill")
                            .font(.system(size: 8.5))
                            .foregroundStyle(ITz.textTertiary)
                    }
                    if chat.muted {
                        Image(systemName: "bell.slash.fill")
                            .font(.system(size: 8.5))
                            .foregroundStyle(ITz.textTertiary)
                    }
                    Spacer(minLength: 6)
                    Text(chat.time)
                        .font(ITz.Fonts.caption)
                        .foregroundStyle(chat.unread > 0 ? ITz.primarySoft : ITz.textTertiary)
                }

                HStack(spacing: 6) {
                    if chat.draft != nil {
                        Text("Draft")
                            .font(ITz.Fonts.micro)
                            .foregroundStyle(ITz.danger)
                    }
                    Text(chat.draft ?? chat.preview)
                        .font(ITz.Fonts.callout)
                        .foregroundStyle(ITz.textSecondary)
                        .lineLimit(1)
                    Spacer(minLength: 6)
                    if chat.unread > 0 {
                        Text("\(chat.unread)")
                            .font(.system(size: 10.5, weight: .bold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(ITz.brand, in: Capsule())
                    }
                }
            }
        }
        .padding(.vertical, 9)
        .padding(.horizontal, 18)
        .contentShape(Rectangle())
        .contextMenu {
            Button("Pin", systemImage: "pin") {}
            Button("Mute", systemImage: "bell.slash") {}
            Button("Mark as read", systemImage: "checkmark.circle") {}
            Button("Delete", systemImage: "trash", role: .destructive) {}
        }
    }
}

// MARK: - Folders

struct ChatFoldersScreen: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Folders keep long chat lists short. Each folder filters by chat type.")
                    .font(ITz.Fonts.callout)
                    .foregroundStyle(ITz.textSecondary)

                LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                    ForEach(ITzMock.folders) { folder in
                        ITzCard {
                            VStack(alignment: .leading, spacing: 10) {
                                Image(systemName: folder.icon)
                                    .font(.system(size: 17, weight: .medium))
                                    .foregroundStyle(ITz.primarySoft)
                                Text(folder.name)
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(ITz.textPrimary)
                                Text("\(folder.count) chats")
                                    .font(ITz.Fonts.caption)
                                    .foregroundStyle(ITz.textTertiary)
                            }
                        }
                    }
                }

                ITzButton("New folder", icon: "plus", kind: .secondary) {}
                    .padding(.top, 6)
            }
            .padding(20)
        }
        .itzScreen()
        .navigationTitle("Folders")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(ITz.background, for: .navigationBar)
        .itzDestinations()
    }
}

// MARK: - Search

struct SearchScreen: View {
    @State private var query = ""

    private var results: [MockChat] {
        guard !query.isEmpty else { return [] }
        return ITzMock.chats.filter {
            $0.title.localizedCaseInsensitiveContains(query) || $0.preview.localizedCaseInsensitiveContains(query)
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                ITzField(title: "Search", placeholder: "Chats, people, messages", text: $query, icon: "magnifyingglass")

                if query.isEmpty {
                    ITzSectionHeader(title: "Recent")
                    ForEach(ITzMock.contacts.prefix(4)) { contact in
                        HStack(spacing: 12) {
                            ITzAvatar(symbol: contact.symbol, accent: contact.accent, size: 40)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(contact.name)
                                    .font(.system(size: 14.5, weight: .medium))
                                    .foregroundStyle(ITz.textPrimary)
                                Text(contact.handle)
                                    .font(ITz.Fonts.caption)
                                    .foregroundStyle(ITz.textTertiary)
                            }
                            Spacer()
                        }
                        .padding(.vertical, 6)
                    }
                } else if results.isEmpty {
                    ITzEmptyState(icon: "magnifyingglass", title: "Nothing found", message: "No chat matches \(query).")
                } else {
                    ForEach(results) { chat in
                        NavigationLink(value: ITzRoute.chat(chat)) {
                            ChatRowView(chat: chat)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(20)
        }
        .itzScreen()
        .navigationTitle("Search")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(ITz.background, for: .navigationBar)
        .itzDestinations()
    }
}

// MARK: - Saved Messages

struct SavedMessagesScreen: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                if ITzMock.messages.isEmpty {
                    ITzEmptyState(icon: "bookmark", title: "Nothing saved yet", message: "Long-press any message and choose Save to keep it here.")
                } else {
                    ForEach(ITzMock.messages.prefix(3)) { message in
                        ITzCard {
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("Saved message")
                                        .font(ITz.Fonts.micro)
                                        .foregroundStyle(ITz.primarySoft)
                                    Spacer()
                                    Text(message.time)
                                        .font(ITz.Fonts.caption)
                                        .foregroundStyle(ITz.textTertiary)
                                }
                                Text(message.text)
                                    .font(ITz.Fonts.body)
                                    .foregroundStyle(ITz.textPrimary)
                            }
                        }
                    }
                }
            }
            .padding(20)
        }
        .itzScreen()
        .navigationTitle("Saved Messages")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(ITz.background, for: .navigationBar)
        .itzDestinations()
    }
}
