import Combine
import Foundation

@MainActor
final class HomeViewModel: ObservableObject {
    @Published private(set) var petStatus = "Sẵn sàng theo dõi live stream."
    @Published private(set) var quickStats: [HomeStat] = [
        HomeStat(title: "Camera", value: "Online"),
        HomeStat(title: "Room", value: "dev"),
        HomeStat(title: "Mode", value: "Live")
    ]
}

struct HomeStat: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let value: String
}
