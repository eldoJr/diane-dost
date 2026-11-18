import Foundation
import Combine

@MainActor
final class AgentViewModel: ObservableObject {
    @Published var isLoading = false
    @Published var errorMessage: String?

    // Results
    @Published var solveResult: SolveProblemResponse?
    @Published var breakdownResult: GoalBreakdownResponse?
    @Published var reframerResult: CognitiveReframerResponse?
    @Published var distortionResult: DistortionDetectorResponse?
    @Published var challengerResult: ThoughtChallengerResponse?
    @Published var decisionResult: DecisionMatrixResponse?
    @Published var microStepResult: MicroStepResponse?
    @Published var habitResult: HabitArchitectResponse?
    @Published var groundingResult: GroundingGuideResponse?
    @Published var breathingResult: BreathingPacerResponse?
    @Published var emotionWheelResult: EmotionWheelResponse?
    @Published var emotionResult: AnalyzeEmotionResponse?
    @Published var triggerResult: TriggerTrackerResponse?
    @Published var patternResult: PatternAnalyzerResponse?
    @Published var boundaryResult: BoundaryScriptResponse?
    @Published var conflictResult: ConflictMediatorResponse?
    @Published var journalResult: GuidedJournalerResponse?
    @Published var valuesResult: ValuesClarifierResponse?
    @Published var sleepResult: SleepHygieneResponse?
    @Published var crisisResult: CrisisEscalatorResponse?

    private let api = APIClient.shared

    func clearResults() {
        solveResult = nil; breakdownResult = nil; reframerResult = nil
        distortionResult = nil; challengerResult = nil; decisionResult = nil
        microStepResult = nil; habitResult = nil; groundingResult = nil
        breathingResult = nil; emotionWheelResult = nil; emotionResult = nil
        triggerResult = nil; patternResult = nil; boundaryResult = nil
        conflictResult = nil; journalResult = nil; valuesResult = nil
        sleepResult = nil; crisisResult = nil; errorMessage = nil
    }

    func solveProblem(_ problem: String, mood: Int? = nil, timeAvailable: String? = nil) async {
        await run {
            let ctx = (mood != nil || timeAvailable != nil) ? ProblemContext(mood: mood, timeAvailable: timeAvailable) : nil
            self.solveResult = try await self.api.request(.solveProblem, body: SolveProblemRequest(problem: problem, context: ctx))
        }
    }

    func breakdownGoal(_ goal: String) async {
        await run { self.breakdownResult = try await self.api.request(.breakdownGoal, body: GoalBreakdownRequest(goal: goal)) }
    }

    func reframeCognition(_ thought: String) async {
        await run { self.reframerResult = try await self.api.request(.cognitiveReframer, body: CognitiveReframerRequest(thought: thought)) }
    }

    func detectDistortions(_ thought: String) async {
        await run { self.distortionResult = try await self.api.request(.distortionDetector, body: DistortionDetectorRequest(thought: thought)) }
    }

    func challengeThought(_ thought: String) async {
        await run { self.challengerResult = try await self.api.request(.thoughtChallenger, body: ThoughtChallengerRequest(thought: thought)) }
    }

    func buildDecisionMatrix(decision: String, options: [String]) async {
        await run { self.decisionResult = try await self.api.request(.decisionMatrix, body: DecisionMatrixRequest(decision: decision, options: options)) }
    }

    func launchMicroSteps(_ goal: String) async {
        await run { self.microStepResult = try await self.api.request(.microStepLauncher, body: MicroStepRequest(goal: goal)) }
    }

    func architectHabit(habit: String, frequency: String) async {
        await run { self.habitResult = try await self.api.request(.habitArchitect, body: HabitArchitectRequest(habit: habit, frequency: frequency)) }
    }

    func getGroundingGuide(_ technique: String) async {
        await run { self.groundingResult = try await self.api.request(.groundingGuide, body: GroundingGuideRequest(technique: technique)) }
    }

    func getBreathingPattern(_ pattern: String) async {
        await run { self.breathingResult = try await self.api.request(.breathingPacer, body: BreathingPacerRequest(pattern: pattern)) }
    }

    func mapEmotionWheel(_ feeling: String) async {
        await run { self.emotionWheelResult = try await self.api.request(.emotionWheelMapper, body: EmotionWheelRequest(feeling: feeling)) }
    }

    func analyzeEmotion(_ text: String) async {
        await run { self.emotionResult = try await self.api.request(.analyzeEmotion, body: AnalyzeEmotionRequest(text: text)) }
    }

    func trackTrigger(situation: String, reaction: String) async {
        await run { self.triggerResult = try await self.api.request(.triggerTracker, body: TriggerTrackerRequest(situation: situation, reaction: reaction)) }
    }

    func analyzePatterns(_ entries: [String]) async {
        await run { self.patternResult = try await self.api.request(.patternAnalyzer, body: PatternAnalyzerRequest(entries: entries)) }
    }

    func buildBoundaryScript(situation: String, relationship: String) async {
        await run { self.boundaryResult = try await self.api.request(.boundaryScriptBuilder, body: BoundaryScriptRequest(situation: situation, relationship: relationship)) }
    }

    func mediateConflict(yourPerspective: String, theirPerspective: String) async {
        await run { self.conflictResult = try await self.api.request(.conflictMediator, body: ConflictMediatorRequest(your_perspective: yourPerspective, their_perspective: theirPerspective)) }
    }

    func getJournalPrompts(_ theme: String) async {
        await run { self.journalResult = try await self.api.request(.guidedJournaler, body: GuidedJournalerRequest(theme: theme)) }
    }

    func clarifyValues(_ lifeArea: String) async {
        await run { self.valuesResult = try await self.api.request(.valuesClarifier, body: ValuesClarifierRequest(life_area: lifeArea)) }
    }

    func planSleepHygiene(issues: String, bedtime: String) async {
        await run { self.sleepResult = try await self.api.request(.sleepHygienePlanner, body: SleepHygieneRequest(sleep_issues: issues, bedtime: bedtime)) }
    }

    func escalateCrisis(_ situation: String) async {
        await run { self.crisisResult = try await self.api.request(.crisisEscalator, body: CrisisEscalatorRequest(situation: situation)) }
    }

    // MARK: - Private runner

    private func run(_ block: @escaping () async throws -> Void) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do { try await block() } catch {
            errorMessage = (error as? APIError)?.errorDescription ?? error.localizedDescription
        }
    }
}
