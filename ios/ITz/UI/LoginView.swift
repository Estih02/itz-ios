import SwiftUI

struct LoginView: View {
    @EnvironmentObject private var session: TelegramSession
    @State private var field = ""

    private var title: String {
        switch session.stage {
        case .needCode:
            return "Enter the code Telegram sent you"
        case .needPassword:
            return "Enter your two-step password"
        default:
            return "Enter your phone number"
        }
    }

    private var placeholder: String {
        switch session.stage {
        case .needCode:
            return "Login code"
        case .needPassword:
            return "Password"
        default:
            return "+9665XXXXXXXX"
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("ITz")
                .font(.largeTitle.bold())
                .foregroundStyle(.white)

            Text(title)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            input

            if let error = session.errorText {
                Text(error)
                    .font(.footnote)
                    .foregroundStyle(.red)
            }

            Button(action: submit) {
                HStack(spacing: 8) {
                    if session.busy {
                        ProgressView().tint(.white)
                    }
                    Text("Continue").fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
            }
            .background(Color.purple, in: RoundedRectangle(cornerRadius: 14))
            .foregroundStyle(.white)
            .disabled(session.busy || field.trimmingCharacters(in: .whitespaces).isEmpty)

            Spacer()
        }
        .padding(24)
    }

    @ViewBuilder
    private var input: some View {
        Group {
            if session.stage == .needPassword {
                SecureField(placeholder, text: $field)
            } else {
                TextField(placeholder, text: $field)
                    .keyboardType(session.stage == .needPhone ? .phonePad : .numberPad)
            }
        }
        .textContentType(session.stage == .needPassword ? .password : .oneTimeCode)
        .autocorrectionDisabled()
        .textInputAutocapitalization(.never)
        .padding(14)
        .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 14))
        .foregroundStyle(.white)
    }

    private func submit() {
        let value = field.trimmingCharacters(in: .whitespaces)
        guard !value.isEmpty else { return }
        field = ""

        Task {
            switch session.stage {
            case .needCode:
                await session.submit(code: value)
            case .needPassword:
                await session.submit(password: value)
            default:
                await session.submit(phone: value)
            }
        }
    }
}
