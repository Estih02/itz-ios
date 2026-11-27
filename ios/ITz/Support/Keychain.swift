import Foundation
import Security

enum Keychain {
    enum KeychainError: LocalizedError {
        case unhandled(OSStatus)

        var errorDescription: String? {
            switch self {
            case .unhandled(let status):
                return "Keychain error \(status). The TDLib database key could not be stored."
            }
        }
    }

    private static let service = "app.itz.tdlib"
    private static let account = "database-encryption-key"

    /// The TDLib database encryption key, created once per install.
    ///
    /// Stored device-only and readable after the first unlock, which TDLib needs
    /// when it is woken in the background. A key that fails to persist would
    /// change on the next launch and make the existing database unreadable, so
    /// every write is read back and verified.
    static func databaseKey() throws -> String {
        if let existing = try read() {
            return existing
        }

        var bytes = [UInt8](repeating: 0, count: 32)
        let randomStatus = SecRandomCopyBytes(kSecRandomDefault, bytes.count, &bytes)
        guard randomStatus == errSecSuccess else {
            throw KeychainError.unhandled(randomStatus)
        }

        let value = Data(bytes).base64EncodedString()
        try write(value)

        guard let stored = try read(), stored == value else {
            throw KeychainError.unhandled(errSecInternalError)
        }
        return stored
    }

    private static func read() throws -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne,
        ]

        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)
        if status == errSecItemNotFound {
            return nil
        }
        guard status == errSecSuccess else {
            throw KeychainError.unhandled(status)
        }
        guard let data = item as? Data, let value = String(data: data, encoding: .utf8) else {
            throw KeychainError.unhandled(errSecDecode)
        }
        return value
    }

    private static func write(_ value: String) throws {
        let attributes: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly,
            kSecValueData as String: Data(value.utf8),
        ]

        SecItemDelete(attributes as CFDictionary)
        let status = SecItemAdd(attributes as CFDictionary, nil)
        guard status == errSecSuccess else {
            throw KeychainError.unhandled(status)
        }
    }
}
