import SwiftUI

// MARK: - Dispatcher

struct ChatDetailScreen: View {
    let chat: MockChat

    var body: some View {
        switch chat.kind {
        case .channel:
            ChannelScreen(chat: chat)
        case .group:
            GroupChatScreen(chat: chat)
        default:
            DirectChatScreen(chat: chat)
        }
    }
}

// MARK: - Shared header

struct ConversationHeader: View {
    let chat: MockChat
    var status: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        HStack(spacing: 12) {
            Button { dismiss() } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(ITz.textSecondary)
                    .frame(width: 34, height: 34)
                    .background(ITz.elevated, in: Circle())
            }
            .buttonStyle(.plain)

            ITzAvatar(symbol: chat.symbol, accent: chat.accent, size: 40)

            VStack(alignment: .leading, spacing: 1) {
                Text(chat.title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(ITz.textPrimary)
                    .lineLimit(1)
                Text(status)
                    .font(.system(size: 11.5))
                    .foregroundStyle(ITz.primarySoft)
                    .lineLimit(1)
            }

            Spacer(minLength: 6)

            NavigationLink(value: ITzRoute.media(chat)) {
                Image(systemName: "photo.on.rectangle")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(ITz.textSecondary)
                    .frame(width: 34, height: 34)
                    .background(ITz.elevated, in: Circle())
            }
            .buttonStyle(.plain)

            Menu {
                Button("Chat information", systemImage: "info.circle") {}
                Button("Search in chat", systemImage: "magnifyingglass") {}
                Button("Mute", systemImage: "bell.slash") {}
                Button("Clear history", systemImage: "trash", role: .destructive) {}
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
        .background(ITz.background.opacity(0.92))
    }
}

// MARK: - Message list

struct MessageList: View {
    let messages: [MockMessage]

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 10) {
                    ForEach(messages) { message in
                        MessageBubble(message: message).id(message.id)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
            }
            .scrollIndicators(.hidden)
            .onAppear {
                if let last = messages.last {
                    proxy.scrollTo(last.id, anchor: .bottom)
                }
            }
        }
    }
}

struct MessageBubble: View {
    let message: MockMessage

    private var isMine: Bool { message.side == .me }

