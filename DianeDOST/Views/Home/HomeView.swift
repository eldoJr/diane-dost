import SwiftUI

// MARK: - Shimmer modifier

struct ShimmerModifier: ViewModifier {
    @State private var phase: CGFloat = -1

    func body(content: Content) -> some View {
        content
            .overlay(
                GeometryReader { geo in
                    LinearGradient(
                        stops: [
                            .init(color: .clear,                    location: 0),
                            .init(color: .white.opacity(0.35),      location: 0.4),
                            .init(color: .white.opacity(0.55),      location: 0.5),
                            .init(color: .white.opacity(0.35),      location: 0.6),
                            .init(color: .clear,                    location: 1)
                        ],
                        startPoint: .init(x: phase, y: 0.5),
                        endPoint:   .init(x: phase + 1, y: 0.5)
                    )
                    .frame(width: geo.size.width * 2)
                    .offset(x: -geo.size.width)
                }
                .allowsHitTesting(false)
            )
            .onAppear {
                withAnimation(.linear(duration: 1.4).repeatForever(autoreverses: false)) {
                    phase = 1
                }
            }
    }
}

extension View {
    func shimmer() -> some View { modifier(ShimmerModifier()) }
}

// MARK: - Skeleton Card

struct UpcomingSessionSkeleton: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            HStack {
                RoundedRectangle(cornerRadius: Radius.sm).fill(Color.dianeBorder).frame(width: 48, height: 48)
                Spacer()
                Capsule().fill(Color.dianeBorder).frame(width: 140, height: 22)
            }
            Rectangle().fill(Color.dianeBorderSubtle).frame(height: 1)
            HStack(spacing: Spacing.md) {
                Circle().fill(Color.dianeBorder).frame(width: 48, height: 48)
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    RoundedRectangle(cornerRadius: 4).fill(Color.dianeBorder).frame(width: 120, height: 14)
                    RoundedRectangle(cornerRadius: 4).fill(Color.dianeBorderSubtle).frame(width: 90, height: 11)
                    RoundedRectangle(cornerRadius: 4).fill(Color.dianeBorderSubtle).frame(width: 110, height: 11)
                }
            }
            HStack(spacing: Spacing.sm) {
                ForEach(0..<3, id: \.self) { _ in
                    RoundedRectangle(cornerRadius: Radius.sm).fill(Color.dianeBorder).frame(height: 34).frame(maxWidth: .infinity)
                }
            }
        }
        .padding(Spacing.lg)
        .background(
            RoundedRectangle(cornerRadius: Radius.lg)
                .fill(Color.dianeSurface)
                .overlay(RoundedRectangle(cornerRadius: Radius.lg).strokeBorder(Color.dianeBorder, lineWidth: 1))
        )
        .dianeElevation(Elevation.low)
        .shimmer()
    }
}

struct MainTabView: View {
    @EnvironmentObject var auth: AuthManager
    @StateObject private var insightsVM = InsightsViewModel()
    @State private var showSidebar = false
    @Binding var reminderSessionId: String?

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
        // Navigate to session when tapping a push notification
        .navigationDestination(item: Binding(
            get: { reminderSessionId.map { ReminderSession(id: $0) } },
            set: { reminderSessionId = $0?.id }
        )) { reminder in
            ReminderSessionLoader(sessionId: reminder.id)
        }
    }
}

// Lightweight wrapper so navigationDestination(item:) works with a String
private struct ReminderSession: Identifiable, Hashable { let id: String }

// Loads the session then pushes ChatView
private struct ReminderSessionLoader: View {
    let sessionId: String
    @State private var session: Session?
    @State private var failed = false

    var body: some View {
        Group {
            if let session {
                ChatView(session: session)
            } else if failed {
                Text("Session not found").foregroundStyle(Color.dianeTextSecondary)
            } else {
                ProgressView()
                    .task {
                        session = try? await APIClient.shared.request(.getSession(id: sessionId))
                        if session == nil { failed = true }
                    }
            }
        }
    }
}

// MARK: - Home

struct HomeView: View {
    @EnvironmentObject var auth: AuthManager
    @StateObject private var sessionVM = SessionViewModel()
    @StateObject private var homeVM    = HomeViewModel()
    @State private var showNewSession = false
    @State private var activeSession: Session?

    private var greetingLine: String {
        let h = Calendar.current.component(.hour, from: Date())
        switch h {
        case 5..<12:  return "Good morning"
        case 12..<17: return "Good afternoon"
        default:      return "Good evening"
        }
    }

    private var greetingEmoji: String {
        let h = Calendar.current.component(.hour, from: Date())
        switch h {
        case 5..<12:  return "☀️"
        case 12..<17: return "👋"
        default:      return "🌙"
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.xl) {

                    // ── Greeting ──────────────────────────────────────
                    VStack(alignment: .leading, spacing: 2) {
                        Text(greetingLine)
                            .font(.dianeCaption)
                            .foregroundStyle(Color.dianeTextSecondary)
                            .textCase(.uppercase)
                            .tracking(1.2)
                        HStack(alignment: .center, spacing: Spacing.xs) {
                            Text(auth.currentUser?.name ?? "there")
                                .font(.system(size: 26, weight: .bold, design: .rounded))
                                .foregroundStyle(Color.dianeTextPrimary)
                            Text(greetingEmoji)
                                .font(.system(size: 22))
                        }
                    }
                    .padding(.horizontal, Spacing.lg)
                    .padding(.top, Spacing.md)

                    // ── Talk to Diane CTA ──────────────────────────────
                    Button { showNewSession = true } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: Spacing.xs) {
                                Text("Talk to Diane")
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

                        if sessionVM.isLoading {
                            UpcomingCarousel(isLoading: true, sessions: [], onJoin: { _ in })
                        } else if sessionVM.sessions.isEmpty {
                            emptyUpcoming
                        } else {
                            UpcomingCarousel(
                                isLoading: false,
                                sessions: Array(sessionVM.sessions.prefix(5)),
                                onJoin: { activeSession = $0 },
                                sessionVM: sessionVM
                            )
                        }
                    }

                    // ── Highlights ─────────────────────────────────────
                    HighlightsSection(items: homeVM.highlights)

                    // ── Quick Actions ──────────────────────────────────
                    ActionCardsSection()

                    // ── Mood Check-in ──────────────────────────────────
                    MoodCheckInSection()

                    // ── Healthy Habits ─────────────────────────────────
                    HealthyHabitsSection(items: homeVM.habits)

                    // ── Articles & Videos ──────────────────────────────
                    ArticlesVideosSection(items: homeVM.content)

                    // ── Assessments ────────────────────────────────────
                    AssessmentsSection(items: homeVM.assessments)

                    // ── Self Tests ─────────────────────────────────────
                    SelfTestsSection(items: homeVM.selfTests)

                    Spacer().frame(height: Spacing.xxl)
                }
            }
            .scrollBounceBehavior(.basedOnSize)
            .background(LinearGradient.dianeBackground.ignoresSafeArea())
            .safeAreaInset(edge: .top, spacing: 0) { DianeTopBar() }
            .navigationBarHidden(true)
            .sheet(isPresented: $showNewSession) {
                NewSessionSheet { session in
                    if session.status == .active { activeSession = session }
                }
            }
            .navigationDestination(item: $activeSession) { session in
                ChatView(session: session)
            }
        }
        .task {
            await sessionVM.fetchSessions(status: "scheduled")
            await homeVM.fetchAll()
        }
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
                Text("Tap 'Talk to Diane' to schedule one")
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

// MARK: - Upcoming Carousel

struct UpcomingCarousel: View {
    let isLoading: Bool
    let sessions: [Session]
    let onJoin: (Session) -> Void
    var sessionVM: SessionViewModel? = nil

    @State private var currentIndex = 0

    private let skeletonCount = 2

