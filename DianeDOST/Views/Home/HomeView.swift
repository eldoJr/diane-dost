import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var auth: AuthManager
    @StateObject private var insightsVM = InsightsViewModel()
    @State private var showSidebar = false

    var body: some View {
        ZStack {
            TabView {
                HomeView()
                    .tabItem { Label("Home", systemImage: "house.fill") }

                SessionListView()
                    .tabItem { Label("Sessions", systemImage: "bubble.left.and.bubble.right.fill") }

                MoodView()
                    .tabItem { Label("Mood", systemImage: "heart.fill") }

                InsightsView()
                    .badge(insightsVM.unreadCount > 0 ? "\(insightsVM.unreadCount)" : nil)
                    .tabItem { Label("Insights", systemImage: "sparkles") }

                AgentView()
                    .tabItem { Label("Tools", systemImage: "wand.and.stars") }
            }
            .tint(Color.dianeSecondary)
            .environment(\.showSidebar, $showSidebar)
            .task { await insightsVM.fetchInsights(unreadOnly: true) }

            DianeSidebar(isOpen: $showSidebar, onLogout: { auth.logout() })
        }
    }
}

// MARK: - Home

struct HomeView: View {
    @EnvironmentObject var auth: AuthManager
    @StateObject private var sessionVM = SessionViewModel()
    @State private var showNewSession = false
    @State private var activeSession: Session?

    private var greeting: String {
        let h = Calendar.current.component(.hour, from: Date())
        switch h {
        case 5..<12:  return "Good morning,"
        case 12..<17: return "Good afternoon,"
        default:      return "Good evening,"
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.xl) {

                    // ── Greeting ──────────────────────────────────────
                    HStack(alignment: .firstTextBaseline, spacing: Spacing.sm) {
                        Text(greeting)
                            .font(.dianeBody)
                            .foregroundStyle(Color.dianeTextSecondary)
                        Text(auth.currentUser?.name ?? "")
                            .font(.system(size: 17, weight: .bold, design: .rounded))
                            .foregroundStyle(Color.dianeTextPrimary)
                    }
                    .padding(.horizontal, Spacing.lg)
                    .padding(.top, Spacing.md)

                    // ── Talk to DIANE CTA ──────────────────────────────
                    Button { showNewSession = true } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: Spacing.xs) {
                                Text("Talk to DIANE")
                                    .font(.dianeHeadline)
                                    .foregroundStyle(.white)
                                Text("Start a new therapy session")
                                    .font(.dianeCaption)
                                    .foregroundStyle(.white.opacity(0.75))
                            }
                            Spacer()
                            Image(systemName: "arrow.right.circle.fill")
                                .font(.system(size: 32))
                                .foregroundStyle(.white.opacity(0.85))
                        }
                        .padding(Spacing.lg)
                        .background(LinearGradient.dianePrimary,
                                    in: RoundedRectangle(cornerRadius: Radius.lg))
                        .shadow(color: Color.dianePrimary.opacity(0.35), radius: 16, y: 6)
                    }
                    .buttonStyle(.plain)
                    .contentShape(RoundedRectangle(cornerRadius: Radius.lg))
                    .padding(.horizontal, Spacing.lg)

                    // ── Upcoming Sessions ──────────────────────────────
                    VStack(alignment: .leading, spacing: Spacing.md) {
                        Text("My Upcoming Sessions")
                            .font(.dianeSubhead)
                            .foregroundStyle(Color.dianeTextPrimary)
                            .padding(.horizontal, Spacing.lg)

                        if sessionVM.sessions.filter({ $0.status == .active }).isEmpty {
                            emptyUpcoming
                        } else {
                            VStack(spacing: Spacing.md) {
                                ForEach(sessionVM.sessions.filter { $0.status == .active }.prefix(3)) { session in
                                    UpcomingSessionCard(session: session) {
                                        activeSession = session
                                    }
                                    .padding(.horizontal, Spacing.lg)
                                }
                            }
                        }
                    }

                    Spacer().frame(height: Spacing.xxl)
                }
            }
            .scrollBounceBehavior(.basedOnSize)
            .background(LinearGradient.dianeBackground.ignoresSafeArea())
            .safeAreaInset(edge: .top, spacing: 0) { DianeTopBar() }
            .navigationBarHidden(true)
            .sheet(isPresented: $showNewSession) {
                NewSessionSheet { session in activeSession = session }
            }
            .navigationDestination(item: $activeSession) { session in
                ChatView(session: session)
            }
        }
        .task { await sessionVM.fetchSessions() }
    }

    private var emptyUpcoming: some View {
        HStack(spacing: Spacing.md) {
            Image(systemName: "calendar.badge.clock")
                .font(.system(size: 28))
                .foregroundStyle(Color.dianeTextSecondary)
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text("No upcoming sessions")
                    .font(.dianeSubhead)
                    .foregroundStyle(Color.dianeTextSecondary)
                Text("Tap 'Talk to DIANE' to schedule one")
                    .font(.dianeCaption)
                    .foregroundStyle(Color.dianeTextPlaceholder)
            }
        }
        .padding(Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: Radius.lg)
                .fill(Color.dianeSurface)
                .overlay(RoundedRectangle(cornerRadius: Radius.lg)
                    .strokeBorder(Color.dianeBorder, lineWidth: 1))
        )
        .padding(.horizontal, Spacing.lg)
    }
}

