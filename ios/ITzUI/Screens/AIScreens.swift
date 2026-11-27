import SwiftUI

// MARK: - AI Assistant

struct AIAssistantScreen: View {
    @State private var draft = ""
    @State private var model = "Auto"

    private let models = ["Auto", "Fast", "Deep"]
    private let suggestions = ["Summarise this chat", "Draft a reply", "Translate to Arabic", "Explain simply"]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                header
                modelPicker

                ForEach(Array(ITzMock.aiTurns.enumerated()), id: \.offset) { _, turn in
                    turnView(role: turn.role, text: turn.text)
                }

                ITzSectionHeader(title: "Try")
                FlowChips(items: suggestions) { item in
                    draft = item
                }

                ITzSectionHeader(title: "Create")
                HStack(spacing: 12) {
                    NavigationLink(value: ITzRoute.photoStudio) {
                        studioTile(icon: "photo.artframe", title: "Photo Studio", subtitle: "Images from a sentence")
                    }
                    .buttonStyle(.plain)
                    NavigationLink(value: ITzRoute.voiceAI) {
                        studioTile(icon: "waveform", title: "Voice AI", subtitle: "Transcribe and summarise")
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)
            .padding(.bottom, 120)
        }
        .scrollIndicators(.hidden)
        .itzScreen()
        .safeAreaInset(edge: .bottom) { composer }
        .toolbar(.hidden, for: .navigationBar)
        .itzDestinations()
    }

    private var header: some View {
        HStack(spacing: 12) {
            ITzAvatar(symbol: "sparkles", accent: 0xA855F7, size: 44)
            VStack(alignment: .leading, spacing: 2) {
                Text("ITz AI")
                    .font(ITz.Fonts.title)
                    .foregroundStyle(ITz.textPrimary)
                Text("Your assistant, in every conversation")
                    .font(ITz.Fonts.caption)
                    .foregroundStyle(ITz.textTertiary)
            }
            Spacer()
        }
    }

    private var modelPicker: some View {
        HStack(spacing: 6) {
            ForEach(models, id: \.self) { item in
                Button {
                    ITzHaptic.select()
                    withAnimation { model = item }
                } label: {
                    Text(item)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(model == item ? .white : ITz.textSecondary)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 7)
                        .background {
                            if model == item {
                                Capsule().fill(ITz.brand)
                            } else {
                                Capsule().fill(ITz.elevated)
                            }
                        }
                        .overlay(Capsule().strokeBorder(ITz.hairline, lineWidth: model == item ? 0 : 1))
                }
                .buttonStyle(.plain)
            }
            Spacer()
            ITzBadge(text: "Pro", tint: ITz.warning)
        }
    }

    @ViewBuilder
    private func turnView(role: String, text: String) -> some View {
        if role == "user" {
            HStack {
                Spacer(minLength: 40)
                Text(text)
                    .font(ITz.Fonts.body)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(ITz.brand, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
        } else {
            HStack(alignment: .top, spacing: 10) {
                ITzAvatar(symbol: "sparkles", accent: 0x7C3AED, size: 28)
                Text(text)
                    .font(ITz.Fonts.body)
                    .foregroundStyle(ITz.textPrimary)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(ITz.elevated, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(ITz.hairline, lineWidth: 1)
                    )
                Spacer(minLength: 20)
            }
        }
    }

    private func studioTile(icon: String, title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(ITz.primarySoft)
            Text(title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(ITz.textPrimary)
            Text(subtitle)
                .font(.system(size: 11))
                .foregroundStyle(ITz.textTertiary)
                .multilineTextAlignment(.leading)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .itzCardSurface(radius: ITz.Radius.md)
    }

    private var composer: some View {
        HStack(spacing: 10) {
            HStack(spacing: 8) {
                TextField("Ask ITz AI", text: $draft, axis: .vertical)
                    .font(ITz.Fonts.body)
                    .foregroundStyle(ITz.textPrimary)
                    .lineLimit(1...4)
                Image(systemName: "paperplane.fill")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(draft.isEmpty ? ITz.textTertiary : ITz.primarySoft)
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
        .padding(.vertical, 8)
        .background(.ultraThinMaterial)
    }
}

struct FlowChips: View {
    let items: [String]
    let onTap: (String) -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(items, id: \.self) { item in
                    Button { onTap(item) } label: {
                        Text(item)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(ITz.textSecondary)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(ITz.elevated, in: Capsule())
                            .overlay(Capsule().strokeBorder(ITz.hairline, lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

// MARK: - Photo Studio

struct PhotoStudioScreen: View {
    @State private var prompt = ""
    @State private var preset = "Cinematic"
    @State private var isGenerating = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Describe an image and ITz creates it. Your prompts stay on your account.")
                    .font(ITz.Fonts.callout)
                    .foregroundStyle(ITz.textSecondary)

                ITzField(title: "Prompt", placeholder: "A neon-lit studio desk at midnight", text: $prompt, icon: "text.cursor")

                ITzSectionHeader(title: "Style")
                FlowChips(items: ITzMock.photoPresets) { item in
                    preset = item
                }

                HStack(spacing: 10) {
                    ITzBadge(text: preset, tint: ITz.primarySoft)
                    ITzBadge(text: "1:1", tint: ITz.textSecondary)
                    Spacer()
                }

                ITzButton("Generate", icon: "wand.and.stars", isLoading: isGenerating, isEnabled: prompt.count > 4) {
                    isGenerating = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) { isGenerating = false }
                }

                ITzSectionHeader(title: "Result")
                resultTile
            }
            .padding(18)
        }
        .scrollIndicators(.hidden)
        .itzScreen()
        .navigationTitle("Photo Studio")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(ITz.background, for: .navigationBar)
        .itzDestinations()
    }

    private var resultTile: some View {
        ZStack {
            if isGenerating {
                VStack(spacing: 10) {
                    ProgressView().tint(ITz.primarySoft)
                    Text("Composing")
                        .font(ITz.Fonts.caption)
                        .foregroundStyle(ITz.textTertiary)
                }
            } else {
                VStack(spacing: 10) {
                    Image(systemName: "photo.artframe")
                        .font(.system(size: 34, weight: .ultraLight))
                        .foregroundStyle(ITz.primarySoft)
                    Text("Your generated image appears here")
                        .font(ITz.Fonts.caption)
                        .foregroundStyle(ITz.textTertiary)
                    Text("Preview only. Generation is wired to the AI service in a later phase.")
                        .font(.system(size: 10))
                        .foregroundStyle(ITz.textTertiary.opacity(0.8))
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 20)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 240)
        .background(ITz.surface, in: RoundedRectangle(cornerRadius: ITz.Radius.lg, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: ITz.Radius.lg, style: .continuous)
                .strokeBorder(ITz.hairline, style: StrokeStyle(lineWidth: 1, dash: [5, 5]))
        )
    }
}

// MARK: - Voice AI

struct VoiceAIScreen: View {
    @State private var isRecording = false
    @State private var pulse = false

    private let transcript = "Send the revised palette to the design channel and ask Layla to confirm the spacing before the 14:00 review."

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                recordButton

                Text(isRecording ? "Listening" : "Tap to record")
                    .font(ITz.Fonts.callout)
                    .foregroundStyle(ITz.textSecondary)

                ITzCard {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("Transcript")
                                .font(ITz.Fonts.micro)
                                .foregroundStyle(ITz.primarySoft)
                            Spacer()
                            ITzBadge(text: "Preview", tint: ITz.textSecondary)
                        }
                        Text(transcript)
                            .font(ITz.Fonts.body)
                            .foregroundStyle(ITz.textPrimary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                HStack(spacing: 10) {
                    ITzButton("Summarise", icon: "text.alignleft", kind: .secondary) {}
                    ITzButton("Translate", icon: "globe", kind: .secondary) {}
                }
            }
            .padding(20)
        }
        .scrollIndicators(.hidden)
        .itzScreen()
        .navigationTitle("Voice AI")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(ITz.background, for: .navigationBar)
        .itzDestinations()
    }

    private var recordButton: some View {
        ZStack {
            Circle()
                .fill(ITz.primary.opacity(0.16))
                .frame(width: isRecording && pulse ? 190 : 150, height: isRecording && pulse ? 190 : 150)
                .animation(.easeInOut(duration: 1.1).repeatForever(autoreverses: true), value: pulse)
            Circle()
                .fill(ITz.brand)
                .frame(width: 108, height: 108)
                .shadow(color: ITz.primary.opacity(0.5), radius: 28, x: 0, y: 14)
            Image(systemName: isRecording ? "stop.fill" : "mic.fill")
                .font(.system(size: 34, weight: .medium))
                .foregroundStyle(.white)
        }
        .onTapGesture {
            ITzHaptic.tap()
            isRecording.toggle()
            pulse = isRecording
        }
        .padding(.top, 18)
    }
}