    var body: some View {
        VStack(spacing: Spacing.sm) {
            if isLoading {
                TabView {
                    ForEach(0..<skeletonCount, id: \.self) { _ in
                        UpcomingSessionSkeleton()
                            .padding(.horizontal, Spacing.lg)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .frame(height: 230)
            } else {
                TabView(selection: $currentIndex) {
                    ForEach(Array(sessions.enumerated()), id: \.element.id) { idx, session in
                        UpcomingSessionCard(session: session, onJoin: { onJoin(session) }, sessionVM: sessionVM)
                            .padding(.horizontal, Spacing.lg)
                            .tag(idx)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .frame(height: 230)
                .animation(Motion.smooth, value: currentIndex)

                if sessions.count > 1 {
                    HStack(spacing: 6) {
                        ForEach(0..<sessions.count, id: \.self) { i in
                            Capsule()
                                .fill(i == currentIndex ? Color.dianePrimary : Color.dianeBorder)
                                .frame(width: i == currentIndex ? 18 : 6, height: 6)
                                .animation(Motion.smooth, value: currentIndex)
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Upcoming Session Card

struct UpcomingSessionCard: View {
    let session: Session
    let onJoin: () -> Void
    var sessionVM: SessionViewModel? = nil

    @State private var showCancelConfirm = false
    @State private var showRescheduleSheet = false
    @State private var newDate = Date()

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

            // ── Header ────────────────────────────────────────────────
            HStack(alignment: .center, spacing: Spacing.md) {
                // Date badge
                VStack(spacing: 1) {
                    Text(monthString)
                        .font(.system(size: 9, weight: .bold, design: .rounded))
                        .foregroundStyle(.white.opacity(0.85))
                        .tracking(1.2)
                    Text(dayString)
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                }
                .frame(width: 52, height: 52)
                .background(LinearGradient.dianePrimary,
                            in: RoundedRectangle(cornerRadius: Radius.md))
                .shadow(color: Color.dianePrimary.opacity(0.30), radius: 8, y: 3)

                VStack(alignment: .leading, spacing: 3) {
                    Text(session.title ?? "Diane AI Session")
                        .font(.dianeSubhead)
                        .foregroundStyle(Color.dianeTextPrimary)
                        .lineLimit(1)
                    HStack(spacing: Spacing.xs) {
                        Image(systemName: "clock")
                            .font(.system(size: 10, weight: .medium))
                        Text("\(weekdayString) · \(timeString)")
                            .font(.dianeCaption)
                    }
                    .foregroundStyle(Color.dianeTextSecondary)
                }

                Spacer()

                // Status pill
                HStack(spacing: 4) {
                    Circle()
                        .fill(Color.dianeSuccess)
                        .frame(width: 6, height: 6)
                    Text("Upcoming")
                        .font(.dianeCaption)
                        .foregroundStyle(Color.dianeSuccess)
                }
                .padding(.horizontal, Spacing.sm)
                .padding(.vertical, 5)
                .background(Color.dianeSuccess.opacity(0.10), in: Capsule())
            }
            .padding(.horizontal, Spacing.lg)
            .padding(.top, Spacing.lg)
            .padding(.bottom, Spacing.md)

            // ── Divider ───────────────────────────────────────────────
            Rectangle()
                .fill(Color.dianeBorderSubtle)
                .frame(height: 1)
                .padding(.horizontal, Spacing.lg)

            // ── Therapist row ─────────────────────────────────────────
            HStack(spacing: Spacing.md) {
                Image("logo-w")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 40, height: 40)
                    .clipShape(Circle())
                    .overlay(Circle().strokeBorder(Color.dianeBorder, lineWidth: 1))

                VStack(alignment: .leading, spacing: 2) {
                    Text("Diane AI")
                        .font(.dianeLabel)
                        .foregroundStyle(Color.dianeTextPrimary)
                    Text("AI Therapy Session")
                        .font(.dianeCaption)
                        .foregroundStyle(Color.dianeTextSecondary)
                }

                Spacer()

                // Join button — primary CTA
                Button(action: onJoin) {
                    HStack(spacing: Spacing.xs) {
                        Image(systemName: "video.fill")
                            .font(.system(size: 11, weight: .semibold))
                        Text("Join")
                            .font(.dianeLabel)
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, Spacing.md)
                    .padding(.vertical, Spacing.sm)
                    .background(LinearGradient.dianePrimary,
                                in: RoundedRectangle(cornerRadius: Radius.sm))
                    .shadow(color: Color.dianePrimary.opacity(0.30), radius: 6, y: 2)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, Spacing.lg)
            .padding(.vertical, Spacing.md)

            // ── Secondary actions ─────────────────────────────────────
            HStack(spacing: Spacing.sm) {
                Button { showRescheduleSheet = true } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "clock.arrow.2.circlepath")
                            .font(.system(size: 11, weight: .medium))
                        Text("Reschedule")
                            .font(.dianeCaption)
                    }
                    .foregroundStyle(Color.dianeTextSecondary)
                    .padding(.horizontal, Spacing.sm)
                    .padding(.vertical, Spacing.xs)
                    .background(
                        RoundedRectangle(cornerRadius: Radius.sm)
                            .fill(Color.dianeSurface)
                            .overlay(RoundedRectangle(cornerRadius: Radius.sm)
                                .strokeBorder(Color.dianeBorder, lineWidth: 1))
                    )
                }
                .buttonStyle(.plain)

                secondaryButton(label: "Message", icon: "bubble.left.fill")

                Spacer()

                Button { showCancelConfirm = true } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "xmark.circle")
                            .font(.system(size: 11, weight: .medium))
                        Text("Cancel")
                            .font(.dianeCaption)
                    }
                    .foregroundStyle(Color.dianeError.opacity(0.80))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, Spacing.lg)
            .padding(.bottom, Spacing.lg)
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
            Button("Cancel Appointment", role: .destructive) {
                Task { await sessionVM?.cancelSession(id: session.id) }
            }
            Button("Keep It", role: .cancel) {}
        }
        .sheet(isPresented: $showRescheduleSheet) {
            NavigationStack {
                ZStack {
                    LinearGradient.dianeBackground.ignoresSafeArea()
                    VStack(spacing: Spacing.lg) {
                        DatePicker("", selection: $newDate, in: Date()..., displayedComponents: [.date, .hourAndMinute])
                            .datePickerStyle(.graphical)
                            .tint(Color.dianePrimary)
                            .padding(.horizontal, Spacing.sm)
                            .background(RoundedRectangle(cornerRadius: Radius.lg).fill(Color.dianeSurface))
                            .padding(.horizontal, Spacing.lg)
                        Spacer()
                    }
                    .padding(.top, Spacing.md)
                }
                .navigationTitle("Reschedule Session")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { showRescheduleSheet = false }
                            .foregroundStyle(Color.dianeTextSecondary)
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save") {
                            showRescheduleSheet = false
                            Task { await sessionVM?.rescheduleSession(id: session.id, scheduledAt: newDate) }
                        }
                        .foregroundStyle(Color.dianePrimary)
                    }
                }
            }
            .presentationDetents([.medium])
        }
    }

    @ViewBuilder
    private func secondaryButton(label: String, icon: String) -> some View {
        Button {} label: {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 11, weight: .medium))
                Text(label)
                    .font(.dianeCaption)
            }
            .foregroundStyle(Color.dianeTextSecondary)
            .padding(.horizontal, Spacing.sm)
            .padding(.vertical, Spacing.xs)
            .background(
                RoundedRectangle(cornerRadius: Radius.sm)
                    .fill(Color.dianeSurface)
                    .overlay(RoundedRectangle(cornerRadius: Radius.sm)
                        .strokeBorder(Color.dianeBorder, lineWidth: 1))
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Highlights

struct HighlightsSection: View {
    let items: [HomeHighlight]
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Text("Highlights")
                .font(.dianeSubhead)
                .foregroundStyle(Color.dianeTextPrimary)
                .padding(.horizontal, Spacing.lg)

            if !items.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: Spacing.sm) {
                        ForEach(items) { item in HighlightCard(item: item) }
                    }
                    .padding(.horizontal, Spacing.lg)
                }
            }
        }
    }
}

struct HighlightCard: View {
    let item: HomeHighlight

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            let badgeColor = Color(hex: item.badgeColor)
            // Badge
            Text(item.badge)
                .font(.system(size: 9, weight: .bold, design: .rounded))
                .tracking(1)
                .foregroundStyle(badgeColor)
                .padding(.horizontal, Spacing.sm)
                .padding(.vertical, 3)
                .background(badgeColor.opacity(0.15), in: Capsule())

