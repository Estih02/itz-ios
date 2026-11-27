import SwiftUI

/// The ITz mark. Original geometry: a soft squircle carrying the wordmark,
/// lit by the brand gradient. No third-party messenger identity is referenced.
struct ITzLogoMark: View {
    var size: CGFloat = 64

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.30, style: .continuous)
                .fill(ITz.brand)
                .frame(width: size, height: size)
                .shadow(color: ITz.primary.opacity(0.45), radius: size * 0.34, x: 0, y: size * 0.14)
            Text("ITz")
                .font(.system(size: size * 0.33, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
        }
    }
}

struct ITzWordmark: View {
    var size: CGFloat = 30

    var body: some View {
        HStack(spacing: 10) {
            ITzLogoMark(size: size)
            Text("ITz")
                .font(.system(size: size * 0.62, weight: .bold, design: .rounded))
                .foregroundStyle(ITz.textPrimary)
        }
    }
}
