import Foundation
import Combine

@MainActor
final class HomeViewModel: ObservableObject {
    @Published var highlights:   [HomeHighlight]  = []
    @Published var habits:       [HomeHabit]      = []
    @Published var content:      [HomeContent]    = []
    @Published var assessments:  [HomeAssessment] = []
    @Published var selfTests:    [HomeSelfTest]   = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let api = APIClient.shared

    func fetchAll() async {
        isLoading = true
        defer { isLoading = false }
        await withTaskGroup(of: Void.self) { group in
            group.addTask { await self.fetch(\.highlights,  endpoint: .homeHighlights) }
            group.addTask { await self.fetch(\.habits,      endpoint: .homeHabits) }
            group.addTask { await self.fetch(\.content,     endpoint: .homeContent) }
            group.addTask { await self.fetch(\.assessments, endpoint: .homeAssessments) }
            group.addTask { await self.fetch(\.selfTests,   endpoint: .homeSelfTests) }
        }
    }

    private func fetch<T: Decodable>(_ keyPath: ReferenceWritableKeyPath<HomeViewModel, [T]>, endpoint: Endpoint) async {
        do {
            let result: [T] = try await api.request(endpoint)
            self[keyPath: keyPath] = result
        } catch {
            errorMessage = (error as? APIError)?.errorDescription ?? error.localizedDescription
        }
    }
}
