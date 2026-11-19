import Foundation

struct Session: Codable, Identifiable, Hashable {
    let id: String
    let userId: String
    let title: String?
    let status: SessionStatus
    let mode: String?
    let expertType: String?
    let topics: [String]?
    let moodBefore: Int?
    let moodAfter: Int?
    let summary: String?
    let scheduledAt: Date?
    let startedAt: Date
    let endedAt: Date?
    let createdAt: Date
    let messageCount: Int?

    enum CodingKeys: String, CodingKey {
        case id, title, status, summary, topics, mode
        case userId       = "user_id"
        case expertType   = "expert_type"
        case moodBefore   = "mood_before"
        case moodAfter    = "mood_after"
        case scheduledAt  = "scheduled_at"
        case startedAt    = "started_at"
        case endedAt      = "ended_at"
        case createdAt    = "created_at"
        case messageCount = "message_count"
    }
}

enum SessionStatus: String, Codable, Hashable {
    case scheduled, active, closed, archived
}

struct CreateSessionRequest: Codable {
    let title: String?
    let moodBefore: Int?
    let mode: String?
    let expertType: String?
    let topics: [String]?
    let scheduledAt: String?

    enum CodingKeys: String, CodingKey {
        case title, mode, topics
        case moodBefore  = "mood_before"
        case expertType  = "expert_type"
        case scheduledAt = "scheduled_at"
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
