import Foundation

struct PainPoint: Codable, Identifiable {
    let id: String
    let theme: String
    let frequency: Int
    let severity: String?
    let isResolved: Bool
    let firstSeen: Date
    let lastSeen: Date

    enum CodingKeys: String, CodingKey {
        case id, theme, frequency, severity
        case isResolved = "is_resolved"
        case firstSeen  = "first_seen"
        case lastSeen   = "last_seen"
    }
}

struct PainPointsResponse: Codable {
    let painPoints: [PainPoint]
    enum CodingKeys: String, CodingKey { case painPoints = "pain_points" }
}
