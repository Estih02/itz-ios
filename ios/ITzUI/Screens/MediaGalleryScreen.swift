import SwiftUI

struct MediaGalleryScreen: View {
    let chat: MockChat
    @State private var tab = 0

    private let tabs = ["Media", "Files", "Voice", "Links"]
    private let accents: [UInt32] = [0x7C3AED, 0xA855F7, 0xEC4899, 0x14B8A6, 0x6366F1, 0xF59E0B, 0x8B5CF6, 0x0EA5E9, 0xD946EF]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                segmented

                switch tab {
                case 0: mediaGrid
                case 1: filesList
                case 2: voiceList
                default: linksList
                }
            }
            .padding(16)
        }
        .scrollIndicators(.hidden)
        .itzScreen()
        .navigationTitle("Shared in \(chat.title)")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(ITz.background, for: .navigationBar)
        .itzDestinations()
    }

    private var segmented: some View {
        HStack(spacing: 6) {
            ForEach(tabs.indices, id: \.self) { index in
                Button {
                    ITzHaptic.select()
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) { tab = index }
                } label: {
                    Text(tabs[index])
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(tab == index ? .white : ITz.textSecondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background {
                            if tab == index {
                                Capsule().fill(ITz.brand)
                            } else {
                                Capsule().fill(ITz.elevated)
                            }
                        }
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var mediaGrid: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 3), spacing: 6) {
            ForEach(Array(accents.enumerated()), id: \.offset) { index, accent in
                ZStack {
                    LinearGradient(
                        colors: [Color(hex: accent).opacity(0.55), Color(hex: accent).opacity(0.18)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    Image(systemName: index % 3 == 0 ? "photo" : index % 3 == 1 ? "video" : "sparkles")
                        .font(.system(size: 20, weight: .light))
                        .foregroundStyle(.white.opacity(0.75))
                }
                .aspectRatio(1, contentMode: .fit)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
        }
    }

    private var filesList: some View {
        VStack(spacing: 10) {
            ForEach(["spacing-reference.pdf", "palette-tokens.zip", "brand-brief.docx"], id: \.self) { name in
                ITzListRow(icon: "doc.fill", title: name, subtitle: "Shared in this chat") {
                    Image(systemName: "arrow.down.circle")
                        .foregroundStyle(ITz.primarySoft)
                }
            }
        }
    }

    private var voiceList: some View {
        VStack(spacing: 10) {
            ForEach(["0:42", "1:08", "0:19"], id: \.self) { duration in
                ITzCard {
                    HStack(spacing: 12) {
                        Image(systemName: "play.fill")
                            .font(.system(size: 13))
                            .foregroundStyle(.white)
                            .frame(width: 32, height: 32)
                            .background(ITz.brand, in: Circle())
                        VStack(alignment: .leading, spacing: 4) {
                            HStack(spacing: 2) {
                                ForEach(0..<22) { bar in
                                    Capsule()
                                        .fill(ITz.primarySoft.opacity(0.65))
                                        .frame(width: 2.5, height: CGFloat(6 + (bar % 5) * 4))
                                }
                            }
                            Text("Voice message, \(duration)")
                                .font(ITz.Fonts.caption)
                                .foregroundStyle(ITz.textTertiary)
                        }
                        Spacer()
                    }
                }
            }
        }
    }

    private var linksList: some View {
        VStack(spacing: 10) {
            ForEach(["itz.app/design", "developer.apple.com/design"], id: \.self) { link in
                ITzListRow(icon: "link", title: link, subtitle: "Shared in this chat") {
                    Image(systemName: "arrow.up.right")
                        .foregroundStyle(ITz.textTertiary)
                }
            }
        }
    }
}
