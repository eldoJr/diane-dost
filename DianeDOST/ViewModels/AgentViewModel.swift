import Foundation
import Combine

@MainActor
final class AgentViewModel: ObservableObject {
    @Published var isLoading = false
    @Published var errorMessage: String?

    @Published var solveResult: SolveProblemResponse?
    @Published var breakdownResult: GoalBreakdownResponse?
    @Published var emotionResult: AnalyzeEmotionResponse?

    private let api = APIClient.shared

    func solveProblem(_ problem: String, mood: Int? = nil, timeAvailable: String? = nil) async {
        isLoading = true
        defer { isLoading = false }
        solveResult = nil
        do {
            let ctx = (mood != nil || timeAvailable != nil) ? ProblemContext(mood: mood, timeAvailable: timeAvailable) : nil
            solveResult = try await api.request(.solveProblem, body: SolveProblemRequest(problem: problem, context: ctx))
        } catch {
            errorMessage = (error as? APIError)?.errorDescription ?? error.localizedDescription
        }
    }

    func breakdownGoal(_ goal: String) async {
        isLoading = true
        defer { isLoading = false }
        breakdownResult = nil
        do {
            breakdownResult = try await api.request(.breakdownGoal, body: GoalBreakdownRequest(goal: goal))
        } catch {
            errorMessage = (error as? APIError)?.errorDescription ?? error.localizedDescription
        }
    }

    func analyzeEmotion(_ text: String) async {
        isLoading = true
        defer { isLoading = false }
        emotionResult = nil
        do {
            emotionResult = try await api.request(.analyzeEmotion, body: AnalyzeEmotionRequest(text: text))
        } catch {
            errorMessage = (error as? APIError)?.errorDescription ?? error.localizedDescription
        }
    }
}
