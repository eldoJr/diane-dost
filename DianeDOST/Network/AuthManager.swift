import Foundation
import Security
import Combine

final class AuthManager: ObservableObject {
    static let shared = AuthManager()

    @Published private(set) var currentUser: User?
    @Published private(set) var isAuthenticated: Bool = false

    private let tokenKey     = "diane.jwt.token"
    private let userKey      = "diane.current.user"
    private let expiresAtKey = "diane.jwt.expiresAt"

    private var cancellable: AnyCancellable?

    private init() {
        loadSession()
        // Global 401 handler — any API call that gets unauthorized triggers logout
        cancellable = NotificationCenter.default
            .publisher(for: .dianeUnauthorized)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.logout() }
    }

    // MARK: - Public

    func save(token: String, expiresAt: String, user: User) {
        saveToKeychain(key: tokenKey, value: token)
        saveToKeychain(key: expiresAtKey, value: expiresAt)
        if let data = try? JSONEncoder().encode(user) {
            saveDataToKeychain(key: userKey, data: data)
        }
        DispatchQueue.main.async {
            self.currentUser = user
            self.isAuthenticated = true
        }
    }

    func token() -> String? {
        readFromKeychain(key: tokenKey)
    }

    func logout() {
        deleteFromKeychain(key: tokenKey)
        deleteFromKeychain(key: expiresAtKey)
        deleteFromKeychain(key: userKey)
        DispatchQueue.main.async {
            self.currentUser = nil
            self.isAuthenticated = false
        }
    }

    // MARK: - Private

    private func loadSession() {
        guard let token = readFromKeychain(key: tokenKey), !token.isEmpty else { return }

        // Check expiry before trusting the stored session
        if let expiresAtStr = readFromKeychain(key: expiresAtKey) {
            let formatter = ISO8601DateFormatter()
            formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
            let formatterNoMS = ISO8601DateFormatter()
            formatterNoMS.formatOptions = [.withInternetDateTime]
            let expiry = formatter.date(from: expiresAtStr) ?? formatterNoMS.date(from: expiresAtStr)
            if let expiry, expiry <= Date() {
                logout()
                return
            }
        }

        guard let data = readDataFromKeychain(key: userKey),
              let user = try? JSONDecoder().decode(User.self, from: data) else { return }
        currentUser = user
        isAuthenticated = true
    }

    // MARK: - Keychain helpers (String)

    private func saveToKeychain(key: String, value: String) {
        saveDataToKeychain(key: key, data: Data(value.utf8))
    }

    private func readFromKeychain(key: String) -> String? {
        guard let data = readDataFromKeychain(key: key) else { return nil }
        return String(data: data, encoding: .utf8)
    }

    // MARK: - Keychain helpers (Data)

    private func saveDataToKeychain(key: String, data: Data) {
        let query: [CFString: Any] = [
            kSecClass:       kSecClassGenericPassword,
            kSecAttrAccount: key,
            kSecValueData:   data
        ]
        SecItemDelete(query as CFDictionary)
        SecItemAdd(query as CFDictionary, nil)
    }

    private func readDataFromKeychain(key: String) -> Data? {
        let query: [CFString: Any] = [
            kSecClass:            kSecClassGenericPassword,
            kSecAttrAccount:      key,
            kSecReturnData:       true,
            kSecMatchLimit:       kSecMatchLimitOne
        ]
        var result: AnyObject?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess else { return nil }
        return result as? Data
    }

    private func deleteFromKeychain(key: String) {
        let query: [CFString: Any] = [
            kSecClass:       kSecClassGenericPassword,
            kSecAttrAccount: key
        ]
        SecItemDelete(query as CFDictionary)
    }
}
