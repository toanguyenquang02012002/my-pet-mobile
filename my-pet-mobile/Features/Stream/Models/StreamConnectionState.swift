import Foundation

enum StreamConnectionState: Equatable {
    case idle
    case connecting(URL)
    case connected(URL)
    case disconnected
    case failed(String)

    var title: String {
        switch self {
        case .idle:
            return "Chưa kết nối"
        case .connecting:
            return "Đang kết nối"
        case .connected:
            return "Đang live"
        case .disconnected:
            return "Đã ngắt kết nối"
        case .failed:
            return "Lỗi kết nối"
        }
    }
}
