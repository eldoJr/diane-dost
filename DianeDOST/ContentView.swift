import SwiftUI

struct ContentView: View {
    @EnvironmentObject var auth: AuthManager
    @State private var reminderSessionId: String?

    var body: some View {
        Group {
            if auth.isAuthenticated {
                MainTabView(reminderSessionId: $reminderSessionId)
                    .transition(.opacity)
            } else {
                AuthView()
                    .transition(.opacity)
            }
        }
        .dianeAnimation(.easeInOut(duration: 0.35), value: auth.isAuthenticated)
        .onReceive(NotificationCenter.default.publisher(for: .dianeSessionReminder)) { note in
            reminderSessionId = note.object as? String
        }
    }
}
