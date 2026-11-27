import Foundation

/// One JSON object from TDLib: either an update or the response to a request.
struct TDLibObject: @unchecked Sendable {
    let type: String
    let json: [String: Any]
}

/// Owns one TDLib client instance.
///
/// Threading contract, taken from td_json_client.h:
/// - `td_receive` must never be called from more than one thread, so exactly one
///   dedicated thread owns it and yields every update in arrival order.
/// - `td_send` may be called from any thread; it parses the JSON synchronously.
/// - Requests are correlated by a generated `@extra`, echoed back on the response.
final class TDLibClient: @unchecked Sendable {
    enum ClientError: Error {
        case timedOut
        case invalidJSON
    }

    private let clientId: Int32
    private let stateQueue = DispatchQueue(label: "app.itz.tdlib.state")
    private var pending: [String: CheckedContinuation<TDLibObject, Error>] = [:]
    private var running = true
    private let continuation: AsyncStream<TDLibObject>.Continuation

    /// Ordered stream of updates. Intended for a single consumer.
    let updates: AsyncStream<TDLibObject>

    init(logVerbosity: Int32 = 1) {
        td_set_log_verbosity_level(logVerbosity)
        self.clientId = td_create_client_id()

        var captured: AsyncStream<TDLibObject>.Continuation!
        self.updates = AsyncStream(bufferingPolicy: .bufferingNewest(4000)) { captured = $0 }
        self.continuation = captured

        let thread = Thread { [weak self] in self?.receiveLoop() }
        thread.name = "app.itz.tdlib.receiver"
        thread.qualityOfService = .userInitiated
        thread.start()
    }

    // MARK: - Receiving

    private func receiveLoop() {
        while stateQueue.sync(execute: { running }) {
            guard let raw = td_receive(1.0) else { continue }
            handle(String(cString: raw))
        }
        continuation.finish()
    }

    private func handle(_ text: String) {
        guard
            let data = text.data(using: .utf8),
            let raw = try? JSONSerialization.jsonObject(with: data),
            let object = raw as? [String: Any],
            let type = object["@type"] as? String
        else {
            return
        }

        let decoded = TDLibObject(type: type, json: object)

        guard let extra = object["@extra"] as? String else {
            // An update. Yielded on the single receiver thread, so order holds.
            continuation.yield(decoded)
            return
        }

        stateQueue.async {
            if let waiter = self.pending.removeValue(forKey: extra) {
                waiter.resume(returning: decoded)
            } else {
                // Arrived after its timeout.
                self.continuation.yield(decoded)
            }
        }
    }

    // MARK: - Sending

    /// Sends a request and awaits the response carrying the same `@extra`.
    func request(_ payload: [String: Any], timeout: TimeInterval = 60) async throws -> TDLibObject {
        let extra = UUID().uuidString
        var body = payload
        body["@extra"] = extra

        let data = try JSONSerialization.data(withJSONObject: body)
        let json = String(decoding: data, as: UTF8.self)

        return try await withCheckedThrowingContinuation { continuation in
            stateQueue.async {
                self.pending[extra] = continuation
                json.withCString { td_send(self.clientId, $0) }
                self.stateQueue.asyncAfter(deadline: .now() + timeout) {
                    if let late = self.pending.removeValue(forKey: extra) {
                        late.resume(throwing: ClientError.timedOut)
                    }
                }
            }
        }
    }

    /// Fire-and-forget send, for requests whose response carries nothing needed.
    func send(_ payload: [String: Any]) {
        guard let data = try? JSONSerialization.data(withJSONObject: payload) else { return }
        let json = String(decoding: data, as: UTF8.self)
        stateQueue.async { json.withCString { td_send(self.clientId, $0) } }
    }

    /// Closes the TDLib instance and stops the receiver.
    func close() async {
        _ = try? await request(["@type": "close"], timeout: 20)
        stateQueue.sync { running = false }
    }
}