            // Title
            Text(item.title)
                .font(.dianeSubhead)
                .foregroundStyle(Color(hex: "1A1A2E"))
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)

            Spacer()

            HStack {
                HStack(spacing: Spacing.xs) {
                    Image(systemName: "clock")
                        .font(.system(size: 10))
                    Text(item.dateLabel)
                        .font(.dianeCaption)
                }
                .foregroundStyle(badgeColor.opacity(0.7))

                Spacer()

                Button {} label: {
                    Text("Start")
                        .font(.dianeLabel)
                        .foregroundStyle(.white)
                        .padding(.horizontal, Spacing.sm)
                        .padding(.vertical, 4)
                        .background(badgeColor, in: Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(Spacing.md)
        .frame(width: 160, height: 120)
        .background(Color(hex: item.cardBg), in: RoundedRectangle(cornerRadius: Radius.lg))
    }
}

// MARK: - Action Cards

struct ActionCardItem: Identifiable {
    let id = UUID()
    let image: String
    let tag: String
    let tagColor: Color
    let title: String
    let subtitle: String
    let buttonLabel: String
}

private let actionCards: [ActionCardItem] = [
    .init(
        image: "ic-clinic",
        tag: "NEARBY",
        tagColor: .dianeSuccess,
        title: "Visit a Mental Health\nClinic Near You",
        subtitle: "Find certified clinics in your area",
        buttonLabel: "Find Clinic"
    ),
    .init(
        image: "ic-chat",
        tag: "INSTANT",
        tagColor: .dianePrimary,
        title: "Connect with a\nPsychologist Now",
        subtitle: "Talk to a licensed agent instantly",
        buttonLabel: "Connect"
    ),
    .init(
        image: "ic-book",
        tag: "RESOURCES",
        tagColor: .dianeWarning,
        title: "Browse Therapy\nReading Materials",
        subtitle: "Curated books & articles for you",
        buttonLabel: "Explore"
    ),
    .init(
        image: "ic-journal",
        tag: "DAILY",
        tagColor: .dianeSecondary,
        title: "Write in Your\nWellness Journal",
        subtitle: "Track thoughts & reflect on progress",
        buttonLabel: "Open Journal"
    ),
]

struct ActionCardsSection: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Text("Quick Actions")
                .font(.dianeSubhead)
                .foregroundStyle(Color.dianeTextPrimary)
                .padding(.horizontal, Spacing.lg)

            VStack(spacing: Spacing.sm) {
                ForEach(actionCards) { item in
                    ActionCard(item: item)
                        .padding(.horizontal, Spacing.lg)
                }
            }
        }
    }
}

struct ActionCard: View {
    let item: ActionCardItem

    var body: some View {
        HStack(spacing: 0) {

            // ── Illustration panel ────────────────────────────────────
            ZStack {
                item.tagColor.opacity(0.08)
                Image(item.image)
                    .resizable()
                    .scaledToFit()
                    .padding(Spacing.sm)
            }
            .frame(width: 100)
            .frame(maxHeight: .infinity)
            .background(
                UnevenRoundedRectangle(
                    topLeadingRadius: Radius.lg,
                    bottomLeadingRadius: Radius.lg,
                    bottomTrailingRadius: 0,
                    topTrailingRadius: 0
                )
                .fill(item.tagColor.opacity(0.08))
            )

            // ── Divider ───────────────────────────────────────────────
            Rectangle()
                .fill(Color.dianeBorder)
                .frame(width: 1)

            // ── Content ───────────────────────────────────────────────
            VStack(alignment: .leading, spacing: Spacing.sm) {

                // Tag
                Text(item.tag)
                    .font(.system(size: 9, weight: .bold, design: .rounded))
                    .tracking(1.2)
                    .foregroundStyle(item.tagColor)
                    .padding(.horizontal, Spacing.sm)
                    .padding(.vertical, 3)
                    .background(item.tagColor.opacity(0.12), in: Capsule())

                // Title
                Text(item.title)
                    .font(.dianeSubhead)
                    .foregroundStyle(Color.dianeTextPrimary)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)

                // Subtitle
                Text(item.subtitle)
                    .font(.dianeCaption)
                    .foregroundStyle(Color.dianeTextSecondary)
                    .lineLimit(1)

                // Button
                Button {} label: {
                    HStack(spacing: Spacing.xs) {
                        Text(item.buttonLabel)
                            .font(.dianeLabel)
                        Image(systemName: "arrow.right")
                            .font(.system(size: 10, weight: .semibold))
                    }
                    .foregroundStyle(item.tagColor)
                    .padding(.horizontal, Spacing.md)
                    .padding(.vertical, Spacing.xs)
                    .background(
                        Capsule()
                            .strokeBorder(item.tagColor.opacity(0.4), lineWidth: 1)
                    )
                }
                .buttonStyle(.plain)
            }
            .padding(Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(height: 140)
        .background(
            RoundedRectangle(cornerRadius: Radius.lg)
                .fill(Color.dianeSurface)
                .overlay(
                    RoundedRectangle(cornerRadius: Radius.lg)
                        .strokeBorder(Color.dianeBorder, lineWidth: 1)
                )
        )
        .dianeElevation(Elevation.low)
    }
}

// MARK: - Mood Check-in

struct MoodCheckInSection: View {
    @State private var selected: String? = nil
    @State private var showLogSheet = false
    @StateObject private var moodVM = MoodViewModel()

    private let moods: [(emoji: String, label: String, color: Color, score: Int)] = [
        ("😄", "Great",    Color(hex: "3DAD78"), 9),
        ("🙂", "Good",     Color(hex: "7B6CF0"), 7),
        ("😐", "Okay",     Color(hex: "3A7FC1"), 5),
        ("😔", "Low",      Color(hex: "C98A1A"), 3),
        ("😢", "Sad",      Color(hex: "E5534B"), 2),
        ("😤", "Stressed", Color(hex: "9B59B6"), 4),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("How are you feeling today?")
                        .font(.dianeSubhead)
                        .foregroundStyle(Color.dianeTextPrimary)
                    Text("Tap to log your current mood")
                        .font(.dianeCaption)
                        .foregroundStyle(Color.dianeTextSecondary)
                }
                Spacer()
                if selected != nil {
                    Button { showLogSheet = true } label: {
                        HStack(spacing: 4) {
                            Text("Log it")
                                .font(.dianeCaption)
                            Image(systemName: "arrow.right")
                                .font(.system(size: 10, weight: .semibold))
                        }
                        .foregroundStyle(Color.dianePrimary)
                    }
                    .buttonStyle(.plain)
                    .transition(.opacity.combined(with: .move(edge: .trailing)))
                }
            }
            .padding(.horizontal, Spacing.lg)
            .animation(Motion.smooth, value: selected)

            HStack(spacing: 0) {
                ForEach(moods, id: \.label) { mood in
                    let isSelected = selected == mood.label
                    Button {
                        withAnimation(Motion.bounce) { selected = mood.label }
                    } label: {
                        VStack(spacing: Spacing.xs) {
                            Text(mood.emoji)
                                .font(.system(size: 26))
                                .scaleEffect(isSelected ? 1.25 : 1.0)
                                .animation(Motion.bounce, value: isSelected)
                            Text(mood.label)
                                .font(.system(size: 9, weight: isSelected ? .bold : .medium, design: .rounded))
                                .foregroundStyle(isSelected ? mood.color : Color.dianeTextSecondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, Spacing.md)
                        .background(
                            RoundedRectangle(cornerRadius: Radius.sm)
                                .fill(isSelected ? mood.color.opacity(0.12) : Color.clear)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, Spacing.xs)
            .padding(.vertical, Spacing.xs)
            .background(
                RoundedRectangle(cornerRadius: Radius.lg)
                    .fill(Color.dianeSurface)
                    .overlay(RoundedRectangle(cornerRadius: Radius.lg)
                        .strokeBorder(Color.dianeBorder, lineWidth: 1))
            )
            .padding(.horizontal, Spacing.lg)
        }
        .sheet(isPresented: $showLogSheet) {
            LogMoodSheet(vm: moodVM, initialScore: moods.first(where: { $0.label == selected })?.score ?? 5)
        }
    }
}

// MARK: - Healthy Habits

struct HealthyHabitsSection: View {
    let items: [HomeHabit]
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            HStack(alignment: .lastTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Subscribe & Build")
                        .font(.dianeSubhead)
                        .foregroundStyle(Color.dianeTextPrimary)
                    Text("Healthy Habits")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.dianePrimary)
                }
                Spacer()
                Text("See all")
                    .font(.dianeCaption)
                    .foregroundStyle(Color.dianeSecondary)
            }
            .padding(.horizontal, Spacing.lg)

            if !items.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: Spacing.sm) {
                        ForEach(items) { card in HabitCard(item: card) }
                    }
                    .padding(.horizontal, Spacing.lg)
                }
            }
        }
    }
}

struct HabitCard: View {
    let item: HomeHabit

