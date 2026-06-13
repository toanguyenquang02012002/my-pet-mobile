import Foundation

enum ChatMessageKind: String, Codable {
    case chatMessage = "chat_message"
    case petCommand = "pet_command"
    case commandResult = "command_result"
    case messageAck = "message_ack"
    case typing
    case error
}

struct ChatMessage: Identifiable, Codable, Equatable {
    let id: String
    let type: ChatMessageKind
    let clientMessageId: String?
    let fromClientId: String?
    let fromRole: String?
    let text: String?
    let success: Bool?
    let sentAt: Date?
    var deliveryState: ChatDeliveryState = .sent

    var isFromMobile: Bool {
        fromRole == "mobile"
    }
}

enum ChatDeliveryState: String, Codable {
    case pending
    case sent
    case failed
}

struct ChatInboundPayload: Encodable {
    let type: String
    let clientMessageId: String
    let text: String
    let success: Bool?
}

struct ChatOutboundPayload: Decodable {
    let type: String
    let roomId: String?
    let messageId: String?
    let clientMessageId: String?
    let fromClientId: String?
    let fromRole: String?
    let text: String?
    let isTyping: Bool?
    let success: Bool?
    let sentAt: String?
    let code: String?
    let message: String?
}
