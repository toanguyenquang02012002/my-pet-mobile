import Combine
import Foundation

@MainActor
final class AuthSessionViewModel: ObservableObject {
    @Published private(set) var user: AuthUser?
    @Published private(set) var isAuthenticating = false
    @Published var errorMessage: String?

    private let authService: AuthServicing

    convenience init() {
        self.init(authService: LocalAuthService())
    }

    init(authService: AuthServicing) {
        self.authService = authService
        self.user = authService.currentUser
    }

    var isAuthenticated: Bool {
        user != nil
    }

    func signIn(email: String, password: String) async {
        guard !isAuthenticating else { return }

        isAuthenticating = true
        errorMessage = nil
        defer { isAuthenticating = false }

        do {
            user = try await authService.signIn(email: email, password: password)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func signOut() {
        authService.signOut()
        user = nil
        errorMessage = nil
    }
}
