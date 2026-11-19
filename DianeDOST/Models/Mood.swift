import Foundation
import Combine

struct MoodLog: Codable, Identifiable {
    let id: String
    let score: Int
    let note: String?
    let tags: [String]
    let loggedAt: Date

    enum CodingKeys: String, CodingKey {
        case id, score, note, tags
        case loggedAt = "logged_at"
    }
}

struct MoodTrend: Codable {
    let average: Double?
    let days: Int
    let streak: Int
    let best: Int?
    let total: Int
}

struct MoodHistoryResponse: Codable {
    let history: [MoodLog]
    let trend: MoodTrend
}

struct LogMoodRequest: Codable {
    let score: Int
    let note: String?
    let tags: [String]
}
