import SwiftUI

// MARK: - Profile

struct ProfileScreen: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                VStack(spacing: 12) {
                    ITzAvatar(symbol: "person.fill", accent: 0x7C3AED, size: 88)
                    Text("ITz member")
                        .font(ITz.Fonts.title)
                        .foregroundStyle(ITz.textPrimary)
                    Text("@member")
                        .font(ITz.Fonts.callout)
                        .foregroundStyle(ITz.textTertiary)
                    ITzBadge(text: "Free plan")
                }
                .padding(.top, 8)

                HStack(spacing: 10) {
                    statTile("Chats", "8")
                    statTile("Saved", "3")
                    statTile("Bots", "6")
                }

                ITzCard {
                    VStack(spacing: 0) {
                        ITzListRow(icon: "pencil", title: "Edit profile", subtitle: "Name, handle, photo") {
                            Image(systemName: "chevron.right").font(.system(size: 12)).foregroundStyle(ITz.textTertiary)
                        }
                        Divider().overlay(ITz.hairline)
                        ITzListRow(icon: "crown", title: "ITz Premium", subtitle: "Unlimited AI and image credits") {
                            Image(systemName: "chevron.right").font(.system(size: 12)).foregroundStyle(ITz.textTertiary)
                        }
                    }
                }

                NavigationLink(value: ITzRoute.premium) {
                    ITzButton("Manage subscription", icon: "creditcard", kind: .secondary) {}
                        .allowsHitTesting(false)
                }
                .buttonStyle(.plain)
            }
            .padding(20)
        }
        .itzScreen()
        .navigationTitle("Profile")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(ITz.background, for: .navigationBar)
        .itzDestinations()
    }

    private func statTile(_ label: String, _ value: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(ITz.textPrimary)
            Text(label)
                .font(.system(size: 10.5, weight: .medium))
                .foregroundStyle(ITz.textTertiary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .itzCardSurface(radius: ITz.Radius.md)
    }
}

// MARK: - Settings

struct SettingsScreen: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Settings")
                    .font(ITz.Fonts.display)
                    .foregroundStyle(ITz.textPrimary)

                NavigationLink(value: ITzRoute.premium) {
                    premiumCard
                }
                .buttonStyle(.plain)

                ITzSectionHeader(title: "Account")
                group {
                    NavigationLink(value: ITzRoute.profile) {
                        ITzListRow(icon: "person.crop.circle", title: "Profile", subtitle: "Name, handle, photo") {
                            Image(systemName: "chevron.right").font(.system(size: 12)).foregroundStyle(ITz.textTertiary)
                        }
                    }
                    .buttonStyle(.plain)
                    row(icon: "bell", title: "Notifications", subtitle: "Messages, groups, AI")
                    row(icon: "lock", title: "Privacy", subtitle: "Read receipts, last seen")
                    row(icon: "globe", title: "Language", subtitle: "English")
                }

                ITzSectionHeader(title: "App")
                group {
                    row(icon: "paintbrush", title: "Appearance", subtitle: "Dark, refined")
                    row(icon: "bubble.left.and.bubble.right", title: "Chat settings", subtitle: "Bubbles, media, folders")
                    row(icon: "sparkles", title: "AI preferences", subtitle: "Models, defaults")
                    row(icon: "internaldrive", title: "Storage", subtitle: "Media cache")
                    row(icon: "iphone", title: "Devices and sessions", subtitle: "1 active")
                }

                ITzSectionHeader(title: "Support")
                group {
                    row(icon: "questionmark.circle", title: "Help", subtitle: "Guides and contact")
                    row(icon: "doc.text", title: "Terms and privacy", subtitle: "Legal")
                }

                Text("ITz 0.1.0")
                    .font(ITz.Fonts.caption)
                    .foregroundStyle(ITz.textTertiary)
                    .frame(maxWidth: .infinity)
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

    private var premiumCard: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(ITz.brand)
                    .frame(width: 46, height: 46)
                Image(systemName: "crown.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(.white)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text("ITz Premium")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(ITz.textPrimary)
                Text("Unlimited AI, every model, image credits")
                    .font(.system(size: 11.5))
                    .foregroundStyle(ITz.textSecondary)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(ITz.textTertiary)
        }
        .padding(16)
        .background(ITz.brandSoft, in: RoundedRectangle(cornerRadius: ITz.Radius.lg, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: ITz.Radius.lg, style: .continuous)
                .strokeBorder(ITz.primary.opacity(0.28), lineWidth: 1)
        )
    }

    @ViewBuilder
    private func group<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        ITzCard {
            VStack(spacing: 0) { content() }
        }
    }

    private func row(icon: String, title: String, subtitle: String) -> some View {
        ITzListRow(icon: icon, title: title, subtitle: subtitle) {
            Image(systemName: "chevron.right")
                .font(.system(size: 12))
                .foregroundStyle(ITz.textTertiary)
        }
    }
}

