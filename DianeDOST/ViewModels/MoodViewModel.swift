import Foundation
import Combine

@MainActor
final class MoodViewModel: ObservableObject {
    @Published var history: [MoodLog] = []
    @Published var trend: MoodTrend?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var logSuccess = false
    /// True after the first history fetch finished (success or failure).
    @Published private(set) var hasLoaded = false
    /// True when the last history fetch failed.
    @Published private(set) var fetchFailed = false

    private let api = APIClient.shared

    func fetchHistory() async {
        isLoading = true
        defer { isLoading = false; hasLoaded = true }
        do {
            let response: MoodHistoryResponse = try await api.request(.getMoodHistory)
            history = response.history
            trend = response.trend
            fetchFailed = false
        } catch {
            fetchFailed = true
            errorMessage = (error as? APIError)?.errorDescription ?? error.localizedDescription
        }
    }

    func logMood(score: Int, note: String?, tags: [String]) async {
        logSuccess = false
        errorMessage = nil
        isLoading = true
        defer { isLoading = false }
        do {
            let log: MoodLog = try await api.request(
                .logMood,
                body: LogMoodRequest(score: score, note: note?.isEmpty == true ? nil : note, tags: tags)
            )
            history.insert(log, at: 0)
            logSuccess = true
        } catch {
            errorMessage = (error as? APIError)?.errorDescription ?? error.localizedDescription
        }
    }
}
