import SwiftUI

enum ChatKind: String, Hashable {
    case direct, group, channel, bot, saved

    var label: String {
        switch self {
        case .direct: return "Private"
        case .group: return "Group"
        case .channel: return "Channel"
        case .bot: return "Bot"
        case .saved: return "Saved"
        }
    }

    var icon: String {
        switch self {
        case .direct: return "person.fill"
        case .group: return "person.2.fill"
        case .channel: return "megaphone.fill"
        case .bot: return "sparkles"
        case .saved: return "bookmark.fill"
        }
    }
}

struct MockChat: Identifiable, Hashable {
    let id: String
    let title: String
    let preview: String
    let kind: ChatKind
    let time: String
    let unread: Int
    let pinned: Bool
    let muted: Bool
    let symbol: String
    let accent: UInt32
    var draft: String? = nil
}

struct MockMessage: Identifiable {
    enum Side { case me, them }

    let id = UUID()
    let text: String
    let side: Side
    let time: String
    var read: Bool = true
    var reactions: [String] = []
    var attachment: String? = nil
}

struct MockContact: Identifiable, Hashable {
    let id: String
    let name: String
    let handle: String
    let symbol: String
    let accent: UInt32
    let online: Bool
}

struct MockBot: Identifiable, Hashable {
    let id: String
    let name: String
    let handle: String
    let tagline: String
    let category: String
    let symbol: String
    let accent: UInt32
    let featured: Bool
}

struct MockPlan: Identifiable, Hashable {
    let id: String
    let name: String
    let price: String
    let period: String
    let features: [String]
    let highlight: Bool
}

struct MockFolder: Identifiable, Hashable {
    let id: String
    let name: String
    let icon: String
    let count: Int
}

/// Clearly-labelled placeholder content. No Telegram session is involved, and
/// nothing here is written to a database.
enum ITzMock {
    static let folders: [MockFolder] = [
        MockFolder(id: "all", name: "All", icon: "square.grid.2x2", count: 8),
        MockFolder(id: "unread", name: "Unread", icon: "circle.fill", count: 3),
        MockFolder(id: "personal", name: "Personal", icon: "person", count: 4),
        MockFolder(id: "groups", name: "Groups", icon: "person.2", count: 2),
        MockFolder(id: "channels", name: "Channels", icon: "megaphone", count: 2),
        MockFolder(id: "bots", name: "Bots", icon: "sparkles", count: 1),
    ]

    static let chats: [MockChat] = [
        MockChat(id: "c1", title: "ITz AI Tips", preview: "New: smarter summaries in every chat.", kind: .channel, time: "09:41", unread: 2, pinned: true, muted: false, symbol: "megaphone.fill", accent: 0x7C3AED),
        MockChat(id: "c2", title: "ITz AI Assistant", preview: "Your weekly review is ready to read.", kind: .bot, time: "09:12", unread: 1, pinned: true, muted: false, symbol: "sparkles", accent: 0xA855F7),
        MockChat(id: "c3", title: "Sara Malik", preview: "Sending the deck in a minute", kind: .direct, time: "08:55", unread: 0, pinned: false, muted: false, symbol: "person.fill", accent: 0x6366F1),
        MockChat(id: "c4", title: "Design Guild", preview: "Omar: the new palette lands well", kind: .group, time: "08:20", unread: 5, pinned: false, muted: false, symbol: "person.2.fill", accent: 0x8B5CF6),
        MockChat(id: "c5", title: "Saved Messages", preview: "Voice note to self, 0:42", kind: .saved, time: "Yesterday", unread: 0, pinned: false, muted: false, symbol: "bookmark.fill", accent: 0x0EA5E9),
        MockChat(id: "c6", title: "Yousef", preview: "Draft reply", kind: .direct, time: "Yesterday", unread: 0, pinned: false, muted: true, symbol: "person.fill", accent: 0xEC4899, draft: "Sounds good, let us lock the time"),
        MockChat(id: "c7", title: "Product Weekly", preview: "Layla: notes are in the doc", kind: .group, time: "Mon", unread: 0, pinned: false, muted: true, symbol: "person.2.fill", accent: 0x14B8A6),
        MockChat(id: "c8", title: "ITz Updates", preview: "Build 0.1.0 is on TestFlight.", kind: .channel, time: "Mon", unread: 0, pinned: false, muted: false, symbol: "megaphone.fill", accent: 0xF59E0B),
    ]

