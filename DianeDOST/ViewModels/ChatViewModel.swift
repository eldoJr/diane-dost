import Foundation
import Combine

// Shape returned by GET /therapy/chat/:sessionId/history
private struct HistoryMessage: Decodable {
    let role: String
    let content: String
}

@MainActor
final class ChatViewModel: ObservableObject {
    @Published var messages: [ChatMessage] = []
    @Published var quickReplies: [String] = []
    @Published var latestGuide: GuideResponse? = nil
    @Published var isCrisis = false
    @Published var isTyping = false
    @Published var isLoadingHistory = false
    @Published var errorMessage: String?
    @Published var sessionEnded = false

    let session: Session
    private let api = APIClient.shared

    init(session: Session) {
        self.session = session
        Task { await loadHistoryThenStart() }
    }

    func loadHistoryThenStart() async {
        isLoadingHistory = true
        defer { isLoadingHistory = false }
        do {
            let history: [HistoryMessage] = try await api.request(.chatHistory(sessionId: session.id))
            messages = history.map {
                ChatMessage(content: $0.content, role: $0.role == "user" ? .user : .assistant)
            }
            if messages.isEmpty {
                await startSession()
            }
        } catch {
            // History fetch failed — still try to start if no messages yet
            if messages.isEmpty { await startSession() }
        }
    }

    private func startSession() async {
        isTyping = true
        do {
            let result: SessionStartResponse = try await api.request(.startSession(sessionId: session.id))
            isTyping = false
            quickReplies = result.quickReplies
            messages.append(ChatMessage(content: result.openingMessage, role: .assistant, isStreaming: true))
        } catch {
            isTyping = false
            errorMessage = (error as? APIError)?.errorDescription ?? error.localizedDescription
        }
    }

    func refresh() {
        messages.removeAll()
        quickReplies.removeAll()
        errorMessage = nil
        Task { await loadHistoryThenStart() }
    }

    func send(content: String) async {
        guard !content.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        quickReplies.removeAll()
        let userMsg = ChatMessage(content: content, role: .user)
        messages.append(userMsg)
        isTyping = true
        errorMessage = nil

        do {
            let response: ChatResponse = try await api.request(
                .chat(sessionId: session.id),
                body: ChatRequest(content: content)
            )
            isTyping = false
            if response.crisis == true { isCrisis = true }
            latestGuide = response.guide
            messages.append(ChatMessage(content: response.reply, role: .assistant, isStreaming: true))
        } catch {
            isTyping = false
            errorMessage = (error as? APIError)?.errorDescription ?? error.localizedDescription
        }
    }

    func finishStreaming(id: UUID) {
        guard let i = messages.firstIndex(where: { $0.id == id }) else { return }
        messages[i].isStreaming = false
    }

    func endSession() async {
        isTyping = true
        do {
            let _: EndSessionResponse = try await api.request(.endSession(sessionId: session.id))
            isTyping = false
            sessionEnded = true
        } catch {
            isTyping = false
            errorMessage = (error as? APIError)?.errorDescription ?? error.localizedDescription
        }
    }
}
