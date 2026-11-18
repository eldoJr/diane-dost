import Foundation

// MARK: - Shared

struct AgentTextRequest: Codable {
    let text: String
}

struct AgentTextResponse: Codable {
    let result: String
}

// MARK: - Problem Solver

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

// MARK: - Goal Breakdown

struct GoalBreakdownRequest: Codable {
    let goal: String
}

struct GoalBreakdownResponse: Codable {
    let goal: String
    let steps: [String]
}

// MARK: - Cognitive Reframer

struct CognitiveReframerRequest: Codable {
    let thought: String
}

struct CognitiveReframerResponse: Codable {
    let original: String
    let reframed: String
    let explanation: String
}

// MARK: - Distortion Detector

struct DistortionDetectorRequest: Codable {
    let thought: String
}

struct DistortionDetectorResponse: Codable {
    let distortions: [DetectedDistortion]
    let summary: String
}

struct DetectedDistortion: Codable, Identifiable {
    var id: String { name }
    let name: String
    let description: String
    let excerpt: String
}

// MARK: - Thought Challenger

struct ThoughtChallengerRequest: Codable {
    let thought: String
}

struct ThoughtChallengerResponse: Codable {
    let thought: String
    let evidence_for: [String]
    let evidence_against: [String]
    let balanced_thought: String
}

// MARK: - Decision Matrix

struct DecisionMatrixRequest: Codable {
    let decision: String
    let options: [String]
}

struct DecisionMatrixResponse: Codable {
    let decision: String
    let matrix: [DecisionOption]
    let recommendation: String
}

struct DecisionOption: Codable, Identifiable {
    var id: String { option }
    let option: String
    let pros: [String]
    let cons: [String]
    let score: Double
}

// MARK: - Micro Step Launcher

struct MicroStepRequest: Codable {
    let goal: String
}

struct MicroStepResponse: Codable {
    let goal: String
    let micro_steps: [String]
    let first_action: String
}

// MARK: - Habit Architect

struct HabitArchitectRequest: Codable {
    let habit: String
    let frequency: String
}

struct HabitArchitectResponse: Codable {
    let habit: String
    let cue: String
    let routine: String
    let reward: String
    let schedule: [String]
}

// MARK: - Grounding Guide

struct GroundingGuideRequest: Codable {
    let technique: String
}

struct GroundingGuideResponse: Codable {
    let technique: String
    let steps: [String]
    let duration: String
}

// MARK: - Breathing Pacer

struct BreathingPacerRequest: Codable {
    let pattern: String
}

struct BreathingPacerResponse: Codable {
    let pattern: String
    let inhale: Int
    let hold: Int
    let exhale: Int
    let cycles: Int
    let benefit: String
}

// MARK: - Emotion Wheel Mapper

struct EmotionWheelRequest: Codable {
    let feeling: String
}

struct EmotionWheelResponse: Codable {
    let core_emotion: String
    let secondary_emotions: [String]
    let body_sensations: [String]
    let suggested_actions: [String]
}

// MARK: - Mood Logger (Analyze Emotion — legacy)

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

// MARK: - Trigger Tracker

struct TriggerTrackerRequest: Codable {
    let situation: String
    let reaction: String
}

struct TriggerTrackerResponse: Codable {
    let trigger: String
    let pattern: String
    let coping_strategies: [String]
}

// MARK: - Pattern Analyzer

struct PatternAnalyzerRequest: Codable {
    let entries: [String]
}

struct PatternAnalyzerResponse: Codable {
    let patterns: [String]
    let insights: [String]
    let recommendation: String
}

// MARK: - Boundary Script Builder

struct BoundaryScriptRequest: Codable {
    let situation: String
    let relationship: String
}

struct BoundaryScriptResponse: Codable {
    let situation: String
    let scripts: [BoundaryScript]
    let tip: String
}

struct BoundaryScript: Codable, Identifiable {
    var id: String { tone }
    let tone: String
    let script: String
}

// MARK: - Conflict Mediator

struct ConflictMediatorRequest: Codable {
    let your_perspective: String
    let their_perspective: String
}

struct ConflictMediatorResponse: Codable {
    let common_ground: String
    let your_needs: [String]
    let their_needs: [String]
    let resolution_steps: [String]
}

// MARK: - Guided Journaler

struct GuidedJournalerRequest: Codable {
    let theme: String
}

struct GuidedJournalerResponse: Codable {
    let theme: String
    let prompts: [String]
    let reflection_tip: String
}

// MARK: - Values Clarifier

struct ValuesClarifierRequest: Codable {
    let life_area: String
}

struct ValuesClarifierResponse: Codable {
    let life_area: String
    let core_values: [String]
    let reflection_questions: [String]
    let alignment_tip: String
}

// MARK: - Sleep Hygiene Planner

struct SleepHygieneRequest: Codable {
    let sleep_issues: String
    let bedtime: String
}

struct SleepHygieneResponse: Codable {
    let wind_down_routine: [String]
    let environment_tips: [String]
    let morning_anchors: [String]
    let schedule: String
}

// MARK: - Crisis Escalator

struct CrisisEscalatorRequest: Codable {
    let situation: String
}

struct CrisisEscalatorResponse: Codable {
    let risk_level: String
    let immediate_steps: [String]
    let resources: [CrisisResource]
    let safety_message: String
}

struct CrisisResource: Codable, Identifiable {
    var id: String { name }
    let name: String
    let contact: String
    let available: String
}
