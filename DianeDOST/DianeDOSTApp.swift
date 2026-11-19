import SwiftUI

@main
struct DianeDOSTApp: App {
    @StateObject private var auth = AuthManager.shared
    @AppStorage("dianeColorScheme") private var colorSchemeRaw: String = "dark"

    private var preferredScheme: ColorScheme {
        colorSchemeRaw == "light" ? .light : .dark
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(auth)
                .preferredColorScheme(preferredScheme)
                .task {
                    await APIClient.shared.warmUp()
                    LocalNotificationManager.shared.requestPermission()
                }
        }
    }
}
