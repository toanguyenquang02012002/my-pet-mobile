import Combine
import Foundation

@MainActor
final class ChatViewModel: ObservableObject {
    @Published var draft = ""
    @Published private(set) var messages: [ChatMessage] = []
    @Published private(set) var statusMessage = "Chat chưa kết nối."
    @Published private(set) var isConnected = false

    private let service: ChatWebSocketService
    private var chatURL: URL?

    init(service: ChatWebSocketService = ChatWebSocketService()) {
        self.service = service
        bindService()
    }

    func configure(serverURL: String, roomId: String) {
        guard let baseURL = URL(string: serverURL.trimmingCharacters(in: .whitespacesAndNewlines)) else {
            statusMessage = "Server URL chat không hợp lệ."
            return
        }

        let cleanRoom = roomId.trimmingCharacters(in: .whitespacesAndNewlines)
        let environment = StreamEnvironment(
            name: .dev,
            serverBaseURL: baseURL,
            roomId: cleanRoom.isEmpty ? "dev" : cleanRoom,
            clientId: "iphone"
        )
        chatURL = environment.chatWebSocketURL
    }

    func connect() {
        guard let chatURL else {
            statusMessage = "Chưa có chat URL."
            return
        }
        service.connect(to: chatURL)
    }

    func disconnect() {
        service.disconnect()
        isConnected = false
        statusMessage = "Chat đã ngắt kết nối."
    }

    func sendChat() {
        send(type: .chatMessage)
    }

    func sendPetCommand() {
        send(type: .petCommand)
    }

    private func send(type: ChatMessageKind) {
        let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }

        if !service.isConnected {
            connect()
        }

        let clientMessageId = "ios-\(UUID().uuidString)"
        messages.append(ChatMessage(
            id: clientMessageId,
            type: type,
            clientMessageId: clientMessageId,
            fromClientId: "iphone",
            fromRole: "mobile",
            text: text,
            success: nil,
            sentAt: Date(),
            deliveryState: .pending
        ))
        draft = ""

        service.send(ChatInboundPayload(
            type: type.rawValue,
            clientMessageId: clientMessageId,
            text: text,
            success: nil
        ))
    }

    private func bindService() {
        service.onStatus = { [weak self] message in
            Task { @MainActor in
                self?.isConnected = true
                self?.statusMessage = message
            }
        }

        service.onDisconnect = { [weak self] reason in
            Task { @MainActor in
                self?.isConnected = false
                self?.statusMessage = reason.map { "Chat mất kết nối: \($0)" } ?? "Chat mất kết nối."
            }
        }

        service.onEvent = { [weak self] payload in
            Task { @MainActor in
                self?.handle(payload)
            }
        }
    }

    private func handle(_ payload: ChatOutboundPayload) {
        guard let kind = ChatMessageKind(rawValue: payload.type) else { return }

        switch kind {
        case .messageAck:
            if let clientMessageId = payload.clientMessageId,
               let index = messages.firstIndex(where: { $0.clientMessageId == clientMessageId }) {
                messages[index].deliveryState = .sent
            }
        case .error:
            statusMessage = payload.message ?? "Chat lỗi."
        case .typing:
            break
        case .chatMessage, .petCommand, .commandResult:
            if let clientMessageId = payload.clientMessageId,
               payload.fromRole == "mobile",
               messages.contains(where: { $0.clientMessageId == clientMessageId }) {
                return
            }

            messages.append(ChatMessage(
                id: payload.messageId ?? UUID().uuidString,
                type: kind,
                clientMessageId: payload.clientMessageId,
                fromClientId: payload.fromClientId,
                fromRole: payload.fromRole,
                text: payload.text,
                success: payload.success,
                sentAt: nil,
                deliveryState: .sent
            ))
        }
    }
}
