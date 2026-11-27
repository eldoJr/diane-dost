import Foundation

enum APIError: LocalizedError {
    case invalidURL
    case unauthorized
    case notFound
    case conflict(String)
    case rateLimited
    case serverError(String)
    case decodingError(Error)
    case networkError(Error)

    var errorDescription: String? {
        switch self {
        case .invalidURL:           return "Invalid URL."
        case .unauthorized:         return "Session expired. Please log in again."
        case .notFound:             return "Resource not found."
        case .conflict(let msg):    return msg
        case .rateLimited:          return "Too many requests. Please slow down."
        case .serverError(let msg): return msg
        case .decodingError(let e):
            #if DEBUG
            return "Decode failed: \(e)"
            #else
            return "Failed to parse server response."
            #endif
        case .networkError(let e):  return e.localizedDescription
        }
    }
}

final class APIClient {
    static let shared = APIClient()

    private let baseURL = "https://diane-ai-therapist-uswr.onrender.com/api"
    private let session: URLSession

    // Retryable network error codes (connection lost, timed out, cannot connect)
    private let retryableCodes: Set<Int> = [-1005, -1001, -1004, -1009]
    private let maxRetries = 3

    private lazy var decoder: JSONDecoder = {
        let d = JSONDecoder()
        // Handle both "2026-01-01T00:00:00Z" and "2026-01-01T00:00:00.000Z"
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        let formatterNoMS = ISO8601DateFormatter()
        formatterNoMS.formatOptions = [.withInternetDateTime]
        d.dateDecodingStrategy = .custom { decoder in
            let str = try decoder.singleValueContainer().decode(String.self)
            if let date = formatter.date(from: str) { return date }
            if let date = formatterNoMS.date(from: str) { return date }
            throw DecodingError.dataCorruptedError(
                in: try decoder.singleValueContainer(),
                debugDescription: "Cannot decode date: \(str)"
            )
        }
        return d
    }()

    private init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 60   // Render cold-start can take 30-50s
        config.timeoutIntervalForResource = 90
        config.waitsForConnectivity = true
        self.session = URLSession(configuration: config)
    }

    // MARK: - Core Request

    @discardableResult
    func request<T: Decodable>(_ endpoint: Endpoint, body: (some Encodable)? = nil as String?) async throws -> T {
        guard var components = URLComponents(string: baseURL + endpoint.path) else {
            throw APIError.invalidURL
        }
        components.queryItems = endpoint.queryItems
        guard let url = components.url else { throw APIError.invalidURL }

        var req = URLRequest(url: url)
        req.httpMethod = endpoint.method
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if let token = AuthManager.shared.token() {
            req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        if let body {
            req.httpBody = try JSONEncoder().encode(body)
        }

        return try await performWithRetry(req)
    }

    // MARK: - Retry Logic

    private func performWithRetry<T: Decodable>(_ req: URLRequest, attempt: Int = 0) async throws -> T {
        do {
            let (data, response) = try await session.data(for: req)
            guard let http = response as? HTTPURLResponse else {
                throw APIError.networkError(URLError(.badServerResponse))
            }
            try handleStatusCode(http.statusCode, data: data)
            do {
                return try decoder.decode(T.self, from: data)
            } catch {
                #if DEBUG
                print("[APIClient] Decode error for \(T.self):\n\(error)")
                if let raw = String(data: data, encoding: .utf8) {
                    print("[APIClient] Raw response: \(raw)")
                }
                #endif
                throw APIError.decodingError(error)
            }
        } catch let urlError as URLError where retryableCodes.contains(urlError.code.rawValue) && attempt < maxRetries {
            // Exponential backoff: 1s, 2s, 4s
            let delay = UInt64(pow(2.0, Double(attempt))) * 1_000_000_000
            try await Task.sleep(nanoseconds: delay)
            return try await performWithRetry(req, attempt: attempt + 1)
        } catch let error as APIError {
            throw error
        } catch {
            throw APIError.networkError(error)
        }
    }

    // MARK: - Void Request

    func requestVoid(_ endpoint: Endpoint, body: (some Encodable)? = nil as String?) async throws {
        let _: EmptyResponse = try await request(endpoint, body: body)
    }

    // MARK: - Server Warm-Up

    func warmUp() async {
        _ = try? await request(.health, body: nil as String?) as HealthResponse
    }

    // MARK: - Status Handling

    private func handleStatusCode(_ code: Int, data: Data) throws {
        switch code {
        case 200...299: return
        case 401:
            NotificationCenter.default.post(name: .dianeUnauthorized, object: nil)
            throw APIError.unauthorized
        case 404: throw APIError.notFound
        case 409:
            let msg = (try? decoder.decode(APIErrorResponse.self, from: data))?.error ?? "Conflict."
            throw APIError.conflict(msg)
        case 429: throw APIError.rateLimited
        default:
            let msg = (try? decoder.decode(APIErrorResponse.self, from: data))?.error ?? "Server error."
            throw APIError.serverError(msg)
        }
    }
}

private struct APIErrorResponse: Decodable { let error: String }
struct EmptyResponse: Decodable {}
private struct HealthResponse: Decodable { let status: String }

extension Notification.Name {
    static let dianeUnauthorized = Notification.Name("dianeUnauthorized")
}
