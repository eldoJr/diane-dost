import Foundation
import Combine

@MainActor
final class PainPointsViewModel: ObservableObject {
    @Published var painPoints: [PainPoint] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let api = APIClient.shared

    func fetch() async {
        isLoading = true
        defer { isLoading = false }
        do {
            let response: PainPointsResponse = try await api.request(.getPainPoints)
            painPoints = response.painPoints
        } catch {
            errorMessage = (error as? APIError)?.errorDescription ?? error.localizedDescription
        }
    }

    func resolve(id: String) async {
        do {
            let updated: PainPoint = try await api.request(.resolvePainPoint(id: id))
            if let idx = painPoints.firstIndex(where: { $0.id == id }) {
                painPoints[idx] = updated
            }
        } catch {
            errorMessage = (error as? APIError)?.errorDescription ?? error.localizedDescription
        }
    }
}
