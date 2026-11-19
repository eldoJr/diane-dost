import UserNotifications

final class LocalNotificationManager: NSObject, UNUserNotificationCenterDelegate {
    static let shared = LocalNotificationManager()

    private override init() {
        super.init()
        UNUserNotificationCenter.current().delegate = self
    }

    // MARK: - Permission

    func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
    }

    // MARK: - Schedule

    /// Call after creating or rescheduling a session.
    func scheduleReminder(for session: Session) {
        guard let scheduledAt = session.scheduledAt else { return }

        let fireDate = scheduledAt.addingTimeInterval(-15 * 60)
        guard fireDate > Date() else { return }

        // Cancel any existing reminder for this session first
        cancelReminder(for: session.id)

        let content = UNMutableNotificationContent()
        content.title = "⏰ Session starting soon"
        content.body  = "\"\(session.title ?? "DIANE Session")\" begins in 15 minutes. Tap to join."
        content.sound = .default
        content.userInfo = ["sessionId": session.id]

        let components = Calendar.current.dateComponents(
            [.year, .month, .day, .hour, .minute, .second],
            from: fireDate
        )
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(identifier: notificationId(session.id), content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request)
    }

    // MARK: - Cancel

    func cancelReminder(for sessionId: String) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(
            withIdentifiers: [notificationId(sessionId)]
        )
    }

    // MARK: - Foreground display

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler handler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        handler([.banner, .sound, .badge])
    }

    // MARK: - Tap → navigate

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler handler: @escaping () -> Void
    ) {
        if let sessionId = response.notification.request.content.userInfo["sessionId"] as? String {
            NotificationCenter.default.post(name: .dianeSessionReminder, object: sessionId)
        }
        handler()
    }

    // MARK: - Helpers

    private func notificationId(_ sessionId: String) -> String { "session-reminder-\(sessionId)" }
}

extension Notification.Name {
    static let dianeSessionReminder = Notification.Name("dianeSessionReminder")
}
