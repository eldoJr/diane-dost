import Foundation

struct User: Codable, Identifiable {
    let id: String
    let email: String
    let name: String
}

struct AuthResponse: Codable {
    let token: String
    let expiresAt: String
    let user: User

    enum CodingKeys: String, CodingKey {
        case token, user
        case expiresAt = "expiresAt"
    }
}

struct RegisterRequest: Codable {
    let email: String
    let password: String
    let name: String
    let timezone: String
}

struct LoginRequest: Codable {
    let email: String
    let password: String
}
