import Foundation

final class ChatWebSocketService {
    private var webSocketTask: URLSessionWebSocketTask?
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder
    private var isDisconnecting = false

    var onEvent: ((ChatOutboundPayload) -> Void)?
    var onStatus: ((String) -> Void)?
    var onDisconnect: ((String?) -> Void)?

    init() {
        encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601

        decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
    }

    var isConnected: Bool {
        webSocketTask != nil
    }

    func connect(to url: URL) {
        disconnect()
        isDisconnecting = false

        let task = URLSession.shared.webSocketTask(with: url)
        webSocketTask = task
        task.resume()
        onStatus?("Đang kết nối chat...")

        task.sendPing { [weak self, weak task] error in
            guard let self, let task, self.webSocketTask === task else { return }
            if let error {
                self.onDisconnect?("Chat ping lỗi: \(error.localizedDescription)")
            } else {
                self.onStatus?("Chat đã kết nối.")
            }
        }

        receiveLoop(task)
    }

    func send(_ payload: ChatInboundPayload) {
        guard let webSocketTask else {
            onDisconnect?("Chat chưa kết nối.")
            return
        }

        do {
            let data = try encoder.encode(payload)
            guard let text = String(data: data, encoding: .utf8) else { return }
            webSocketTask.send(.string(text)) { [weak self] error in
                if let error {
                    self?.onDisconnect?("Gửi chat lỗi: \(error.localizedDescription)")
                }
            }
        } catch {
            onDisconnect?("Encode chat lỗi: \(error.localizedDescription)")
        }
    }

    func disconnect() {
        isDisconnecting = true
        webSocketTask?.cancel(with: .goingAway, reason: nil)
        webSocketTask = nil
    }

    private func receiveLoop(_ task: URLSessionWebSocketTask) {
        task.receive { [weak self, weak task] result in
            guard let self, let task, self.webSocketTask === task else { return }

            switch result {
            case .success(let message):
                if case .string(let text) = message {
                    self.handle(text)
                }
                self.receiveLoop(task)

            case .failure(let error):
                self.webSocketTask = nil
                if !self.isDisconnecting {
                    self.onDisconnect?(error.localizedDescription)
                }
            }
        }
    }

    private func handle(_ text: String) {
        guard let data = text.data(using: .utf8) else { return }
        do {
            onEvent?(try decoder.decode(ChatOutboundPayload.self, from: data))
        } catch {
            onStatus?("Chat message không hợp lệ.")
        }
    }
}
