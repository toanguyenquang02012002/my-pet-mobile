import Foundation

struct AuthUser: Codable, Equatable, Identifiable {
    let id: UUID
    let email: String
    let displayName: String

    var initials: String {
        let parts = displayName
            .split(separator: " ")
            .prefix(2)
            .compactMap(\.first)
        return String(parts).uppercased()
    }
}
