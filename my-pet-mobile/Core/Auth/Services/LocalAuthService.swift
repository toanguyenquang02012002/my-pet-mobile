import Foundation

enum AuthError: LocalizedError {
    case invalidEmail
    case invalidPassword

    var errorDescription: String? {
        switch self {
        case .invalidEmail:
            return "Email không hợp lệ."
        case .invalidPassword:
            return "Mật khẩu phải có ít nhất 6 ký tự."
        }
    }
}

final class LocalAuthService: AuthServicing {
    private let defaults: UserDefaults
    private let userKey = "MYPET_AUTH_USER"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    var currentUser: AuthUser? {
        guard let data = defaults.data(forKey: userKey) else { return nil }
        return try? JSONDecoder().decode(AuthUser.self, from: data)
    }

    func signIn(email: String, password: String) async throws -> AuthUser {
        let normalizedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard normalizedEmail.contains("@"), normalizedEmail.contains(".") else {
            throw AuthError.invalidEmail
        }
        guard password.count >= 6 else {
            throw AuthError.invalidPassword
        }

        try await Task.sleep(nanoseconds: 350_000_000)

        let name = normalizedEmail
            .split(separator: "@")
            .first
            .map { String($0).replacingOccurrences(of: ".", with: " ").capitalized }
            ?? "Pet Owner"
        let user = AuthUser(id: UUID(), email: normalizedEmail, displayName: name)
        if let data = try? JSONEncoder().encode(user) {
            defaults.set(data, forKey: userKey)
        }
        return user
    }

    func signOut() {
        defaults.removeObject(forKey: userKey)
    }
}
