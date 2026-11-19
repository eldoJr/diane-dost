import Foundation
import Combine

@MainActor
final class InsightsViewModel: ObservableObject {
    @Published var insights: [Insight] = []
    @Published var unreadCount = 0
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let api = APIClient.shared

    func fetchInsights(unreadOnly: Bool = false) async {
        isLoading = true
        defer { isLoading = false }
        do {
            let result: [Insight] = try await api.request(.getInsights(unread: unreadOnly ? true : nil))
            if unreadOnly {
                unreadCount = result.count
            } else {
                insights = result
                unreadCount = result.filter { !$0.isRead }.count
            }
        } catch {
            errorMessage = (error as? APIError)?.errorDescription ?? error.localizedDescription
        }
    }

    func markRead(id: String) async {
        do {
            let updated: Insight = try await api.request(.markInsightRead(id: id))
            if let idx = insights.firstIndex(where: { $0.id == id }) {
                insights[idx] = updated
                unreadCount = max(0, unreadCount - 1)
            }
        } catch {
            errorMessage = (error as? APIError)?.errorDescription ?? error.localizedDescription
        }
    }
}