    var body: some View {
        VStack(alignment: .center, spacing: Spacing.sm) {
            // Icon
            ZStack {
                RoundedRectangle(cornerRadius: Radius.md)
                    .fill(Color(hex: item.iconBg))
                    .frame(width: 52, height: 52)
                Image(systemName: item.icon)
                    .font(.system(size: 22, weight: .medium))
                    .foregroundStyle(Color(hex: item.iconFg))
            }

            // Title
            Text(item.title)
                .font(.dianeLabel)
                .foregroundStyle(Color.dianeTextPrimary)
                .multilineTextAlignment(.center)
                .lineLimit(2)

            // Subtitle
            Text(item.subtitle)
                .font(.system(size: 10, weight: .regular, design: .rounded))
                .foregroundStyle(Color.dianeTextSecondary)
                .multilineTextAlignment(.center)
                .lineLimit(3)
                .fixedSize(horizontal: false, vertical: true)

            Spacer()

            // Button
            Button {} label: {
                Text("Subscribe")
                    .font(.dianeLabel)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, Spacing.xs)
                    .background(LinearGradient.dianePrimary, in: RoundedRectangle(cornerRadius: Radius.sm))
            }
            .buttonStyle(.plain)
        }
        .padding(Spacing.md)
        .frame(width: 168)
        .background(
            RoundedRectangle(cornerRadius: Radius.lg)
                .fill(Color.dianeSurface)
                .overlay(RoundedRectangle(cornerRadius: Radius.lg).strokeBorder(Color.dianeBorder, lineWidth: 1))
        )
        .dianeElevation(Elevation.low)
    }
}

// MARK: - Articles & Videos

struct ArticlesVideosSection: View {
    let items: [HomeContent]
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Articles & Videos")
                        .font(.dianeSubhead)
                        .foregroundStyle(Color.dianeTextPrimary)
                    Text("For Self-Improvement")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(Color.dianeTextSecondary)
                }
                Spacer()
                Text("Browse")
                    .font(.dianeCaption)
                    .foregroundStyle(Color.dianeSecondary)
            }
            .padding(.horizontal, Spacing.lg)

            if items.isEmpty {
                VStack(spacing: Spacing.md) {
                    ZStack {
                        Circle()
                            .fill(Color(hex: "EDE9FF"))
                            .frame(width: 64, height: 64)
                        Image(systemName: "play.rectangle.on.rectangle")
                            .font(.system(size: 26, weight: .medium))
                            .foregroundStyle(Color(hex: "7B6CF0"))
                    }
                    VStack(spacing: Spacing.xs) {
                        Text("No content yet")
                            .font(.dianeSubhead)
                            .foregroundStyle(Color.dianeTextPrimary)
                        Text("Articles and videos curated for your\nwellness journey will appear here")
                            .font(.dianeCaption)
                            .foregroundStyle(Color.dianeTextSecondary)
                            .multilineTextAlignment(.center)
                    }
                    Button {} label: {
                        HStack(spacing: Spacing.xs) {
                            Text("Explore Library")
                                .font(.dianeLabel)
                            Image(systemName: "arrow.right")
                                .font(.system(size: 10, weight: .semibold))
                        }
                        .foregroundStyle(Color(hex: "7B6CF0"))
                        .padding(.horizontal, Spacing.lg)
                        .padding(.vertical, Spacing.sm)
                        .background(
                            Capsule().strokeBorder(Color(hex: "7B6CF0").opacity(0.4), lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, Spacing.xl)
                .background(
                    RoundedRectangle(cornerRadius: Radius.lg)
                        .fill(Color.dianeSurface)
                        .overlay(RoundedRectangle(cornerRadius: Radius.lg).strokeBorder(Color.dianeBorder, lineWidth: 1))
                )
                .padding(.horizontal, Spacing.lg)
            }
        }
    }
}

// MARK: - Assessments

struct AssessmentsSection: View {
    let items: [HomeAssessment]
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Assessments")
                        .font(.dianeSubhead)
                        .foregroundStyle(Color.dianeTextPrimary)
                    Text("Know yourself better")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(Color.dianeTextSecondary)
                }
                Spacer()
                Text("View all")
                    .font(.dianeCaption)
                    .foregroundStyle(Color.dianeSecondary)
            }
            .padding(.horizontal, Spacing.lg)

            if items.isEmpty {
                VStack(spacing: Spacing.md) {
                    ZStack {
                        Circle()
                            .fill(Color(hex: "E2F5EC"))
                            .frame(width: 64, height: 64)
                        Image(systemName: "checklist.checked")
                            .font(.system(size: 26, weight: .medium))
                            .foregroundStyle(Color(hex: "3DAD78"))
                    }
                    VStack(spacing: Spacing.xs) {
                        Text("No assessments taken")
                            .font(.dianeSubhead)
                            .foregroundStyle(Color.dianeTextPrimary)
                        Text("Complete assessments to gain deeper\ninsights into your mental wellness")
                            .font(.dianeCaption)
                            .foregroundStyle(Color.dianeTextSecondary)
                            .multilineTextAlignment(.center)
                    }
                    Button {} label: {
                        HStack(spacing: Spacing.xs) {
                            Text("Start Assessment")
                                .font(.dianeLabel)
                            Image(systemName: "arrow.right")
                                .font(.system(size: 10, weight: .semibold))
                        }
                        .foregroundStyle(Color(hex: "3DAD78"))
                        .padding(.horizontal, Spacing.lg)
                        .padding(.vertical, Spacing.sm)
                        .background(
                            Capsule().strokeBorder(Color(hex: "3DAD78").opacity(0.4), lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, Spacing.xl)
                .background(
                    RoundedRectangle(cornerRadius: Radius.lg)
                        .fill(Color.dianeSurface)
                        .overlay(RoundedRectangle(cornerRadius: Radius.lg).strokeBorder(Color.dianeBorder, lineWidth: 1))
                )
                .padding(.horizontal, Spacing.lg)
            }
        }
    }
}

// MARK: - Self Tests Carousel


struct SelfTestsSection: View {
    let items: [HomeSelfTest]
    @State private var currentIndex = 0

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Discover Yourself")
                        .font(.dianeSubhead)
                        .foregroundStyle(Color.dianeTextPrimary)
                    Text("Take a self-test")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(Color.dianeTextSecondary)
                }
                Spacer()
                HStack(spacing: 5) {
                    ForEach(0..<items.count, id: \.self) { i in
                        Capsule()
                            .fill(i == currentIndex ? Color.dianePrimary : Color.dianeBorder)
                            .frame(width: i == currentIndex ? 16 : 5, height: 5)
                            .animation(Motion.smooth, value: currentIndex)
                    }
                }
            }
            .padding(.horizontal, Spacing.lg)

            if !items.isEmpty {
                TabView(selection: $currentIndex) {
                    ForEach(Array(items.enumerated()), id: \.element.id) { idx, test in
                        SelfTestCard(item: test)
                            .padding(.horizontal, Spacing.lg)
                            .tag(idx)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .frame(height: 220)
                .animation(Motion.smooth, value: currentIndex)
            }
        }
    }
}

struct SelfTestCard: View {
    let item: HomeSelfTest

    var body: some View {
        let gradientColors = [Color(hex: item.gradientStart), Color(hex: item.gradientEnd)]
        ZStack(alignment: .bottomLeading) {
            // Gradient background
            LinearGradient(
                colors: gradientColors,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            // Decorative circles
            Circle()
                .fill(.white.opacity(0.06))
                .frame(width: 180, height: 180)
                .offset(x: 160, y: -60)
            Circle()
                .fill(.white.opacity(0.06))
                .frame(width: 120, height: 120)
                .offset(x: 200, y: 40)

            // Content
            VStack(alignment: .leading, spacing: Spacing.md) {
                // Icon + duration row
                HStack(alignment: .top) {
                    ZStack {
                        RoundedRectangle(cornerRadius: Radius.sm)
                            .fill(Color(hex: item.iconBg))
                            .frame(width: 44, height: 44)
                        Image(systemName: item.icon)
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundStyle(Color(hex: item.iconFg))
                    }
                    Spacer()
                    HStack(spacing: Spacing.xs) {
                        Image(systemName: "clock")
                            .font(.system(size: 10))
                        Text(item.duration)
                            .font(.dianeCaption)
                    }
                    .foregroundStyle(.white.opacity(0.75))
                    .padding(.horizontal, Spacing.sm)
                    .padding(.vertical, 4)
                    .background(.white.opacity(0.15), in: Capsule())
                }

                // Title
                Text(item.title)
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .lineLimit(2)

                // Subtitle
                Text(item.subtitle)
                    .font(.dianeCaption)
                    .foregroundStyle(.white.opacity(0.80))
                    .lineLimit(2)

                // Button
                Button {} label: {
                    HStack(spacing: Spacing.xs) {
                        Text("Take Test")
                            .font(.dianeLabel)
                        Image(systemName: "arrow.right")
                            .font(.system(size: 10, weight: .bold))
                    }
                    .foregroundStyle(gradientColors[0])
                    .padding(.horizontal, Spacing.md)
                    .padding(.vertical, Spacing.sm)
                    .background(.white, in: Capsule())
                }
                .buttonStyle(.plain)
            }
            .padding(Spacing.lg)
        }
        .clipShape(RoundedRectangle(cornerRadius: Radius.xl))
        .dianeElevation(Elevation.mid)
    }
}

// MARK: - New Session Sheet  (4-step wizard)

private enum ExpertChoice { case diane, manual }
private enum SessionMode  { case chat, voice, video }

private struct TopicCategory: Identifiable {
    let id = UUID()
    let name: String
    let icon: String
    let color: Color
    let subtitle: String
    let topics: [TopicItem]
}

private struct TopicItem: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let subtitle: String
    let icon: String
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
    static func == (l: TopicItem, r: TopicItem) -> Bool { l.id == r.id }
}

