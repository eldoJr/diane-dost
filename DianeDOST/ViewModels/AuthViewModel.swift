import Foundation
import Combine

@MainActor
final class AuthViewModel: ObservableObject {
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let api = APIClient.shared
    private let auth = AuthManager.shared

    func login(email: String, password: String) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        #if DEBUG
        // Offline admin login while the server is down. Debug builds only.
        // The token is fake, so any API call that reaches a live server gets
        // a 401 and logs the session out.
        if email.trimmingCharacters(in: .whitespaces).lowercased() == "admin", password == "admin123" {
            let expiry = ISO8601DateFormatter().string(from: Date().addingTimeInterval(60 * 60 * 24 * 30))
            auth.save(
                token: "debug-offline-admin-token",
                expiresAt: expiry,
                user: User(id: "debug-admin", email: "admin", name: "Admin")
            )
            return
        }
        #endif

        do {
            let response: AuthResponse = try await api.request(
                .login,
                body: LoginRequest(email: email, password: password)
            )
            auth.save(token: response.token, expiresAt: response.expiresAt, user: response.user)
        } catch {
            errorMessage = (error as? APIError)?.errorDescription ?? error.localizedDescription
        }
    }

    func register(name: String, email: String, password: String) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            let tz = TimeZone.current.identifier
            let response: AuthResponse = try await api.request(
                .register,
                body: RegisterRequest(email: email, password: password, name: name, timezone: tz)
            )
            auth.save(token: response.token, expiresAt: response.expiresAt, user: response.user)
        } catch {
            errorMessage = (error as? APIError)?.errorDescription ?? error.localizedDescription
        }
    }
}
