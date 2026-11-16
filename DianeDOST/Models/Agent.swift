import Foundation
import Combine

struct SolveProblemRequest: Codable {
    let problem: String
    let context: ProblemContext?
}

struct ProblemContext: Codable {
    let mood: Int?
    let timeAvailable: String?
}

struct SolveProblemResponse: Codable {
    let problem: String
    let plan: String
}

struct GoalBreakdownRequest: Codable {
    let goal: String
}

struct GoalBreakdownResponse: Codable {
    let goal: String
    let steps: [String]
}

struct AnalyzeEmotionRequest: Codable {
    let text: String
}

struct AnalyzeEmotionResponse: Codable {
    let emotion: String
    let valence: Double
    let arousal: Double
    let moodScore: Int

    enum CodingKeys: String, CodingKey {
        case emotion, valence, arousal
        case moodScore = "mood_score"
    }
}
