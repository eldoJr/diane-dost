import Foundation

struct ChatMessage: Identifiable {
    let id: UUID
    let content: String
    let role: MessageRole
    let timestamp: Date

    init(id: UUID = UUID(), content: String, role: MessageRole, timestamp: Date = Date()) {
        self.id = id
        self.content = content
        self.role = role
        self.timestamp = timestamp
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
