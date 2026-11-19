import Foundation

struct ChatMessage: Identifiable {
    let id: UUID
    let content: String
    let role: MessageRole
    let timestamp: Date
    var isStreaming: Bool

    init(id: UUID = UUID(), content: String, role: MessageRole, timestamp: Date = Date(), isStreaming: Bool = false) {
        self.id = id
        self.content = content
        self.role = role
        self.timestamp = timestamp
        self.isStreaming = isStreaming
    }
}

enum MessageRole {
    case user, assistant
}

struct ChatRequest: Codable {
    let content: String
}

struct ChatResponse: Codable {
    let reply: String
}

struct EndSessionResponse: Codable {
    let summary: String
}

struct SessionStartResponse: Codable {
    let openingMessage: String
    let detectedCategory: String?
    let quickReplies: [String]

    enum CodingKeys: String, CodingKey {
        case openingMessage  = "opening_message"
        case detectedCategory = "detected_category"
        case quickReplies    = "quick_replies"
    }
}
