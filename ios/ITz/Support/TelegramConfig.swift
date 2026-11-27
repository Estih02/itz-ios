import Foundation

enum TelegramConfig {
    struct Config {
        let apiId: Int32
        let apiHash: String
    }

    struct Missing: LocalizedError {
        let key: String
        var errorDescription: String? {
            "\(key) is not configured. Set TD_API_ID and TD_API_HASH as build settings."
        }
    }

    /// Reads the Telegram application credentials from Info.plist, which Xcode
    /// fills from the TD_API_ID and TD_API_HASH build settings. Those come from
    /// GitHub Secrets in CI and are never committed.
    static func load() throws -> Config {
        let idString = Bundle.main.object(forInfoDictionaryKey: "TD_API_ID") as? String ?? ""
        guard let apiId = Int32(idString), apiId > 0 else {
            throw Missing(key: "TD_API_ID")
        }

        let apiHash = (Bundle.main.object(forInfoDictionaryKey: "TD_API_HASH") as? String ?? "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard apiHash.count == 32 else {
            throw Missing(key: "TD_API_HASH")
        }

        return Config(apiId: apiId, apiHash: apiHash)
    }
}