private let topicCategories: [TopicCategory] = [
    .init(
        name: "Anxiety, Stress & Burnout", icon: "brain.head.profile", color: Color(hex: "7B6CF0"),
        subtitle: "Manage worry, panic, and daily pressure",
        topics: [
            .init(title: "Generalized Anxiety",      subtitle: "Persistent worry and overthinking",          icon: "waveform.path.ecg"),
            .init(title: "Panic Attacks",             subtitle: "Sudden intense fear episodes",               icon: "bolt.heart"),
            .init(title: "Stress & Burnout",          subtitle: "Overwhelm from work or life demands",        icon: "flame.fill"),
            .init(title: "Social Anxiety",            subtitle: "Fear of judgment in social situations",      icon: "person.3.fill"),
            .init(title: "Performance Anxiety",       subtitle: "Pressure around exams, work, or sports",     icon: "chart.line.uptrend.xyaxis"),
            .init(title: "Health Anxiety",            subtitle: "Excessive worry about illness",              icon: "cross.case.fill"),
            .init(title: "Chronic Stress",            subtitle: "Long-term tension affecting daily life",     icon: "clock.badge.exclamationmark"),
        ]
    ),
    .init(
        name: "Mood, Depression & Low Motivation", icon: "cloud.drizzle.fill", color: Color(hex: "3A7FC1"),
        subtitle: "Navigate low mood, sadness, and motivation",
        topics: [
            .init(title: "Depression",                subtitle: "Persistent sadness and hopelessness",        icon: "moon.zzz.fill"),
            .init(title: "Low Motivation",            subtitle: "Difficulty starting or completing tasks",    icon: "battery.25percent"),
            .init(title: "Emotional Numbness",        subtitle: "Feeling disconnected or empty",              icon: "circle.dashed"),
            .init(title: "Seasonal Mood Changes",     subtitle: "Mood shifts tied to seasons or weather",     icon: "cloud.sun.fill"),
            .init(title: "Postpartum Mood",           subtitle: "Emotional changes after childbirth",         icon: "figure.and.child.holdinghands"),
            .init(title: "Bipolar Mood Patterns",     subtitle: "Managing highs and lows",                    icon: "arrow.up.arrow.down"),
            .init(title: "Anhedonia",                 subtitle: "Loss of pleasure in things you once enjoyed", icon: "heart.slash.fill"),
        ]
    ),
    .init(
        name: "Relationships & Social Dynamics", icon: "person.2.fill", color: Color(hex: "C0396B"),
        subtitle: "Build healthier connections with others",
        topics: [
            .init(title: "Romantic Relationships",    subtitle: "Intimacy, trust, and communication",         icon: "heart.fill"),
            .init(title: "Family Dynamics",           subtitle: "Navigating family conflict and roles",        icon: "house.fill"),
            .init(title: "Friendship & Social Life",  subtitle: "Building and maintaining friendships",        icon: "person.3.sequence.fill"),
            .init(title: "Boundaries",                subtitle: "Setting and respecting personal limits",      icon: "shield.fill"),
            .init(title: "Loneliness & Isolation",    subtitle: "Feeling disconnected from others",           icon: "person.fill.xmark"),
            .init(title: "Communication Skills",      subtitle: "Expressing yourself clearly and kindly",      icon: "bubble.left.and.bubble.right.fill"),
            .init(title: "Codependency",              subtitle: "Unhealthy reliance on others",               icon: "link"),
            .init(title: "Conflict Resolution",       subtitle: "Handling disagreements constructively",       icon: "arrow.triangle.2.circlepath"),
        ]
    ),
    .init(
        name: "Self-Esteem, Identity & Self-Discovery", icon: "sparkles", color: Color(hex: "9B59B6"),
        subtitle: "Understand who you are and who you want to be",
        topics: [
            .init(title: "Self-Esteem",               subtitle: "Building confidence and self-worth",         icon: "star.fill"),
            .init(title: "Identity & Values",         subtitle: "Clarifying what matters most to you",        icon: "person.crop.circle.badge.questionmark"),
            .init(title: "Life Purpose",              subtitle: "Finding meaning and direction",              icon: "map.fill"),
            .init(title: "Personal Growth",           subtitle: "Becoming the best version of yourself",      icon: "arrow.up.forward.circle.fill"),
            .init(title: "Perfectionism",             subtitle: "Letting go of unrealistic standards",        icon: "checkmark.seal.fill"),
            .init(title: "Inner Critic",              subtitle: "Quieting harsh self-judgment",               icon: "speaker.slash.fill"),
            .init(title: "Body Image",                subtitle: "Developing a healthier relationship with your body", icon: "figure.stand"),
        ]
    ),
    .init(
        name: "Career, Academics & Decision-Making", icon: "briefcase.fill", color: Color(hex: "C98A1A"),
        subtitle: "Navigate work, studies, and big life choices",
        topics: [
            .init(title: "Career Stress",             subtitle: "Pressure, burnout, or job dissatisfaction",  icon: "building.2.fill"),
            .init(title: "Academic Pressure",         subtitle: "Exams, grades, and student life stress",     icon: "graduationcap.fill"),
            .init(title: "Decision-Making",           subtitle: "Clarity on big life choices",                icon: "arrow.triangle.branch"),
            .init(title: "Work-Life Balance",         subtitle: "Reclaiming time and energy",                 icon: "scale.3d"),
            .init(title: "Financial Stress",          subtitle: "Anxiety around money and security",          icon: "dollarsign.circle.fill"),
            .init(title: "Imposter Syndrome",         subtitle: "Overcoming self-doubt at work or school",    icon: "person.fill.questionmark"),
            .init(title: "Procrastination",           subtitle: "Breaking the cycle of avoidance",            icon: "clock.badge.xmark"),
        ]
    ),
    .init(
        name: "Grief, Loss & Life Transitions", icon: "leaf.fill", color: Color(hex: "3DAD78"),
        subtitle: "Heal through endings, change, and new beginnings",
        topics: [
            .init(title: "Grief & Bereavement",       subtitle: "Processing the loss of a loved one",         icon: "cloud.rain.fill"),
            .init(title: "Relationship Breakups",     subtitle: "Healing after separation or divorce",        icon: "heart.slash"),
            .init(title: "Major Life Changes",        subtitle: "Moving, retirement, or role transitions",    icon: "arrow.2.squarepath"),
            .init(title: "Loss of Identity",          subtitle: "Rediscovering yourself after a big change",  icon: "person.crop.circle.badge.minus"),
            .init(title: "Empty Nest",                subtitle: "Adjusting when children leave home",         icon: "house.and.flag.fill"),
            .init(title: "Job Loss",                  subtitle: "Coping with unemployment or redundancy",     icon: "briefcase.fill"),
            .init(title: "Anticipatory Grief",        subtitle: "Grieving before a loss occurs",              icon: "hourglass"),
        ]
    ),
    .init(
        name: "Emotional Regulation & Impulse Control", icon: "heart.text.square.fill", color: Color(hex: "E5534B"),
        subtitle: "Manage intense emotions and reactive patterns",
        topics: [
            .init(title: "Emotional Regulation",      subtitle: "Managing intense or overwhelming feelings",  icon: "dial.medium.fill"),
            .init(title: "Anger Management",          subtitle: "Understanding and channeling anger",         icon: "flame"),
            .init(title: "Impulse Control",           subtitle: "Pausing before reacting",                    icon: "hand.raised.fill"),
            .init(title: "Trauma & PTSD",             subtitle: "Healing from past painful experiences",      icon: "bandage.fill"),
            .init(title: "Emotional Intelligence",    subtitle: "Reading and responding to emotions wisely",  icon: "brain"),
            .init(title: "Shame & Guilt",             subtitle: "Working through self-blame and regret",      icon: "eye.slash.fill"),
            .init(title: "Emotional Avoidance",       subtitle: "Facing feelings instead of suppressing them", icon: "arrow.uturn.backward.circle"),
        ]
    ),
    .init(
        name: "Habits, Sleep & Daily Mental Wellness", icon: "bolt.heart.fill", color: Color(hex: "F0A429"),
        subtitle: "Build routines that support your mind and body",
        topics: [
            .init(title: "Sleep & Rest",              subtitle: "Improving sleep quality and routines",       icon: "moon.fill"),
            .init(title: "Mindfulness",               subtitle: "Staying present and grounded",               icon: "leaf"),
            .init(title: "Habit Building",            subtitle: "Creating and sticking to healthy habits",    icon: "checkmark.circle.fill"),
            .init(title: "Morning Routines",          subtitle: "Starting your day with intention",           icon: "sunrise.fill"),
            .init(title: "Productivity & Focus",      subtitle: "Time management and deep work",              icon: "timer"),
            .init(title: "Journaling",                subtitle: "Reflective writing for self-awareness",      icon: "pencil.and.list.clipboard"),
            .init(title: "Gratitude Practice",        subtitle: "Shifting focus to what's going well",        icon: "hands.sparkles.fill"),
            .init(title: "Digital Detox",             subtitle: "Reducing screen time and tech stress",       icon: "iphone.slash"),
            .init(title: "Physical Wellness",         subtitle: "Movement, nutrition, and body care",         icon: "figure.run"),
            .init(title: "Goal Setting",              subtitle: "Defining and pursuing meaningful goals",     icon: "target"),
        ]
    ),
    .init(
        name: "LGBTQIA+ Affirming Care & Identity", icon: "heart.fill", color: Color(hex: "FF6B9D"),
        subtitle: "Safe, inclusive support for every identity",
        topics: [
            .init(title: "LGBTQIA+ Affirming Therapy", subtitle: "Culturally safe and inclusive support",     icon: "person.2.wave.2.fill"),
            .init(title: "Gender Identity",           subtitle: "Exploring and affirming your gender",        icon: "person.fill.questionmark"),
            .init(title: "Coming Out Support",        subtitle: "Navigating disclosure to family & friends",  icon: "door.left.hand.open"),
            .init(title: "Minority Stress",           subtitle: "Coping with discrimination and stigma",      icon: "shield.lefthalf.filled"),
            .init(title: "Cultural & Racial Identity", subtitle: "Navigating heritage, race, and belonging",  icon: "globe.americas.fill"),
            .init(title: "Family Acceptance",         subtitle: "Navigating rejection or conditional love",   icon: "house.fill"),
            .init(title: "Queer Relationships",       subtitle: "Dynamics unique to LGBTQIA+ partnerships",   icon: "heart.circle.fill"),
        ]
    ),
    .init(
        name: "Sexual Wellness & Intimacy", icon: "heart.circle.fill", color: Color(hex: "C0396B"),
        subtitle: "Explore healthy intimacy and sexual wellbeing",
        topics: [
            .init(title: "Sexual Wellness",           subtitle: "Healthy attitudes toward intimacy",          icon: "heart.circle.fill"),
            .init(title: "Intimacy & Connection",     subtitle: "Building deeper emotional and physical bonds", icon: "person.2.fill"),
            .init(title: "Sexual Anxiety",            subtitle: "Worry or fear around sexual experiences",    icon: "waveform.path.ecg"),
            .init(title: "Body Image & Sexuality",    subtitle: "Feeling comfortable in your own skin",       icon: "figure.stand"),
            .init(title: "Desire & Libido",           subtitle: "Understanding changes in sexual drive",      icon: "flame.fill"),
            .init(title: "Relationship Intimacy",     subtitle: "Reconnecting with a partner emotionally",    icon: "heart.fill"),
            .init(title: "Past Sexual Trauma",        subtitle: "Healing safely with professional support",   icon: "bandage.fill"),
        ]
    ),
]

