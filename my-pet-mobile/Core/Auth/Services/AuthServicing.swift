import Foundation

protocol AuthServicing {
    var currentUser: AuthUser? { get }

    func signIn(email: String, password: String) async throws -> AuthUser
    func signOut()
}
