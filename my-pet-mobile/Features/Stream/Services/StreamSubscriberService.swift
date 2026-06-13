import Foundation

final class StreamSubscriberService {
    private var webSocketTask: URLSessionWebSocketTask?
    private var isDisconnecting = false

    var onFrame: ((Data) -> Void)?
    var onStatus: ((String) -> Void)?
    var onDisconnect: ((String?) -> Void)?
    var onPeerTyping: ((String) -> Void)?

    var isConnected: Bool {
        webSocketTask != nil
    }

    func connect(to url: URL) {
        disconnect()
        isDisconnecting = false

        let task = URLSession.shared.webSocketTask(with: url)
        webSocketTask = task
        task.resume()
        onStatus?("Đang kết nối \(url.absoluteString)")

        task.sendPing { [weak self, weak task] error in
            guard let self, let task, self.webSocketTask === task else { return }
            if let error {
                self.onDisconnect?("Ping lỗi: \(error.localizedDescription)")
            } else {
                self.onStatus?("Đã kết nối BE, đang chờ frame.")
            }
        }

        receiveLoop(task)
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
                switch message {
                case .data(let data):
                    self.onFrame?(data)                    
                case .string(let text):
                    self.onStatus?(text)
                    self.onPeerTyping?("")
                @unknown default:
                    break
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
}
