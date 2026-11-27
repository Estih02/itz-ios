import SwiftUI

// MARK: - Splash

struct ITzSplashView: View {
    let onContinue: () -> Void
    @State private var appeared = false

    var body: some View {
        ZStack {
            ITz.screen.ignoresSafeArea()
            Circle()
                .fill(ITz.primary.opacity(0.22))
                .frame(width: 320, height: 320)
                .blur(radius: 130)

            VStack(spacing: 18) {
                ITzLogoMark(size: 92)
                    .scaleEffect(appeared ? 1 : 0.86)
                    .opacity(appeared ? 1 : 0)
                Text("ITz")
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundStyle(ITz.textPrimary)
                Text("More than a messenger")
                    .font(ITz.Fonts.callout)
                    .foregroundStyle(ITz.textSecondary)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) { appeared = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.3) { onContinue() }
        }
    }
}

// MARK: - Onboarding

struct ITzOnboardingView: View {
    let onFinish: () -> Void
    @State private var page = 0

    private let pages: [(icon: String, title: String, body: String)] = [
        ("sparkles", "Your AI-Powered Digital World", "An assistant that writes, translates, summarises and creates beside you."),
        ("lock.shield", "Private by design", "Conversations stay with the people in them. Nothing is shared beyond your chats."),
        ("photo.artframe", "Create without leaving", "Photo Studio and Voice AI live in the same place you talk."),
    ]

    var body: some View {
        ZStack {
            ITz.screen.ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    ITzWordmark(size: 26)
                    Spacer()
                    Button("Skip", action: onFinish)
                        .font(ITz.Fonts.caption)
                        .foregroundStyle(ITz.textTertiary)
                }
                .padding(.horizontal, 24)
                .padding(.top, 12)

                TabView(selection: $page) {
                    ForEach(Array(pages.enumerated()), id: \.offset) { index, item in
                        VStack(spacing: 22) {
                            ZStack {
                                Circle()
                                    .fill(ITz.brandSoft)
                                    .frame(width: 170, height: 170)
                                Image(systemName: item.icon)
                                    .font(.system(size: 56, weight: .light))
                                    .foregroundStyle(ITz.primarySoft)
                            }
                            VStack(spacing: 10) {
                                Text(item.title)
                                    .font(ITz.Fonts.title)
                                    .foregroundStyle(ITz.textPrimary)
                                    .multilineTextAlignment(.center)
                                Text(item.body)
                                    .font(ITz.Fonts.body)
                                    .foregroundStyle(ITz.textSecondary)
                                    .multilineTextAlignment(.center)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .padding(.horizontal, 34)
                        }
                        .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                HStack(spacing: 7) {
                    ForEach(pages.indices, id: \.self) { index in
                        Capsule()
                            .fill(index == page ? ITz.primarySoft : ITz.hairline)
                            .frame(width: index == page ? 22 : 7, height: 7)
                            .animation(.spring(response: 0.3, dampingFraction: 0.8), value: page)
                    }
                }
                .padding(.bottom, 26)

                ITzButton(page == pages.count - 1 ? "Get started" : "Continue") {
                    if page == pages.count - 1 {
                        onFinish()
                    } else {
                        withAnimation { page += 1 }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 28)
            }
        }
    }
}

// MARK: - Auth flow

enum ITzAuthStep {
    case welcome, phone, code, twoStep
}

struct ITzAuthFlowView: View {
    let onAuthenticated: () -> Void
    @State private var step: ITzAuthStep = .welcome
    @State private var phone = ""
    @State private var code = ""
    @State private var password = ""

    var body: some View {
        ZStack {
            ITz.screen.ignoresSafeArea()

            switch step {
            case .welcome:
                welcome
            case .phone:
                ITzPhoneLoginView(phone: $phone, onBack: { step = .welcome }, onNext: { step = .code })
            case .code:
                ITzCodeVerificationView(code: $code, phone: phone, onBack: { step = .phone }, onNext: { step = .twoStep })
            case .twoStep:
                ITzTwoStepView(password: $password, onBack: { step = .code }, onNext: onAuthenticated)
            }
        }
        .navigationBarBackButtonHidden()
    }

    private var welcome: some View {
        VStack(spacing: 0) {
            Spacer()
            ITzLogoMark(size: 84)
            Text("More Than a Messenger.")
                .font(ITz.Fonts.display)
                .foregroundStyle(ITz.textPrimary)
                .multilineTextAlignment(.center)
                .padding(.top, 22)
            Text("Your AI-Powered Digital World.")
                .font(ITz.Fonts.body)
                .foregroundStyle(ITz.textSecondary)
                .padding(.top, 6)
            Spacer()

            VStack(spacing: 12) {
                ITzButton("Continue with phone", icon: "phone.fill") { step = .phone }
                ITzButton("Create an account", kind: .secondary) { step = .phone }
                Text("Signing in is handled by Telegram. Your number is never stored by ITz.")
                    .font(ITz.Fonts.micro)
                    .foregroundStyle(ITz.textTertiary)
                    .multilineTextAlignment(.center)
                    .padding(.top, 6)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 34)
        }
    }
}

struct ITzPhoneLoginView: View {
    @Binding var phone: String
    let onBack: () -> Void
    let onNext: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            ITzBackButton(action: onBack)
            Text("Your phone number")
                .font(ITz.Fonts.title)
                .foregroundStyle(ITz.textPrimary)
            Text("Telegram will send a login code to this number.")
                .font(ITz.Fonts.callout)
                .foregroundStyle(ITz.textSecondary)

            ITzField(title: "Phone number", placeholder: "+966 5X XXX XXXX", text: $phone, icon: "phone", keyboard: .phonePad)

            Spacer()

            ITzButton("Send code", isEnabled: phone.count > 6, action: onNext)
        }
        .padding(24)
    }
}

struct ITzCodeVerificationView: View {
    @Binding var code: String
    let phone: String
    let onBack: () -> Void
    let onNext: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            ITzBackButton(action: onBack)
            Text("Enter the code")
                .font(ITz.Fonts.title)
                .foregroundStyle(ITz.textPrimary)
            Text("Sent to \(phone.isEmpty ? "your number" : phone)")
                .font(ITz.Fonts.callout)
                .foregroundStyle(ITz.textSecondary)

            ITzField(title: "Login code", placeholder: "12345", text: $code, icon: "number", keyboard: .numberPad)

            Button("Resend code") {}
                .font(ITz.Fonts.caption)
                .foregroundStyle(ITz.primarySoft)

            Spacer()

            ITzButton("Verify", isEnabled: code.count >= 4, action: onNext)
        }
        .padding(24)
    }
}

struct ITzTwoStepView: View {
    @Binding var password: String
    let onBack: () -> Void
    let onNext: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            ITzBackButton(action: onBack)
            Text("Two-step verification")
                .font(ITz.Fonts.title)
                .foregroundStyle(ITz.textPrimary)
            Text("This account is protected by a password you set in Telegram.")
                .font(ITz.Fonts.callout)
                .foregroundStyle(ITz.textSecondary)

            ITzField(title: "Password", placeholder: "Your password", text: $password, icon: "lock", isSecure: true)

            Spacer()

            ITzButton("Unlock ITz", isEnabled: password.count > 2, action: onNext)
        }
        .padding(24)
    }
}

struct ITzBackButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "chevron.left")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(ITz.textSecondary)
                .frame(width: 36, height: 36)
                .background(ITz.elevated, in: Circle())
        }
        .buttonStyle(.plain)
    }
}
