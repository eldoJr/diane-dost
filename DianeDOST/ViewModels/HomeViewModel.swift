import Foundation
import Combine

/// Which Home catalog a request belongs to.
enum HomeSection: Hashable {
    case highlights, habits, content, assessments, selfTests
}

/// What a Home section should show right now.
enum HomeLoadStatus {
    case loading   // first request still in flight
    case failed    // request failed (offline, server down, ...)
    case loaded    // request succeeded (the list may still be empty)
}

@MainActor
final class HomeViewModel: ObservableObject {
    @Published var highlights:   [HomeHighlight]  = []
    @Published var habits:       [HomeHabit]      = []
    @Published var content:      [HomeContent]    = []
    @Published var assessments:  [HomeAssessment] = []
    @Published var selfTests:    [HomeSelfTest]   = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published private(set) var failedSections: Set<HomeSection> = []
    @Published private(set) var hasLoaded = false

    private let api = APIClient.shared

    func status(for section: HomeSection) -> HomeLoadStatus {
        if failedSections.contains(section) { return .failed }
        return hasLoaded ? .loaded : .loading
    }

    func fetchAll() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false; hasLoaded = true }
        await withTaskGroup(of: Void.self) { group in
            group.addTask { await self.fetch(\.highlights,  section: .highlights,  endpoint: .homeHighlights) }
            group.addTask { await self.fetch(\.habits,      section: .habits,      endpoint: .homeHabits) }
            group.addTask { await self.fetch(\.content,     section: .content,     endpoint: .homeContent) }
            group.addTask { await self.fetch(\.assessments, section: .assessments, endpoint: .homeAssessments) }
            group.addTask { await self.fetch(\.selfTests,   section: .selfTests,   endpoint: .homeSelfTests) }
        }
    }

    private func fetch<T: Decodable>(
        _ keyPath: ReferenceWritableKeyPath<HomeViewModel, [T]>,
        section: HomeSection,
        endpoint: Endpoint
    ) async {
        do {
            let result: [T] = try await api.request(endpoint)
            self[keyPath: keyPath] = result
            failedSections.remove(section)
        } catch {
            failedSections.insert(section)
            errorMessage = (error as? APIError)?.errorDescription ?? error.localizedDescription
        }
    }
}