// MARK: - Upcoming Session Card

struct UpcomingSessionCard: View {
    let session: Session
    let onJoin: () -> Void

    @State private var showCancelConfirm = false

    private var monthString: String {
        let f = DateFormatter(); f.dateFormat = "MMM"; return f.string(from: session.startedAt).uppercased()
    }
    private var dayString: String {
        let f = DateFormatter(); f.dateFormat = "d"; return f.string(from: session.startedAt)
    }
    private var weekdayString: String {
        let f = DateFormatter(); f.dateFormat = "EEEE"; return f.string(from: session.startedAt)
    }
    private var timeString: String {
        let f = DateFormatter(); f.dateFormat = "h:mm a"; return f.string(from: session.startedAt)
    }

    var body: some View {
        VStack(spacing: 0) {

            // ── Header row ────────────────────────────────────────────
            HStack(alignment: .top) {
                // Month badge
                VStack(spacing: 2) {
                    Text(monthString)
                        .font(.dianeCaption)
                        .foregroundStyle(.white)
                        .tracking(1)
                    Text(dayString)
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                }
                .frame(width: 48, height: 48)
                .background(LinearGradient.dianePrimary,
                            in: RoundedRectangle(cornerRadius: Radius.sm))
                .dianeElevation(Elevation.action)

                Spacer()

                // Type badge
                Text("Upcoming Chat Appointment")
                    .font(.dianeCaption)
                    .foregroundStyle(Color.dianeSecondary)
                    .padding(.horizontal, Spacing.sm)
                    .padding(.vertical, Spacing.xs)
                    .background(Color.dianeSecondary.opacity(0.12),
                                in: Capsule())
            }
            .padding(.horizontal, Spacing.lg)
            .padding(.top, Spacing.lg)
            .padding(.bottom, Spacing.md)

            // ── Divider ───────────────────────────────────────────────
            Rectangle()
                .fill(Color.dianeBorder)
                .frame(height: 1)
                .padding(.horizontal, Spacing.lg)

            // ── Session info ──────────────────────────────────────────
            HStack(spacing: Spacing.md) {
                // Logo avatar
                ZStack {
                    Circle()
                        .fill(LinearGradient.dianePrimary)
                        .frame(width: 48, height: 48)
                    Image("logo-w")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 28, height: 28)
                        .clipShape(RoundedRectangle(cornerRadius: Radius.xs))
                }
                .dianeElevation(Elevation.action)

                VStack(alignment: .leading, spacing: Spacing.xs) {
                    Text(session.title ?? "DIANE AI")
                        .font(.dianeSubhead)
                        .foregroundStyle(Color.dianeTextPrimary)
                    Text("DIANE AI · Therapy Session")
                        .font(.dianeCaption)
                        .foregroundStyle(Color.dianeTextSecondary)
                    HStack(spacing: Spacing.xs) {
                        Image(systemName: "calendar")
                            .font(.system(size: 11))
                            .foregroundStyle(Color.dianeTextPlaceholder)
                        Text("\(weekdayString), \(timeString)")
                            .font(.dianeCaption)
                            .foregroundStyle(Color.dianeTextPlaceholder)
                    }
                }

                Spacer()
            }
            .padding(.horizontal, Spacing.lg)
            .padding(.vertical, Spacing.md)

            // ── Primary action buttons ────────────────────────────────
            HStack(spacing: Spacing.sm) {
                // Join
                Button(action: onJoin) {
                    Label("Join", systemImage: "video.fill")
                        .font(.dianeLabel)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, Spacing.sm)
                        .background(LinearGradient.dianePrimary,
                                    in: RoundedRectangle(cornerRadius: Radius.sm))
                }
                .buttonStyle(.plain)
                .dianeElevation(Elevation.action)

                // Reschedule
                Button {} label: {
                    Label("Reschedule", systemImage: "clock.arrow.2.circlepath")
                        .font(.dianeLabel)
                        .foregroundStyle(Color.dianeSecondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, Spacing.sm)
                        .background(
                            RoundedRectangle(cornerRadius: Radius.sm)
                                .strokeBorder(Color.dianeBorder, lineWidth: 1)
                        )
                }
                .buttonStyle(.plain)

                // Message
                Button {} label: {
                    Label("Message", systemImage: "bubble.left.fill")
                        .font(.dianeLabel)
                        .foregroundStyle(Color.dianeSecondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, Spacing.sm)
                        .background(
                            RoundedRectangle(cornerRadius: Radius.sm)
                                .strokeBorder(Color.dianeBorder, lineWidth: 1)
                        )
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, Spacing.lg)

            // ── Divider ───────────────────────────────────────────────
            Rectangle()
                .fill(Color.dianeBorder)
                .frame(height: 1)
                .padding(.horizontal, Spacing.lg)
                .padding(.top, Spacing.md)

            // ── Footer actions ────────────────────────────────────────
            HStack {
                // Add attachment
                Button {} label: {
                    HStack(spacing: Spacing.xs) {
                        Image(systemName: "paperclip")
                            .font(.system(size: 13, weight: .medium))
                        Text("Add Attachment")
                            .font(.dianeCaption)
                    }
                    .foregroundStyle(Color.dianeTextSecondary)
                }
                .buttonStyle(.plain)

                Spacer()

                // Cancel appointment
                Button { showCancelConfirm = true } label: {
                    HStack(spacing: Spacing.xs) {
                        Text("Cancel Appointment")
                            .font(.dianeCaption)
                        Image(systemName: "minus.circle.fill")
                            .font(.system(size: 13))
                    }
                    .foregroundStyle(Color.dianeError)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, Spacing.lg)
            .padding(.vertical, Spacing.md)
        }
        .background(
            RoundedRectangle(cornerRadius: Radius.lg)
                .fill(Color.dianeSurface)
                .overlay(
                    RoundedRectangle(cornerRadius: Radius.lg)
                        .strokeBorder(Color.dianeBorder, lineWidth: 1)
                )
        )
        .dianeElevation(Elevation.low)
        .confirmationDialog("Cancel this appointment?",
                            isPresented: $showCancelConfirm,
                            titleVisibility: .visible) {
            Button("Cancel Appointment", role: .destructive) {}
            Button("Keep It", role: .cancel) {}
        }
    }
}

