import Foundation

struct Session: Codable, Identifiable, Hashable {
    let id: String
    let userId: String
    let title: String?
    let status: SessionStatus
    let moodBefore: Int?
    let moodAfter: Int?
    let summary: String?
    let startedAt: Date
    let endedAt: Date?
    let createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id, title, status, summary
        case userId = "user_id"
        case moodBefore = "mood_before"
        case moodAfter = "mood_after"
        case startedAt = "started_at"
        case endedAt = "ended_at"
        case createdAt = "created_at"
    }
}

enum SessionStatus: String, Codable, Hashable {
    case active, closed, archived
}

struct CreateSessionRequest: Codable {
    let title: String?
    let moodBefore: Int?

    enum CodingKeys: String, CodingKey {
        case title
        case moodBefore = "mood_before"
    }
}

struct CloseSessionRequest: Codable {
    let moodAfter: Int?
    let summary: String?

    enum CodingKeys: String, CodingKey {
        case moodAfter = "mood_after"
        case summary
    }
}

struct SessionsResponse: Codable {
    let sessions: [Session]
}
