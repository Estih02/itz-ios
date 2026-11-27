import SwiftUI

extension Color {
    init(hex: UInt32) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: 1
        )
    }
}

/// The single source of visual truth for the ITz iOS app.
/// Mirrors the web tokens in src/index.css: same palette, same rhythm.
enum ITz {
    // MARK: Palette
    static let background = Color(hex: 0x07050E)
    static let surface = Color(hex: 0x0E0A1A)
    static let elevated = Color(hex: 0x151024)
    static let raised = Color(hex: 0x1C1530)
    static let hairline = Color(hex: 0x261C3C)
    static let primary = Color(hex: 0xA855F7)
    static let primarySoft = Color(hex: 0xC084FC)
    static let primaryDeep = Color(hex: 0x6D28D9)
    static let textPrimary = Color(hex: 0xF6F3FF)
    static let textSecondary = Color(hex: 0xA79FC0)
    static let textTertiary = Color(hex: 0x6E6488)
    static let success = Color(hex: 0x34D399)
    static let warning = Color(hex: 0xFBBF24)
    static let danger = Color(hex: 0xFB7185)

    // MARK: Gradients
    static let brand = LinearGradient(
        colors: [Color(hex: 0xC084FC), Color(hex: 0x7C3AED)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
    static let brandSoft = LinearGradient(
        colors: [Color(hex: 0xA855F7).opacity(0.20), Color(hex: 0x6D28D9).opacity(0.05)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
    static let screen = LinearGradient(
        colors: [Color(hex: 0x0A0714), Color(hex: 0x07050E)],
        startPoint: .top, endPoint: .bottom
    )

    // MARK: Spacing
    enum Space {
        static let xs: CGFloat = 6
        static let sm: CGFloat = 10
        static let md: CGFloat = 16
        static let lg: CGFloat = 22
        static let xl: CGFloat = 32
        static let xxl: CGFloat = 48
    }

    // MARK: Radius
    enum Radius {
        static let sm: CGFloat = 10
        static let md: CGFloat = 16
        static let lg: CGFloat = 22
        static let xl: CGFloat = 28
        static let pill: CGFloat = 999
    }

    // MARK: Typography
    enum Fonts {
        static let display = Font.system(size: 34, weight: .bold, design: .rounded)
        static let title = Font.system(size: 24, weight: .semibold, design: .rounded)
        static let headline = Font.system(size: 18, weight: .semibold)
        static let body = Font.system(size: 15, weight: .regular)
        static let callout = Font.system(size: 14, weight: .regular)
        static let caption = Font.system(size: 12, weight: .medium)
        static let micro = Font.system(size: 10.5, weight: .semibold)
    }
}

// MARK: - Screen background

private struct ITzScreenBackground: ViewModifier {
    func body(content: Content) -> some View {
        content.background {
            ZStack {
                ITz.screen
                Circle()
                    .fill(ITz.primary.opacity(0.16))
                    .frame(width: 360, height: 360)
                    .blur(radius: 130)
                    .offset(x: -150, y: -280)
                Circle()
                    .fill(Color(hex: 0xD946EF).opacity(0.10))
                    .frame(width: 300, height: 300)
                    .blur(radius: 140)
                    .offset(x: 160, y: 160)
            }
            .ignoresSafeArea()
        }
    }
}

extension View {
    /// Deep-black violet canvas with the two ambient brand glows.
    func itzScreen() -> some View { modifier(ITzScreenBackground()) }

    func itzGlow(_ color: Color = ITz.primary, radius: CGFloat = 24) -> some View {
        shadow(color: color.opacity(0.42), radius: radius, x: 0, y: 12)
    }

    func itzCardSurface(radius: CGFloat = ITz.Radius.lg) -> some View {
        background(ITz.surface, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(ITz.hairline, lineWidth: 1)
            )
    }
}

// MARK: - Haptics

enum ITzHaptic {
    static func tap() {
        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
    }
    static func select() {
        UISelectionFeedbackGenerator().selectionChanged()
    }
}