struct NewSessionSheet: View {
    let onSessionCreated: (Session) -> Void
    @StateObject private var vm = SessionViewModel()
    @Environment(\.dismiss) var dismiss

    enum ScheduleChoice { case now, later }

    @State private var step = 0                          // 0 expert · 1 category · 2 subcategory · 3 mode · 4 begin/schedule · 5 date
    @State private var expertChoice: ExpertChoice = .diane
    @State private var selectedCategory: TopicCategory? = nil
    @State private var selectedTopics: Set<TopicItem> = []
    @State private var sessionMode: SessionMode = .chat
    @State private var scheduleChoice: ScheduleChoice = .now
    @State private var selectedDate = Date()
    @State private var pendingSession: Session?

    private let totalSteps = 6

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient.dianeBackground.ignoresSafeArea()

                VStack(spacing: 0) {
                    // ── Progress bar ──────────────────────────────────
                    progressBar
                        .padding(.horizontal, Spacing.lg)
                        .padding(.top, Spacing.sm)
                        .padding(.bottom, Spacing.md)

                    // ── Step content ──────────────────────────────────
                    ZStack {
                        if step == 0 { step0.transition(stepTransition(forward: true)) }
                        if step == 1 { step1.transition(stepTransition(forward: step > 0)) }
                        if step == 2 { step2.transition(stepTransition(forward: step > 1)) }
                        if step == 3 { step3.transition(stepTransition(forward: step > 2)) }
                        if step == 4 { step4.transition(stepTransition(forward: step > 3)) }
                        if step == 5 { step5.transition(stepTransition(forward: step > 4)) }
                    }
                    .animation(Motion.smooth, value: step)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                    // ── Navigation buttons ────────────────────────────
                    navButtons
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(Color.dianeTextSecondary)
                }
                ToolbarItem(placement: .principal) {
                    Text(stepTitle)
                        .font(.dianeLabel)
                        .foregroundStyle(Color.dianeTextSecondary)
                }
            }
        }
        .onDisappear {
            if let s = pendingSession, s.status == .active { onSessionCreated(s) }
        }
    }

    // MARK: Progress bar
    private var progressBar: some View {
        HStack(spacing: Spacing.xs) {
            ForEach(0..<totalSteps, id: \.self) { i in
                Capsule()
                    .fill(i <= step ? Color.dianePrimary : Color.dianeBorder)
                    .frame(height: 4)
                    .animation(Motion.smooth, value: step)
            }
        }
    }

    private var stepTitle: String {
        switch step {
        case 0: return "Step 1 of 6 · Expert"
        case 1: return "Step 2 of 6 · Focus Area"
        case 2: return "Step 3 of 6 · \(selectedCategory?.name ?? "Topics")"
        case 3: return "Step 4 of 6 · Session Mode"
        case 4: return "Step 5 of 6 · When to Start"
        default: return "Step 6 of 6 · Schedule"
        }
    }

    private func stepTransition(forward: Bool) -> AnyTransition {
        .asymmetric(
            insertion: .move(edge: forward ? .trailing : .leading).combined(with: .opacity),
            removal:   .move(edge: forward ? .leading  : .trailing).combined(with: .opacity)
        )
    }

    // MARK: - Step 0 · Expert choice
    private var step0: some View {
        VStack(spacing: Spacing.lg) {
            stepHeader(
                icon: "person.badge.shield.checkmark.fill",
                iconColor: Color.dianePrimary,
                title: "Choose Your Expert",
                subtitle: "How would you like to be matched?"
            )

            // Primary option — full card
            Button {
                withAnimation(Motion.smooth) {
                    expertChoice = .diane
                    step = 1
                }
            } label: {
                HStack(spacing: Spacing.md) {
                    ZStack {
                        RoundedRectangle(cornerRadius: Radius.sm)
                            .fill(.white.opacity(0.20))
                            .frame(width: 42, height: 42)
                        Image(systemName: "sparkles")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(.white)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Let Diane Choose")
                            .font(.dianeSubhead)
                            .foregroundStyle(.white)
                        Text("AI-matched to your needs")
                            .font(.dianeBodySmall)
                            .foregroundStyle(.white.opacity(0.75))
                    }
                    Spacer()
                    Image(systemName: "arrow.right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.80))
                }
                .padding(Spacing.md)
                .background(LinearGradient.dianePrimary, in: RoundedRectangle(cornerRadius: Radius.lg))
                .shadow(color: Color.dianePrimary.opacity(0.35), radius: 12, y: 4)
            }
            .buttonStyle(.plain)
            .padding(.horizontal, Spacing.lg)

            // Secondary option — text link
            Button {
                withAnimation(Motion.smooth) {
                    expertChoice = .manual
                    step = 1
                }
            } label: {
                HStack(spacing: Spacing.xs) {
                    Text("Browse & choose my own expert")
                        .font(.dianeBody)
                        .foregroundStyle(Color.dianeTextSecondary)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Color.dianeTextPlaceholder)
                }
            }
            .buttonStyle(.plain)

            Spacer()
        }
    }

    // MARK: - Step 1 · Category list
    private var step1: some View {
        VStack(spacing: 0) {
            stepHeader(
                icon: "list.bullet.rectangle.portrait.fill",
                iconColor: Color(hex: "3A7FC1"),
                title: "What Would You Like to Work On?",
                subtitle: "Choose a focus area to get started"
            )
            .padding(.horizontal, Spacing.lg)
            .padding(.bottom, Spacing.lg)

            ScrollView(showsIndicators: false) {
                VStack(spacing: Spacing.sm) {
                    ForEach(topicCategories) { cat in
                        categoryCard(cat)
                    }
                }
                .padding(.horizontal, Spacing.lg)
                .padding(.bottom, Spacing.lg)
            }
        }
    }

    @ViewBuilder
    private func categoryCard(_ cat: TopicCategory) -> some View {
        Button {
            withAnimation(Motion.smooth) {
                selectedCategory = cat
                selectedTopics.removeAll()
                step = 2
            }
        } label: {
            HStack(spacing: Spacing.md) {
                ZStack {
                    RoundedRectangle(cornerRadius: Radius.sm)
                        .fill(cat.color.opacity(0.12))
                        .frame(width: 36, height: 36)
                    Image(systemName: cat.icon)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(cat.color)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(cat.name)
                        .font(.dianeBody)
                        .foregroundStyle(Color.dianeTextPrimary)
                        .lineLimit(1)
                    Text(cat.subtitle)
                        .font(.dianeBodySmall)
                        .foregroundStyle(Color.dianeTextSecondary)
                        .lineLimit(1)
                }
                Spacer()
                HStack(spacing: 4) {
                    Text("\(cat.topics.count)")
                        .font(.dianeCaption)
                        .foregroundStyle(cat.color)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(Color.dianeTextPlaceholder)
                }
            }
            .padding(.horizontal, Spacing.md)
            .frame(height: 56)
            .background(
                RoundedRectangle(cornerRadius: Radius.md)
                    .fill(Color.dianeSurface)
                    .overlay(RoundedRectangle(cornerRadius: Radius.md)
                        .strokeBorder(Color.dianeBorder, lineWidth: 1))
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Step 2 · Subcategory list
    private var step2: some View {
        VStack(spacing: 0) {
            if let cat = selectedCategory {
                // Back-to-categories breadcrumb
                Button {
                    withAnimation(Motion.smooth) { step = 1 }
                } label: {
                    HStack(spacing: Spacing.xs) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 11, weight: .semibold))
                        Text(cat.name)
                            .font(.dianeLabel)
                    }
                    .foregroundStyle(cat.color)
                }
                .buttonStyle(.plain)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Spacing.lg)
                .padding(.bottom, Spacing.sm)

                stepHeader(
                    icon: cat.icon,
                    iconColor: cat.color,
                    title: "Pick Your Topics",
                    subtitle: "Select all that apply — you can choose more than one"
                )
                .padding(.horizontal, Spacing.lg)
                .padding(.bottom, Spacing.lg)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: Spacing.sm) {
                        ForEach(cat.topics) { topic in
                            topicCard(topic, color: cat.color)
                        }
                    }
                    .padding(.horizontal, Spacing.lg)
                    .padding(.bottom, Spacing.lg)
                }
            }
        }
    }

    @ViewBuilder
    private func topicCard(_ topic: TopicItem, color: Color) -> some View {
        let isSelected = selectedTopics.contains(topic)
        Button {
            withAnimation(Motion.smooth) {
                if isSelected { selectedTopics.remove(topic) }
                else          { selectedTopics.insert(topic) }
            }
        } label: {
            HStack(spacing: Spacing.md) {
                ZStack {
                    RoundedRectangle(cornerRadius: Radius.xs)
                        .fill(isSelected ? color : color.opacity(0.10))
                        .frame(width: 36, height: 36)
                    Image(systemName: topic.icon)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(isSelected ? .white : color)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(topic.title)
                        .font(.dianeBody)
                        .foregroundStyle(Color.dianeTextPrimary)
                        .lineLimit(1)
                    Text(topic.subtitle)
                        .font(.dianeBodySmall)
                        .foregroundStyle(Color.dianeTextSecondary)
                        .lineLimit(1)
                }
                Spacer()
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 18))
                    .foregroundStyle(isSelected ? color : Color.dianeBorder)
                    .animation(Motion.smooth, value: isSelected)
            }
            .padding(.horizontal, Spacing.md)
            .frame(height: 56)
            .background(
                RoundedRectangle(cornerRadius: Radius.md)
                    .fill(isSelected ? color.opacity(0.06) : Color.dianeSurface)
                    .overlay(RoundedRectangle(cornerRadius: Radius.md)
                        .strokeBorder(isSelected ? color.opacity(0.5) : Color.dianeBorder,
                                      lineWidth: isSelected ? 1.5 : 1))
            )
        }
        .buttonStyle(.plain)
        .animation(Motion.smooth, value: isSelected)
    }

    // MARK: - Step 3 · Session mode
    private var step3: some View {
        VStack(spacing: Spacing.md) {
            stepHeader(
                icon: "rectangle.on.rectangle.angled",
                iconColor: Color(hex: "C0396B"),
                title: "Choose Session Mode",
                subtitle: "How would you like to connect with your therapist?"
            )

            VStack(spacing: Spacing.sm) {
                modeCard(.chat,  icon: "bubble.left.and.bubble.right.fill", title: "Chat Session",
                         subtitle: "Text-based therapy at your own pace, anytime",
                         color: Color(hex: "7B6CF0"))
                modeCard(.voice, icon: "mic.fill", title: "Voice Call",
                         subtitle: "Speak directly with your therapist over audio",
                         color: Color(hex: "3DAD78"))
                modeCard(.video, icon: "video.fill", title: "Video Session",
                         subtitle: "Face-to-face therapy for a more personal connection",
                         color: Color(hex: "3A7FC1"))
            }
            .padding(.horizontal, Spacing.lg)

            Spacer()
        }
    }

    @ViewBuilder
    private func modeCard(_ mode: SessionMode, icon: String, title: String, subtitle: String, color: Color) -> some View {
        let isSelected = sessionMode == mode
        Button { withAnimation(Motion.smooth) { sessionMode = mode } } label: {
            HStack(spacing: Spacing.md) {
                ZStack {
                    Circle()
                        .fill(isSelected ? color : color.opacity(0.10))
                        .frame(width: 36, height: 36)
                    Image(systemName: icon)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(isSelected ? .white : color)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.dianeBody)
                        .foregroundStyle(Color.dianeTextPrimary)
                        .lineLimit(1)
                    Text(subtitle)
                        .font(.dianeBodySmall)
                        .foregroundStyle(Color.dianeTextSecondary)
                        .lineLimit(1)
                }
                Spacer()
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 18))
                    .foregroundStyle(isSelected ? color : Color.dianeBorder)
            }
            .padding(.horizontal, Spacing.md)
            .frame(height: 56)
            .background(
                RoundedRectangle(cornerRadius: Radius.md)
                    .fill(isSelected ? color.opacity(0.06) : Color.dianeSurface)
                    .overlay(RoundedRectangle(cornerRadius: Radius.md)
                        .strokeBorder(isSelected ? color.opacity(0.5) : Color.dianeBorder,
                                      lineWidth: isSelected ? 1.5 : 1))
            )
        }
        .buttonStyle(.plain)
        .animation(Motion.smooth, value: isSelected)
    }

    // MARK: - Step 4 · Begin now vs schedule
    private var step4: some View {
        VStack(spacing: Spacing.lg) {
            stepHeader(
                icon: "clock.badge.questionmark",
                iconColor: Color(hex: "C98A1A"),
                title: "When Would You Like to Start?",
                subtitle: "Begin right now or schedule for a future time"
            )
            VStack(spacing: Spacing.sm) {
                scheduleChoiceCard(
                    choice: .now,
                    icon: "bolt.fill",
                    title: "Begin Now",
                    subtitle: "Jump straight into your session with Diane",
                    color: Color.dianePrimary
                )
                scheduleChoiceCard(
                    choice: .later,
                    icon: "calendar.badge.clock",
                    title: "Schedule for Later",
                    subtitle: "Pick a date and time that works best for you",
                    color: Color(hex: "C98A1A")
                )
            }
            .padding(.horizontal, Spacing.lg)
            Spacer()
        }
    }

    @ViewBuilder
    private func scheduleChoiceCard(choice: ScheduleChoice, icon: String, title: String, subtitle: String, color: Color) -> some View {
        let isSelected = scheduleChoice == choice
        Button { withAnimation(Motion.smooth) { scheduleChoice = choice } } label: {
            HStack(spacing: Spacing.md) {
                ZStack {
                    Circle()
                        .fill(isSelected ? color : color.opacity(0.10))
                        .frame(width: 40, height: 40)
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(isSelected ? .white : color)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.dianeSubhead)
                        .foregroundStyle(Color.dianeTextPrimary)
                    Text(subtitle)
                        .font(.dianeBodySmall)
                        .foregroundStyle(Color.dianeTextSecondary)
                }
                Spacer()
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 20))
                    .foregroundStyle(isSelected ? color : Color.dianeBorder)
            }
            .padding(Spacing.md)
            .background(
                RoundedRectangle(cornerRadius: Radius.lg)
                    .fill(isSelected ? color.opacity(0.06) : Color.dianeSurface)
                    .overlay(RoundedRectangle(cornerRadius: Radius.lg)
                        .strokeBorder(isSelected ? color.opacity(0.5) : Color.dianeBorder,
                                      lineWidth: isSelected ? 1.5 : 1))
            )
        }
        .buttonStyle(.plain)
        .animation(Motion.smooth, value: isSelected)
    }

    // MARK: - Step 5 · Date & time (schedule path only)
    private var step5: some View {
        VStack(spacing: Spacing.md) {
            stepHeader(
                icon: "calendar.badge.clock",
                iconColor: Color(hex: "C98A1A"),
                title: "Pick a Date & Time",
                subtitle: "Choose when you'd like your session to begin"
            )
            DatePicker(
                "",
                selection: $selectedDate,
                in: Date()...,
                displayedComponents: [.date, .hourAndMinute]
            )
            .datePickerStyle(.graphical)
            .tint(Color.dianePrimary)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, Spacing.sm)
            .background(
                RoundedRectangle(cornerRadius: Radius.lg)
                    .fill(Color.dianeSurface)
                    .overlay(RoundedRectangle(cornerRadius: Radius.lg)
                        .strokeBorder(Color.dianeBorder, lineWidth: 1))
            )
            .padding(.horizontal, Spacing.lg)
            if let error = vm.errorMessage {
                DianeErrorBanner(message: error)
                    .padding(.horizontal, Spacing.lg)
            }
            Spacer()
        }
    }

    // MARK: - Nav buttons
    private var navButtons: some View {
        HStack(spacing: Spacing.sm) {
            if step > 0 && step != 1 {
                Button {
                    withAnimation(Motion.smooth) {
                        step = step == 2 ? 1 : step - 1
                    }
                } label: {
                    HStack(spacing: Spacing.xs) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 11, weight: .semibold))
                        Text("Back")
                            .font(.dianeLabel)
                    }
                    .foregroundStyle(Color.dianeTextSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, Spacing.sm)
                    .background(
                        RoundedRectangle(cornerRadius: Radius.md)
                            .fill(Color.dianeSurface)
                            .overlay(RoundedRectangle(cornerRadius: Radius.md)
                                .strokeBorder(Color.dianeBorder, lineWidth: 1))
                    )
                }
                .buttonStyle(.plain)
                .transition(.move(edge: .leading).combined(with: .opacity))
            }

            if step < totalSteps - 1 {
                if step != 1 {
                    let canContinue = !(step == 2 && selectedTopics.isEmpty)
                    if step == 4 && scheduleChoice == .now {
                        Button {
                            Task { await createSession(scheduled: false) }
                        } label: {
                            ZStack {
                                if vm.isLoading {
                                    ProgressView().tint(.white)
                                } else {
                                    HStack(spacing: Spacing.xs) {
                                        Image(systemName: "bolt.fill")
                                            .font(.system(size: 11, weight: .bold))
                                        Text("Begin Now")
                                            .font(.dianeLabel)
                                    }
                                    .foregroundStyle(.white)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, Spacing.sm)
                            .background(LinearGradient.dianePrimary, in: RoundedRectangle(cornerRadius: Radius.md))
                            .shadow(color: Color.dianePrimary.opacity(0.30), radius: 8, y: 3)
                        }
                        .buttonStyle(.plain)
                        .disabled(vm.isLoading)
                    } else {
                        Button {
                            withAnimation(Motion.smooth) { step += 1 }
                        } label: {
                            HStack(spacing: Spacing.xs) {
                                Text(step == 4 ? "Pick a Date" : "Continue")
                                    .font(.dianeLabel)
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 11, weight: .semibold))
                            }
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, Spacing.sm)
                            .background(LinearGradient.dianePrimary, in: RoundedRectangle(cornerRadius: Radius.md))
                            .shadow(color: Color.dianePrimary.opacity(0.30), radius: 8, y: 3)
                        }
                        .buttonStyle(.plain)
                        .disabled(!canContinue)
                        .opacity(canContinue ? 1 : 0.5)
                    }
                }
            } else {
                Button {
                    Task { await createSession(scheduled: true) }
                } label: {
                    ZStack {
                        if vm.isLoading {
                            ProgressView().tint(.white)
                        } else {
                            HStack(spacing: Spacing.xs) {
                                Image(systemName: "calendar.badge.checkmark")
                                    .font(.system(size: 11, weight: .bold))
                                Text("Schedule Session")
                                    .font(.dianeLabel)
                            }
                            .foregroundStyle(.white)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, Spacing.sm)
                    .background(
                        LinearGradient(
                            colors: [Color(hex: "C98A1A"), Color(hex: "E0A830")],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        ),
                        in: RoundedRectangle(cornerRadius: Radius.md)
                    )
                    .shadow(color: Color(hex: "C98A1A").opacity(0.30), radius: 8, y: 3)
                }
                .buttonStyle(.plain)
                .disabled(vm.isLoading)
            }
        }
        .padding(.horizontal, Spacing.lg)
        .padding(.bottom, Spacing.lg)
        .animation(Motion.smooth, value: step)
    }

    // MARK: - Create session helper
    private func createSession(scheduled: Bool) async {
        let modeStr: String
        switch sessionMode {
        case .chat:  modeStr = "chat"
        case .voice: modeStr = "voice"
        case .video: modeStr = "video"
        }
        let modeTitle: String
        switch sessionMode {
        case .chat:  modeTitle = "Chat Session"
        case .voice: modeTitle = "Voice Call"
        case .video: modeTitle = "Video Session"
        }
        let topicTitles = selectedTopics.map(\.title)
        let topicList   = topicTitles.prefix(3).joined(separator: ", ")
        let title       = topicList.isEmpty ? modeTitle : "\(modeTitle) · \(topicList)"
        let iso8601     = ISO8601DateFormatter()
        if let session = await vm.createSession(
            title:       title,
            moodBefore:  nil,
            mode:        modeStr,
            expertType:  expertChoice == .diane ? "diane" : "manual",
            topics:      topicTitles.isEmpty ? nil : topicTitles,
            scheduledAt: scheduled ? iso8601.string(from: selectedDate) : nil
        ) {
            pendingSession = session
            dismiss()
        }
    }

    // MARK: - Shared step header
    @ViewBuilder
    private func stepHeader(icon: String, iconColor: Color, title: String, subtitle: String) -> some View {
        VStack(spacing: Spacing.sm) {
            ZStack {
                Circle()
                    .fill(iconColor.opacity(0.12))
                    .frame(width: 48, height: 48)
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(iconColor)
            }
            VStack(spacing: 3) {
                Text(title)
                    .font(.dianeSubhead)
                    .foregroundStyle(Color.dianeTextPrimary)
                    .multilineTextAlignment(.center)
                Text(subtitle)
                    .font(.dianeBodySmall)
                    .foregroundStyle(Color.dianeTextSecondary)
                    .multilineTextAlignment(.center)
            }
        }
    }
}


