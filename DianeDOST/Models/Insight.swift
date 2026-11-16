import Foundation

struct Insight: Codable, Identifiable {
    let id: String
    let type: InsightType
    let content: String
    let confidence: Double
    let isRead: Bool
    let createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id, type, content, confidence
        case isRead = "is_read"
        case createdAt = "created_at"
    }
}

enum InsightType: String, Codable {
    case pattern, recommendation, warning, milestone
}
