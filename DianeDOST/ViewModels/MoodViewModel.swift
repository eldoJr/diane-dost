import Foundation
import Combine

@MainActor
final class MoodViewModel: ObservableObject {
    @Published var history: [MoodLog] = []
    @Published var trend: MoodTrend?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var logSuccess = false

    private let api = APIClient.shared

    func fetchHistory() async {
        isLoading = true
        defer { isLoading = false }
        do {
            let response: MoodHistoryResponse = try await api.request(.getMoodHistory)
            history = response.history
            trend = response.trend
        } catch {
            errorMessage = (error as? APIError)?.errorDescription ?? error.localizedDescription
        }
    }

    func logMood(score: Int, note: String?, tags: [String]) async {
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