    static let messages: [MockMessage] = [
        MockMessage(text: "Good morning. Did the new palette make it into the build?", side: .them, time: "08:41"),
        MockMessage(text: "It did. Deep violet surfaces with the neon accent, exactly as specified.", side: .me, time: "08:42", reactions: ["🔥"]),
        MockMessage(text: "The glass cards look premium without being heavy. Nice work.", side: .them, time: "08:44"),
        MockMessage(text: "Attached the reference for the chat list spacing.", side: .them, time: "08:45", attachment: "spacing-reference.pdf"),
        MockMessage(text: "Got it. I will align the list rows to that rhythm today.", side: .me, time: "08:47", read: true),
        MockMessage(text: "Perfect. Let us review at 14:00.", side: .them, time: "08:48"),
    ]

    static let contacts: [MockContact] = [
        MockContact(id: "u1", name: "Sara Malik", handle: "@saram", symbol: "person.fill", accent: 0x6366F1, online: true),
        MockContact(id: "u2", name: "Omar Haddad", handle: "@omarh", symbol: "person.fill", accent: 0x8B5CF6, online: true),
        MockContact(id: "u3", name: "Layla Noor", handle: "@laylan", symbol: "person.fill", accent: 0xEC4899, online: false),
        MockContact(id: "u4", name: "Yousef Kareem", handle: "@yousefk", symbol: "person.fill", accent: 0x14B8A6, online: false),
        MockContact(id: "u5", name: "Design Guild", handle: "12 members", symbol: "person.2.fill", accent: 0xF59E0B, online: true),
        MockContact(id: "u6", name: "Product Weekly", handle: "34 members", symbol: "person.2.fill", accent: 0x0EA5E9, online: false),
    ]

    static let bots: [MockBot] = [
        MockBot(id: "b1", name: "ITz Assistant", handle: "@itz", tagline: "Your daily AI companion", category: "Featured", symbol: "sparkles", accent: 0xA855F7, featured: true),
        MockBot(id: "b2", name: "Rewrite Pro", handle: "@rewrite", tagline: "Sharper sentences in one tap", category: "Writing", symbol: "text.quote", accent: 0x6366F1, featured: true),
        MockBot(id: "b3", name: "Polyglot", handle: "@polyglot", tagline: "Translate without losing tone", category: "Language", symbol: "globe", accent: 0x14B8A6, featured: false),
        MockBot(id: "b4", name: "Deck Builder", handle: "@decks", tagline: "Slide outlines from a brief", category: "Business", symbol: "rectangle.on.rectangle", accent: 0xF59E0B, featured: false),
        MockBot(id: "b5", name: "Pixel Studio", handle: "@pixel", tagline: "Images from a sentence", category: "Creative", symbol: "photo.artframe", accent: 0xEC4899, featured: true),
        MockBot(id: "b6", name: "Study Coach", handle: "@study", tagline: "Explains until it clicks", category: "Study", symbol: "book.closed", accent: 0x8B5CF6, featured: false),
    ]

    static let plans: [MockPlan] = [
        MockPlan(id: "free", name: "Free", price: "0", period: "forever", features: ["20 AI messages a day", "3 Neurobots", "Standard models", "1 GB media"], highlight: false),
        MockPlan(id: "pro", name: "Pro", price: "9.99", period: "per month", features: ["300 AI messages a day", "20 Neurobots", "Advanced models", "50 AI images a month", "20 GB media"], highlight: true),
        MockPlan(id: "premium", name: "Premium", price: "19.99", period: "per month", features: ["Unlimited AI messages", "Unlimited Neurobots", "Every model, priority queue", "200 AI images a month", "100 GB media"], highlight: false),
    ]

    static let aiTurns: [(role: String, text: String)] = [
        ("user", "Summarise what my team decided this week."),
        ("assistant", "Three decisions: the palette moved to deep violet, the chat list adopts the tighter rhythm, and the review moved to 14:00 on weekdays."),
        ("user", "Turn that into a short update for the channel."),
        ("assistant", "This week we locked the deep violet palette, tightened the chat list rhythm, and moved the design review to 14:00. Nothing else is blocked."),
    ]

    static let photoPresets: [String] = ["Cinematic", "Portrait", "Neon", "Product", "Avatar", "Edit"]
}
