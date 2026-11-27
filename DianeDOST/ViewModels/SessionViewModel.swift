import Foundation
import Combine

@MainActor
final class SessionViewModel: ObservableObject {
    @Published var sessions: [Session] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    /// True after the first fetch finished (success or failure).
    @Published private(set) var hasLoaded = false
    /// True when the last `fetchSessions` call failed.
    @Published private(set) var fetchFailed = false

    private let api = APIClient.shared

    func fetchSessions(status: String? = nil) async {
        isLoading = true
        defer { isLoading = false; hasLoaded = true }
        do {
            let result: [Session] = try await api.request(.listSessions(page: 1, limit: 20, status: status))
            sessions = result
            fetchFailed = false
        } catch {
            fetchFailed = true
            errorMessage = (error as? APIError)?.errorDescription ?? error.localizedDescription
        }
    }

    func createSession(title: String?, moodBefore: Int?, mode: String? = nil, expertType: String? = nil, topics: [String]? = nil, scheduledAt: String? = nil) async -> Session? {
        isLoading = true
        defer { isLoading = false }
        do {
            let session: Session = try await api.request(
                .createSession,
                body: CreateSessionRequest(title: title, moodBefore: moodBefore, mode: mode, expertType: expertType, topics: topics, scheduledAt: scheduledAt)
            )
            sessions.insert(session, at: 0)
            LocalNotificationManager.shared.scheduleReminder(for: session)
            return session
        } catch {
            errorMessage = (error as? APIError)?.errorDescription ?? error.localizedDescription
            return nil
        }
    }

    func deleteSession(id: String) async {
        do {
            try await api.requestVoid(.deleteSession(id: id))
            sessions.removeAll { $0.id == id }
        } catch {
            errorMessage = (error as? APIError)?.errorDescription ?? error.localizedDescription
        }
    }

    func archiveSession(id: String) async {
        do {
            let updated: Session = try await api.request(.cancelSession(id: id))
            if let idx = sessions.firstIndex(where: { $0.id == id }) {
                sessions[idx] = updated
            }
        } catch {
            errorMessage = (error as? APIError)?.errorDescription ?? error.localizedDescription
        }
    }

    func rescheduleSession(id: String, scheduledAt: Date) async -> Session? {
        isLoading = true
        defer { isLoading = false }
        do {
            let iso = ISO8601DateFormatter()
            let body = ["scheduled_at": iso.string(from: scheduledAt)]
            let updated: Session = try await api.request(.rescheduleSession(id: id), body: body)
            if let idx = sessions.firstIndex(where: { $0.id == id }) { sessions[idx] = updated }
            LocalNotificationManager.shared.scheduleReminder(for: updated)
            return updated
        } catch {
            errorMessage = (error as? APIError)?.errorDescription ?? error.localizedDescription
            return nil
        }
    }

    func cancelSession(id: String) async {
        do {
            let _: Session = try await api.request(.cancelSession(id: id))
            LocalNotificationManager.shared.cancelReminder(for: id)
            sessions.removeAll { $0.id == id }
        } catch {
            errorMessage = (error as? APIError)?.errorDescription ?? error.localizedDescription
        }
    }

    func closeSession(id: String, moodAfter: Int?, summary: String?) async {
        do {
            let updated: Session = try await api.request(
                .closeSession(id: id),
                body: CloseSessionRequest(moodAfter: moodAfter, summary: summary)
            )
            if let idx = sessions.firstIndex(where: { $0.id == id }) {
                sessions[idx] = updated
            }
        } catch {
            errorMessage = (error as? APIError)?.errorDescription ?? error.localizedDescription
        }
    }
}
