import Foundation
import Combine

@MainActor
final class ChatViewModel: ObservableObject {
    @Published var messages: [ChatMessage] = []
    @Published var isTyping = false
    @Published var errorMessage: String?
    @Published var sessionEnded = false

    let session: Session
    private let api = APIClient.shared

    init(session: Session) {
        self.session = session
    }

    func refresh() {
        messages.removeAll()
        errorMessage = nil
    }

    func send(content: String) async {
        guard !content.trimmingCharacters(in: .whitespaces).isEmpty else { return }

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