    var body: some View {
        VStack(alignment: isMine ? .trailing : .leading, spacing: 5) {
            VStack(alignment: .leading, spacing: 7) {
                if let attachment = message.attachment {
                    HStack(spacing: 9) {
                        Image(systemName: "doc.fill")
                            .font(.system(size: 14))
                            .foregroundStyle(isMine ? .white : ITz.primarySoft)
                        Text(attachment)
                            .font(ITz.Fonts.caption)
                            .foregroundStyle(isMine ? .white : ITz.textPrimary)
                            .lineLimit(1)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .background(
                        (isMine ? Color.white.opacity(0.16) : ITz.raised),
                        in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                    )
                }

                Text(message.text)
                    .font(ITz.Fonts.body)
                    .foregroundStyle(isMine ? .white : ITz.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: 4) {
                    Text(message.time)
                        .font(.system(size: 9.5, weight: .medium))
                        .foregroundStyle(.white.opacity(isMine ? 0.6 : 0.001))
                    if isMine {
                        Image(systemName: message.read ? "checkmark.circle.fill" : "checkmark.circle")
                            .font(.system(size: 9))
                            .foregroundStyle(.white.opacity(0.65))
                    }
                }
            }
            .padding(.horizontal, 13)
            .padding(.vertical, 9)
            .background {
                if isMine {
                    ITz.brand
                } else {
                    ITz.elevated
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(isMine ? .clear : ITz.hairline, lineWidth: 1)
            )
            .shadow(color: isMine ? ITz.primary.opacity(0.28) : .clear, radius: 14, x: 0, y: 8)

            if !message.reactions.isEmpty {
                HStack(spacing: 4) {
                    ForEach(message.reactions, id: \.self) { emoji in
                        Text(emoji)
                            .font(.system(size: 11))
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(ITz.raised, in: Capsule())
                    }
                }
                .offset(x: isMine ? -4 : 4)
            }
        }
        .frame(maxWidth: .infinity, alignment: isMine ? .trailing : .leading)
        .contextMenu {
            Button("Reply", systemImage: "arrowshape.turn.up.left") {}
            Button("Forward", systemImage: "arrowshape.turn.up.right") {}
            Button("Copy", systemImage: "doc.on.doc") {}
            Button("Save", systemImage: "bookmark") {}
            Button("Delete", systemImage: "trash", role: .destructive) {}
        }
    }
}

struct TypingIndicator: View {
    let name: String

    var body: some View {
        HStack(spacing: 8) {
            HStack(spacing: 3) {
                ForEach(0..<3) { index in
                    Circle()
                        .fill(ITz.primarySoft)
                        .frame(width: 4, height: 4)
                        .opacity(0.85)
                        .animation(
                            .easeInOut(duration: 0.9).repeatForever().delay(Double(index) * 0.18),
                            value: name
                        )
                }
            }
            Text("\(name) is typing")
                .font(.system(size: 11))
                .foregroundStyle(ITz.textTertiary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .padding(.bottom, 4)
    }
}

// MARK: - Composer

struct MessageComposer: View {
    @Binding var text: String
    var placeholder: String = "Message"

    var body: some View {
        HStack(spacing: 10) {
            Button {} label: {
                Image(systemName: "plus")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(ITz.textSecondary)
                    .frame(width: 36, height: 36)
                    .background(ITz.elevated, in: Circle())
            }
            .buttonStyle(.plain)

            HStack(spacing: 8) {
                TextField(placeholder, text: $text, axis: .vertical)
                    .font(ITz.Fonts.body)
                    .foregroundStyle(ITz.textPrimary)
                    .lineLimit(1...4)
                Button {} label: {
                    Image(systemName: text.isEmpty ? "mic.fill" : "paperplane.fill")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(text.isEmpty ? ITz.textSecondary : ITz.primarySoft)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(ITz.elevated, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(ITz.hairline, lineWidth: 1)
            )
        }
        .padding(.horizontal, 14)
        .padding(.top, 8)
        .padding(.bottom, 8)
        .background(.ultraThinMaterial)
    }
}

// MARK: - Direct chat

struct DirectChatScreen: View {
    let chat: MockChat
    @State private var draft = ""

    var body: some View {
        VStack(spacing: 0) {
            ConversationHeader(chat: chat, status: "online")
            MessageList(messages: ITzMock.messages)
            TypingIndicator(name: chat.title)
            MessageComposer(text: $draft)
        }
        .itzScreen()
        .toolbar(.hidden, for: .navigationBar)
        .itzDestinations()
    }
}

// MARK: - Group chat

struct GroupChatScreen: View {
    let chat: MockChat
    @State private var draft = ""

    var body: some View {
        VStack(spacing: 0) {
            ConversationHeader(chat: chat, status: "12 members, 4 online")
            membersStrip
            MessageList(messages: ITzMock.messages)
            MessageComposer(text: $draft)
        }
        .itzScreen()
        .toolbar(.hidden, for: .navigationBar)
        .itzDestinations()
    }

    private var membersStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(ITzMock.contacts) { contact in
                    VStack(spacing: 4) {
                        ITzAvatar(symbol: contact.symbol, accent: contact.accent, size: 38)
                        Text(contact.name.split(separator: " ").first.map(String.init) ?? contact.name)
                            .font(.system(size: 9.5))
                            .foregroundStyle(ITz.textTertiary)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
        }
        .background(ITz.surface.opacity(0.6))
    }
}

// MARK: - Channel

struct ChannelScreen: View {
    let chat: MockChat
    @State private var subscribed = true

    var body: some View {
        VStack(spacing: 0) {
            ConversationHeader(chat: chat, status: "channel, 2.4k subscribers")
            ScrollView {
                VStack(spacing: 14) {
                    ITzCard {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("ITz AI Tips")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(ITz.textPrimary)
                            Text("Short, practical notes on using AI inside your conversations. No noise, no hype.")
                                .font(ITz.Fonts.callout)
                                .foregroundStyle(ITz.textSecondary)
                            HStack(spacing: 8) {
                                ITzBadge(text: "Channel")
                                ITzBadge(text: "2.4k members", tint: ITz.textSecondary)
                            }
                        }
                    }

                    ITzButton(subscribed ? "Following" : "Follow", kind: subscribed ? .secondary : .primary) {
                        withAnimation { subscribed.toggle() }
                    }
                    .padding(.bottom, 4)

                    ForEach(ITzMock.messages.prefix(3)) { message in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(message.text)
                                .font(ITz.Fonts.body)
                                .foregroundStyle(ITz.textPrimary)
                                .fixedSize(horizontal: false, vertical: true)
                            HStack(spacing: 14) {
                                Label("128", systemImage: "hand.thumbsup")
                                Label("Reply", systemImage: "arrowshape.turn.up.left")
                                Label("Share", systemImage: "arrowshape.turn.up.right")
                                Spacer()
                                Text(message.time)
                            }
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(ITz.textTertiary)
                        }
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .itzCardSurface(radius: ITz.Radius.md)
                    }
                }
                .padding(16)
            }
            .scrollIndicators(.hidden)

            HStack(spacing: 10) {
                Image(systemName: "megaphone.fill")
                    .font(.system(size: 13))
                    .foregroundStyle(ITz.textTertiary)
                Text("Only the channel owner can post here")
                    .font(.system(size: 12))
                    .foregroundStyle(ITz.textTertiary)
                Spacer()
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 12)
            .background(.ultraThinMaterial)
        }
        .itzScreen()
        .toolbar(.hidden, for: .navigationBar)
        .itzDestinations()
    }
}
