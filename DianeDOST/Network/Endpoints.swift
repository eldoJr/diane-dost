import Foundation

enum Endpoint {
    // Auth
    case register
    case login

    // Sessions
    case createSession
    case listSessions(page: Int, limit: Int, status: String?)
    case getSession(id: String)
    case closeSession(id: String)
    case rescheduleSession(id: String)
    case cancelSession(id: String)
    case deleteSession(id: String)

    // Therapy
    case startSession(sessionId: String)
    case chat(sessionId: String)
    case chatHistory(sessionId: String)
    case endSession(sessionId: String)
    case logMood
    case getMoodHistory
    case getInsights(unread: Bool?)
    case markInsightRead(id: String)
    case getPainPoints
    case resolvePainPoint(id: String)
    case therapyGuide

    // Agent
    case solveProblem
    case breakdownGoal
    case cognitiveReframer
    case distortionDetector
    case thoughtChallenger
    case decisionMatrix
    case microStepLauncher
    case habitArchitect
    case groundingGuide
    case breathingPacer
    case emotionWheelMapper
    case analyzeEmotion
    case triggerTracker
    case patternAnalyzer
    case boundaryScriptBuilder
    case conflictMediator
    case guidedJournaler
    case valuesClarifier
    case sleepHygienePlanner
    case crisisEscalator

    // Home catalog
    case homeHighlights
    case homeHabits
    case homeContent
    case homeAssessments
    case homeSelfTests

    // Health
    case health

    var path: String {
        switch self {
        case .register:                     return "/auth/register"
        case .login:                        return "/auth/login"
        case .createSession:                return "/sessions"
        case .listSessions:                 return "/sessions"
        case .getSession(let id):           return "/sessions/\(id)"
        case .closeSession(let id):         return "/sessions/\(id)/close"
        case .rescheduleSession(let id):    return "/sessions/\(id)/reschedule"
        case .cancelSession(let id):        return "/sessions/\(id)/cancel"
        case .deleteSession(let id):        return "/sessions/\(id)"
        case .startSession(let sid):         return "/therapy/chat/\(sid)/start"
        case .chat(let sid):                return "/therapy/chat/\(sid)"
        case .chatHistory(let sid):         return "/therapy/chat/\(sid)/history"
        case .endSession(let sid):          return "/therapy/chat/\(sid)/end"
        case .logMood:                      return "/therapy/mood"
        case .getMoodHistory:               return "/therapy/mood"
        case .getInsights:                  return "/therapy/insights"
        case .markInsightRead(let id):      return "/therapy/insights/\(id)/read"
        case .getPainPoints:                return "/therapy/pain-points"
        case .resolvePainPoint(let id):     return "/therapy/pain-points/\(id)/resolve"
        case .therapyGuide:                 return "/therapy/guide"
        case .solveProblem:                 return "/agent/solve"
        case .breakdownGoal:                return "/agent/breakdown"
        case .cognitiveReframer:            return "/agent/cognitive-reframe"
        case .distortionDetector:           return "/agent/distortion-detect"
        case .thoughtChallenger:            return "/agent/thought-challenge"
        case .decisionMatrix:               return "/agent/decision-matrix"
        case .microStepLauncher:            return "/agent/micro-steps"
        case .habitArchitect:               return "/agent/habit-architect"
        case .groundingGuide:               return "/agent/grounding"
        case .breathingPacer:               return "/agent/breathing"
        case .emotionWheelMapper:           return "/agent/emotion-wheel"
        case .analyzeEmotion:               return "/agent/analyze-emotion"
        case .triggerTracker:               return "/agent/trigger-tracker"
        case .patternAnalyzer:              return "/agent/pattern-analyzer"
        case .boundaryScriptBuilder:        return "/agent/boundary-script"
        case .conflictMediator:             return "/agent/conflict-mediate"
        case .guidedJournaler:              return "/agent/guided-journal"
        case .valuesClarifier:              return "/agent/values-clarify"
        case .sleepHygienePlanner:          return "/agent/sleep-hygiene"
        case .crisisEscalator:              return "/agent/crisis-escalate"
        case .homeHighlights:                return "/home/highlights"
        case .homeHabits:                    return "/home/habits"
        case .homeContent:                   return "/home/content"
        case .homeAssessments:               return "/home/assessments"
        case .homeSelfTests:                 return "/home/self-tests"
        case .health:                        return "/health"
        }
    }

    var method: String {
        switch self {
        case .register, .login, .createSession, .chat, .endSession,
             .logMood, .solveProblem, .breakdownGoal, .cognitiveReframer,
             .distortionDetector, .thoughtChallenger, .decisionMatrix,
             .microStepLauncher, .habitArchitect, .groundingGuide,
             .breathingPacer, .emotionWheelMapper, .analyzeEmotion,
             .triggerTracker, .patternAnalyzer, .boundaryScriptBuilder,
             .conflictMediator, .guidedJournaler, .valuesClarifier,
             .sleepHygienePlanner, .crisisEscalator, .startSession, .therapyGuide:
            return "POST"
        case .closeSession, .rescheduleSession, .cancelSession, .markInsightRead, .resolvePainPoint:
            return "PATCH"
        case .deleteSession:
            return "DELETE"
        default:
            return "GET"
        }
    }

    var queryItems: [URLQueryItem]? {
        switch self {
        case .listSessions(let page, let limit, let status):
            var items = [URLQueryItem(name: "page", value: "\(page)"),
                         URLQueryItem(name: "limit", value: "\(limit)")]
            if let status { items.append(URLQueryItem(name: "status", value: status)) }
            return items
        case .getInsights(let unread):
            guard let unread else { return nil }
            return [URLQueryItem(name: "unread", value: "\(unread)")]
        default:
            return nil
        }
    }
}