// MARK: - Premium

struct PremiumScreen: View {
    @State private var selected = "pro"

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Go further with ITz")
                        .font(ITz.Fonts.display)
                        .foregroundStyle(ITz.textPrimary)
                    Text("Every plan keeps private messaging. Paid plans add AI capacity, models and storage.")
                        .font(ITz.Fonts.callout)
                        .foregroundStyle(ITz.textSecondary)
                }

                usageCard

                ForEach(ITzMock.plans) { plan in
                    planCard(plan)
                }

                ITzButton("Continue with \(ITzMock.plans.first { $0.id == selected }?.name ?? "Pro")", icon: "crown.fill") {}
                Text("Billing is handled by the payment provider. Manage or cancel from your account.")
                    .font(.system(size: 10.5))
                    .foregroundStyle(ITz.textTertiary)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
            }
            .padding(20)
        }
        .scrollIndicators(.hidden)
        .itzScreen()
        .navigationTitle("Premium")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(ITz.background, for: .navigationBar)
        .itzDestinations()
    }

    private var usageCard: some View {
        ITzCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Today")
                        .font(ITz.Fonts.micro)
                        .foregroundStyle(ITz.textTertiary)
                    Spacer()
                    ITzBadge(text: "Free plan", tint: ITz.textSecondary)
                }
                meter(label: "AI messages", used: 7, total: 20)
                meter(label: "AI images", used: 0, total: 0)
            }
        }
    }

    private func meter(label: String, used: Int, total: Int) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(label).font(ITz.Fonts.caption).foregroundStyle(ITz.textSecondary)
                Spacer()
                Text(total == 0 ? "Not included" : "\(used) / \(total)")
                    .font(ITz.Fonts.caption)
                    .foregroundStyle(ITz.textTertiary)
            }
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(ITz.raised)
                    Capsule()
                        .fill(ITz.brand)
                        .frame(width: total == 0 ? 0 : proxy.size.width * min(1, Double(used) / Double(total)))
                }
            }
            .frame(height: 6)
        }
    }

    private func planCard(_ plan: MockPlan) -> some View {
        Button {
            ITzHaptic.select()
            withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) { selected = plan.id }
        } label: {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .firstTextBaseline) {
                    Text(plan.name)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(ITz.textPrimary)
                    if plan.highlight { ITzBadge(text: "Popular") }
                    Spacer()
                    Text("$\(plan.price)")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundStyle(ITz.textPrimary)
                    Text("/ \(plan.period)")
                        .font(.system(size: 10.5))
                        .foregroundStyle(ITz.textTertiary)
                }
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(plan.features, id: \.self) { feature in
                        HStack(spacing: 8) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 11))
                                .foregroundStyle(ITz.primarySoft)
                            Text(feature)
                                .font(ITz.Fonts.callout)
                                .foregroundStyle(ITz.textSecondary)
                        }
                    }
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                selected == plan.id ? ITz.brandSoft : ITz.surface,
                in: RoundedRectangle(cornerRadius: ITz.Radius.lg, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: ITz.Radius.lg, style: .continuous)
                    .strokeBorder(selected == plan.id ? ITz.primary.opacity(0.55) : ITz.hairline, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}