// MARK: - Status Pill

struct StatusPill: View {
    let status: SessionStatus

    var color: Color {
        switch status {
        case .active:   return .dianePrimary
        case .closed:   return .dianeMoodHigh
        case .archived: return .dianeTextSecondary
        }
    }

    var body: some View {
        Text(status.rawValue.capitalized)
            .font(.dianeCaption)
            .foregroundStyle(color)
            .padding(.horizontal, Spacing.sm)
            .padding(.vertical, Spacing.xs)
            .background(color.opacity(0.15), in: Capsule())
    }
}

// MARK: - New Session Sheet

struct NewSessionSheet: View {
    let onSessionCreated: (Session) -> Void
    @StateObject private var vm = SessionViewModel()
    @Environment(\.dismiss) var dismiss
    @State private var title = ""
    @State private var moodBefore: Double = 5
    @State private var pendingSession: Session?

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient.dianeBackground.ignoresSafeArea()

                VStack(spacing: Spacing.xl) {
                    VStack(spacing: Spacing.xs) {
                        Text("How are you feeling?")
                            .font(.dianeHeadline)
                            .foregroundStyle(Color.dianeTextPrimary)
                        Text("Rate your mood before we begin")
                            .font(.dianeBody)
                            .foregroundStyle(Color.dianeTextSecondary)
                    }

                    VStack(spacing: Spacing.sm) {
                        Text("\(Int(moodBefore))")
                            .font(.system(size: 56, weight: .bold, design: .rounded))
                            .foregroundStyle(moodColor(for: Int(moodBefore)))

                        Slider(value: $moodBefore, in: 1...10, step: 1)
                            .tint(moodColor(for: Int(moodBefore)))
                            .padding(.horizontal, Spacing.lg)
                    }

                    DianeTextField(placeholder: "Session title (optional)", text: $title)
                        .padding(.horizontal, Spacing.lg)

                    if let error = vm.errorMessage {
                        DianeErrorBanner(message: error)
                            .padding(.horizontal, Spacing.lg)
                    }

                    DianePrimaryButton("Begin Session", isLoading: vm.isLoading) {
                        Task {
                            if let session = await vm.createSession(
                                title: title.isEmpty ? nil : title,
                                moodBefore: Int(moodBefore)
                            ) {
                                pendingSession = session
                                dismiss()
                            }
                        }
                    }
                    .padding(.horizontal, Spacing.lg)

                    Spacer()
                }
                .padding(.top, Spacing.xl)
            }
            .navigationTitle("New Session")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(Color.dianeTextSecondary)
                }
            }
        }
        .onDisappear {
            if let session = pendingSession { onSessionCreated(session) }
        }
    }
}
