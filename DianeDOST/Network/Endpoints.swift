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
    case deleteSession(id: String)

    // Therapy
    case chat(sessionId: String)
    case chatHistory(sessionId: String)
    case endSession(sessionId: String)
    case logMood
    case getMoodHistory
    case getInsights(unread: Bool?)
    case markInsightRead(id: String)

    // Agent
    case solveProblem
    case breakdownGoal
    case analyzeEmotion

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
        case .deleteSession(let id):        return "/sessions/\(id)"
        case .chat(let sid):                return "/therapy/chat/\(sid)"
        case .chatHistory(let sid):         return "/therapy/chat/\(sid)/history"
        case .endSession(let sid):          return "/therapy/chat/\(sid)/end"
        case .logMood:                      return "/therapy/mood"
        case .getMoodHistory:               return "/therapy/mood"
        case .getInsights:                  return "/therapy/insights"
        case .markInsightRead(let id):      return "/therapy/insights/\(id)/read"
        case .solveProblem:                 return "/agent/solve"
        case .breakdownGoal:                return "/agent/breakdown"
        case .analyzeEmotion:               return "/agent/analyze-emotion"
        case .health:                       return "/health"
        }
    }

    var method: String {
        switch self {
        case .register, .login, .createSession, .chat, .endSession,
             .logMood, .solveProblem, .breakdownGoal, .analyzeEmotion:
            return "POST"
        case .closeSession, .markInsightRead:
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
