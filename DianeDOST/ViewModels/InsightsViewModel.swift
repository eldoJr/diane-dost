import Foundation
import Combine

@MainActor
final class InsightsViewModel: ObservableObject {
    @Published var insights: [Insight] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let api = APIClient.shared

    var unreadCount: Int { insights.filter { !$0.isRead }.count }

    func fetchInsights(unreadOnly: Bool = false) async {
        isLoading = true
        defer { isLoading = false }
        do {
            let result: [Insight] = try await api.request(.getInsights(unread: unreadOnly ? true : nil))
            insights = result
        } catch {
            errorMessage = (error as? APIError)?.errorDescription ?? error.localizedDescription
        }
    }

    func markRead(id: String) async {
        do {
            let updated: Insight = try await api.request(.markInsightRead(id: id))
            if let idx = insights.firstIndex(where: { $0.id == id }) {
                insights[idx] = updated
            }
        } catch {
            errorMessage = (error as? APIError)?.errorDescription ?? error.localizedDescription
        }
    }
}
