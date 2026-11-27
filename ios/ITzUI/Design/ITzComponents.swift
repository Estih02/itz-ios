import SwiftUI
import UIKit

enum ITzButtonKind { case primary, secondary, ghost, danger }

struct ITzButton: View {
    private let title: String
    private let icon: String?
    private let kind: ITzButtonKind
    private let isLoading: Bool
    private let isEnabled: Bool
    private let action: () -> Void

    init(
        _ title: String,
        icon: String? = nil,
        kind: ITzButtonKind = .primary,
        isLoading: Bool = false,
        isEnabled: Bool = true,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.icon = icon
        self.kind = kind
        self.isLoading = isLoading
        self.isEnabled = isEnabled
        self.action = action
    }

    var body: some View {
        Button {
            ITzHaptic.tap()
            action()
        } label: {
            HStack(spacing: 8) {
                if isLoading {
                    ProgressView().tint(foreground).scaleEffect(0.8)
                } else if let icon {
                    Image(systemName: icon).font(.system(size: 15, weight: .semibold))
                }
                Text(title).font(.system(size: 15.5, weight: .semibold))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .foregroundStyle(foreground)
            .background(fill)
            .clipShape(RoundedRectangle(cornerRadius: ITz.Radius.md, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: ITz.Radius.md, style: .continuous)
                    .strokeBorder(stroke, lineWidth: 1)
            )
            .shadow(color: kind == .primary ? ITz.primary.opacity(0.40) : .clear, radius: 20, x: 0, y: 10)
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled || isLoading)
        .opacity(isEnabled ? 1 : 0.45)
    }

    @ViewBuilder private var fill: some View {
        switch kind {
        case .primary: ITz.brand
        case .secondary: ITz.elevated
        case .ghost: Color.clear
        case .danger: ITz.danger.opacity(0.16)
        }
    }

    private var foreground: Color {
        switch kind {
        case .primary: .white
        case .secondary: ITz.textPrimary
        case .ghost: ITz.primarySoft
        case .danger: ITz.danger
        }
    }

    private var stroke: Color {
        switch kind {
        case .primary: .clear
        case .secondary: ITz.hairline
        case .ghost: ITz.hairline
        case .danger: ITz.danger.opacity(0.35)
        }
    }
}

struct ITzCard<Content: View>: View {
    var padding: CGFloat = ITz.Space.md
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .itzCardSurface()
    }
}

struct ITzField: View {
    let title: String
    let placeholder: String
    @Binding var text: String
    var icon: String? = nil
    var isSecure: Bool = false
    var keyboard: UIKeyboardType = .default

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(ITz.Fonts.caption)
                .foregroundStyle(ITz.textTertiary)

            HStack(spacing: 10) {
                if let icon {
                    Image(systemName: icon)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(ITz.textTertiary)
                }
                Group {
                    if isSecure {
                        SecureField(placeholder, text: $text)
                    } else {
                        TextField(placeholder, text: $text).keyboardType(keyboard)
                    }
                }
                .font(ITz.Fonts.body)
                .foregroundStyle(ITz.textPrimary)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 13)
            .background(ITz.elevated, in: RoundedRectangle(cornerRadius: ITz.Radius.md, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: ITz.Radius.md, style: .continuous)
                    .strokeBorder(ITz.hairline, lineWidth: 1)
            )
        }
    }
}

struct ITzAvatar: View {
    let symbol: String
    var accent: UInt32 = 0x7C3AED
    var size: CGFloat = 48

    var body: some View {
        ZStack {
            Circle().fill(
                LinearGradient(
                    colors: [Color(hex: accent), Color(hex: accent).opacity(0.5)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            Image(systemName: symbol)
                .font(.system(size: size * 0.38, weight: .semibold))
                .foregroundStyle(.white)
        }
        .frame(width: size, height: size)
        .overlay(Circle().strokeBorder(.white.opacity(0.08), lineWidth: 1))
    }
}

struct ITzBadge: View {
    let text: String
    var tint: Color = ITz.primarySoft

    var body: some View {
        Text(text)
            .font(ITz.Fonts.micro)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(tint.opacity(0.16), in: Capsule())
            .foregroundStyle(tint)
    }
}

struct ITzSectionHeader: View {
    let title: String
    var actionTitle: String? = nil
    var onAction: (() -> Void)? = nil

    var body: some View {
        HStack {
            Text(title.uppercased())
                .font(.system(size: 11, weight: .semibold))
                .tracking(1.5)
                .foregroundStyle(ITz.textTertiary)
            Spacer()
            if let actionTitle, let onAction {
                Button(action: onAction) {
                    Text(actionTitle)
                        .font(ITz.Fonts.caption)
                        .foregroundStyle(ITz.primarySoft)
                }
            }
        }
    }
}

struct ITzEmptyState: View {
    let icon: String
    let title: String
    let message: String
    var actionTitle: String? = nil
    var onAction: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle().fill(ITz.primary.opacity(0.10)).frame(width: 68, height: 68)
                Image(systemName: icon)
                    .font(.system(size: 25, weight: .light))
                    .foregroundStyle(ITz.primarySoft)
            }
            Text(title)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(ITz.textPrimary)
            Text(message)
                .font(ITz.Fonts.callout)
                .foregroundStyle(ITz.textSecondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            if let actionTitle, let onAction {
                ITzButton(actionTitle, kind: .secondary, action: onAction)
                    .frame(maxWidth: 220)
                    .padding(.top, 4)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 32)
        .padding(.vertical, 44)
    }
}

struct ITzErrorState: View {
    let message: String
    var retry: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 22, weight: .light))
                .foregroundStyle(ITz.warning)
            Text(message)
                .font(ITz.Fonts.callout)
                .foregroundStyle(ITz.textSecondary)
                .multilineTextAlignment(.center)
            if let retry {
                Button("Try again", action: retry)
                    .font(ITz.Fonts.caption)
                    .foregroundStyle(ITz.primarySoft)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 28)
        .padding(.vertical, 36)
        .background(ITz.surface, in: RoundedRectangle(cornerRadius: ITz.Radius.lg, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: ITz.Radius.lg, style: .continuous)
                .strokeBorder(ITz.warning.opacity(0.25), lineWidth: 1)
        )
    }
}

struct ITzSkeleton: View {
    var height: CGFloat = 14
    var width: CGFloat? = nil
    @State private var shift = false

    var body: some View {
        RoundedRectangle(cornerRadius: 6, style: .continuous)
            .fill(ITz.raised)
            .frame(width: width, height: height)
            .overlay(
                LinearGradient(
                    colors: [.clear, ITz.primary.opacity(0.18), .clear],
                    startPoint: .leading,
                    endPoint: .trailing
                )
                .offset(x: shift ? 140 : -140)
                .mask(RoundedRectangle(cornerRadius: 6, style: .continuous))
            )
            .clipped()
            .onAppear {
                withAnimation(.linear(duration: 1.4).repeatForever(autoreverses: false)) {
                    shift = true
                }
            }
    }
}

struct ITzListRow<Trailing: View>: View {
    let icon: String
    let title: String
    var subtitle: String? = nil
    var tint: Color = ITz.primarySoft
    @ViewBuilder var trailing: Trailing

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .fill(tint.opacity(0.14))
                    .frame(width: 36, height: 36)
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(tint)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 14.5, weight: .medium))
                    .foregroundStyle(ITz.textPrimary)
                if let subtitle {
                    Text(subtitle)
                        .font(ITz.Fonts.caption)
                        .foregroundStyle(ITz.textTertiary)
                }
            }
            Spacer(minLength: 8)
            trailing
        }
        .padding(.vertical, 9)
    }
}
