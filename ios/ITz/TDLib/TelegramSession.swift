import Foundation
import SwiftUI
import UIKit

@MainActor
final class TelegramSession: ObservableObject {
    enum Stage: Equatable {
        case starting
        case needPhone
        case needCode
        case needPassword
        case ready
        case failed(String)
    }

    @Published private(set) var stage: Stage = .starting
    @Published private(set) var connection = "unknown"
    @Published private(set) var account = ""
    @Published private(set) var busy = false
    @Published private(set) var errorText: String?

    private var client: TDLibClient?
    private var listening: Task<Void, Never>?

    func start() async {
        guard client == nil else { return }

        let config: TelegramConfig.Config
        do {
            config = try TelegramConfig.load()
        } catch {
            stage = .failed(error.localizedDescription)
            return
        }

        let client = TDLibClient()
        self.client = client
        listening = Task { [weak self] in await self?.listen() }
        await sendTdlibParameters(config)
    }

    // MARK: - Authorization

    private func sendTdlibParameters(_ config: TelegramConfig.Config) async {
        let directories: (db: URL, files: URL)
        let key: String
        do {
            directories = try Self.makeDirectories()
            key = try Keychain.databaseKey()
        } catch {
            stage = .failed(error.localizedDescription)
            return
        }

        await perform(
            [
                "@type": "setTdlibParameters",
                "api_id": config.apiId,
                "api_hash": config.apiHash,
                "database_directory": directories.db.path,
                "files_directory": directories.files.path,
                // Bytes fields are base64 strings in the JSON interface.
                "database_encryption_key": key,
                "use_message_database": true,
                "use_file_database": true,
                "use_chat_info_database": true,
                "use_secret_chats": true,
                "use_test_dc": false,
                "system_language_code": Locale.current.language.languageCode?.identifier ?? "en",
                "device_model": UIDevice.current.model,
                "system_version": UIDevice.current.systemVersion,
                "application_version": Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0",
            ],
            timeout: 180
        )
    }

    private static func makeDirectories() throws -> (db: URL, files: URL) {
        let base = try FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )

        var root = base.appendingPathComponent("TDLib", isDirectory: true)
        let db = root.appendingPathComponent("db", isDirectory: true)
        let files = root.appendingPathComponent("files", isDirectory: true)
        try FileManager.default.createDirectory(at: db, withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: files, withIntermediateDirectories: true)

        // The session must never be restored onto another device.
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        try root.setResourceValues(values)

        return (db, files)
    }

    func submit(phone: String) async {
        await perform(["@type": "setAuthenticationPhoneNumber", "phone_number": phone])
    }

    func submit(code: String) async {
        await perform(["@type": "checkAuthenticationCode", "code": code])
    }

    func submit(password: String) async {
        await perform(["@type": "checkAuthenticationPassword", "password": password])
    }

    func signOut() async {
        await perform(["@type": "logOut"], timeout: 30)
    }

    private func perform(_ payload: [String: Any], timeout: TimeInterval = 60) async {
        guard let client else { return }

        busy = true
        errorText = nil
        defer { busy = false }

        do {
            _ = try await client.request(payload, timeout: timeout)
        } catch {
            // A rejected code or password must not end the flow: show it and let
            // the user try again.
            errorText = error.localizedDescription
        }
    }

    // MARK: - Updates

    private func listen() async {
        guard let client else { return }

        for await update in client.updates {
            switch update.type {
            case "updateAuthorizationState":
                guard
                    let state = update.json["authorization_state"] as? [String: Any],
                    let type = state["@type"] as? String
                else { continue }
                applyAuthorizationState(type)

            case "updateConnectionState":
                if let state = update.json["state"] as? [String: Any],
                   let type = state["@type"] as? String {
                    connection = type.replacingOccurrences(of: "connectionState", with: "")
                }

            default:
                break
            }
        }
    }

    private func applyAuthorizationState(_ type: String) {
        switch type {
        case "authorizationStateWaitPhoneNumber":
            stage = .needPhone
        case "authorizationStateWaitCode":
            stage = .needCode
        case "authorizationStateWaitPassword":
            stage = .needPassword
        case "authorizationStateReady":
            stage = .ready
            Task { [weak self] in await self?.loadAccount() }
        case "authorizationStateClosed":
            stage = .starting
        default:
            // Registration, QR and other states are outside Phase B scope.
            break
        }
    }

    private func loadAccount() async {
        guard let client else { return }
        guard
            let response = try? await client.request(["@type": "getMe"]),
            let id = response.json["id"] as? NSNumber
        else { return }

        let name = [response.json["first_name"], response.json["last_name"]]
            .compactMap { $0 as? String }
            .filter { !$0.isEmpty }
            .joined(separator: " ")

        account = "\(name) - id \(id.int64Value)"
    }
}
