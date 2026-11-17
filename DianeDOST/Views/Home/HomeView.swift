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

                        if sessionVM.isLoading {
                            UpcomingCarousel(isLoading: true, sessions: [], onJoin: { _ in })
                        } else if sessionVM.sessions.filter({ $0.status == .active }).isEmpty {
                            emptyUpcoming
                        } else {
                            UpcomingCarousel(
                                isLoading: false,
                                sessions: Array(sessionVM.sessions.filter { $0.status == .active }.prefix(5)),
                                onJoin: { activeSession = $0 }
                            )
                        }
                    }

                    // ── Highlights ─────────────────────────────────────
                    HighlightsSection()

                    // ── Quick Actions ──────────────────────────────────
                    ActionCardsSection()

                    // ── Mood Check-in ──────────────────────────────────
                    MoodCheckInSection()

                    // ── Healthy Habits ─────────────────────────────────
                    HealthyHabitsSection()

                    // ── Articles & Videos ──────────────────────────────
                    ArticlesVideosSection()

                    // ── Assessments ────────────────────────────────────
                    AssessmentsSection()

                    // ── Self Tests ─────────────────────────────────────
                    SelfTestsSection()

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

// MARK: - Upcoming Carousel

struct UpcomingCarousel: View {
    let isLoading: Bool
    let sessions: [Session]
    let onJoin: (Session) -> Void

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
                .frame(height: 260)
            } else {
                TabView(selection: $currentIndex) {
                    ForEach(Array(sessions.enumerated()), id: \.element.id) { idx, session in
                        UpcomingSessionCard(session: session) { onJoin(session) }
                            .padding(.horizontal, Spacing.lg)
                            .tag(idx)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .frame(height: 260)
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
                Image("logo-w")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 48, height: 48)
                    .clipShape(Circle())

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

// MARK: - Highlights

struct HighlightItem: Identifiable {
    let id = UUID()
    let badge: String
    let badgeColor: Color
    let cardBg: Color
    let title: String
    let date: String
}

private let sampleHighlights: [HighlightItem] = [
    .init(badge: "CHEERS MEN",  badgeColor: Color(hex: "7B6CF0"), cardBg: Color(hex: "EDE9FF"), title: "Weekly Reflection",   date: "Today · 5 min"),
    .init(badge: "MILESTONE",   badgeColor: Color(hex: "3DAD78"), cardBg: Color(hex: "E2F5EC"), title: "30-Day Streak!",       date: "Keep it up"),
    .init(badge: "TIP",         badgeColor: Color(hex: "C98A1A"), cardBg: Color(hex: "FEF9E2"), title: "Breathe & Reset",      date: "2 min exercise"),
    .init(badge: "NEW",         badgeColor: Color(hex: "3A7FC1"), cardBg: Color(hex: "E3F0FB"), title: "Mood Pattern Insight", date: "This week"),
]

struct HighlightsSection: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Text("Highlights")
                .font(.dianeSubhead)
                .foregroundStyle(Color.dianeTextPrimary)
                .padding(.horizontal, Spacing.lg)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Spacing.sm) {
                    ForEach(sampleHighlights) { item in
                        HighlightCard(item: item)
                    }
                }
                .padding(.horizontal, Spacing.lg)
            }
        }
    }
}

struct HighlightCard: View {
    let item: HighlightItem

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            // Badge
            Text(item.badge)
                .font(.system(size: 9, weight: .bold, design: .rounded))
                .tracking(1)
                .foregroundStyle(item.badgeColor)
                .padding(.horizontal, Spacing.sm)
                .padding(.vertical, 3)
                .background(item.badgeColor.opacity(0.15), in: Capsule())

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
                    Text(item.date)
                        .font(.dianeCaption)
                }
                .foregroundStyle(item.badgeColor.opacity(0.7))

                Spacer()

                Button {} label: {
                    Text("Start")
                        .font(.dianeLabel)
                        .foregroundStyle(.white)
                        .padding(.horizontal, Spacing.sm)
                        .padding(.vertical, 4)
                        .background(item.badgeColor, in: Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(Spacing.md)
        .frame(width: 160, height: 120)
        .background(item.cardBg, in: RoundedRectangle(cornerRadius: Radius.lg))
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

    private let moods: [(emoji: String, label: String, color: Color)] = [
        ("😄", "Great",   Color(hex: "3DAD78")),
        ("🙂", "Good",    Color(hex: "7B6CF0")),
        ("😐", "Okay",    Color(hex: "3A7FC1")),
        ("😔", "Low",     Color(hex: "C98A1A")),
        ("😢", "Sad",     Color(hex: "E5534B")),
        ("😤", "Stressed",Color(hex: "9B59B6")),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            VStack(alignment: .leading, spacing: 2) {
                Text("How are you feeling today?")
                    .font(.dianeSubhead)
                    .foregroundStyle(Color.dianeTextPrimary)
                Text("Tap to log your current mood")
                    .font(.dianeCaption)
                    .foregroundStyle(Color.dianeTextSecondary)
            }
            .padding(.horizontal, Spacing.lg)

            HStack(spacing: 0) {
                ForEach(moods, id: \.label) { mood in
                    let isSelected = selected == mood.label
                    Button { withAnimation(Motion.smooth) { selected = mood.label } } label: {
                        VStack(spacing: Spacing.xs) {
                            Text(mood.emoji)
                                .font(.system(size: 28))
                                .scaleEffect(isSelected ? 1.2 : 1.0)
                                .animation(Motion.bounce, value: isSelected)
                            Text(mood.label)
                                .font(.system(size: 10, weight: isSelected ? .bold : .medium, design: .rounded))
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
            .padding(.horizontal, Spacing.sm)
            .padding(.vertical, Spacing.xs)
            .background(
                RoundedRectangle(cornerRadius: Radius.lg)
                    .fill(Color.dianeSurface)
                    .overlay(RoundedRectangle(cornerRadius: Radius.lg).strokeBorder(Color.dianeBorder, lineWidth: 1))
            )
            .padding(.horizontal, Spacing.lg)
        }
    }
}

// MARK: - Healthy Habits

struct HabitCardItem: Identifiable {
    let id = UUID()
    let icon: String
    let iconBg: Color
    let iconFg: Color
    let title: String
    let subtitle: String
}

private let habitCards: [HabitCardItem] = [
    .init(icon: "bed.double.fill",           iconBg: Color(hex: "EDE9FF"), iconFg: Color(hex: "7B6CF0"), title: "Habit Tracker",         subtitle: "Build a consistent sleep routine for better mental health"),
    .init(icon: "brain.head.profile",        iconBg: Color(hex: "E2F5EC"), iconFg: Color(hex: "3DAD78"), title: "Mindful Mondays",       subtitle: "Daily guided breathing & meditation exercises"),
    .init(icon: "leaf.fill",                 iconBg: Color(hex: "FEF9E2"), iconFg: Color(hex: "C98A1A"), title: "Self Reflection",       subtitle: "Track meals and their impact on your mood"),
    .init(icon: "bolt.heart.fill",           iconBg: Color(hex: "E3F0FB"), iconFg: Color(hex: "3A7FC1"), title: "Morning Affirmations",  subtitle: "Set daily activity targets to boost your energy"),
    .init(icon: "pencil.and.list.clipboard", iconBg: Color(hex: "FDE8F0"), iconFg: Color(hex: "C0396B"), title: "Gratitude Journal",     subtitle: "Write 3 things you're grateful for every day"),
]

struct HealthyHabitsSection: View {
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

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Spacing.sm) {
                    ForEach(habitCards) { card in
                        HabitCard(item: card)
                    }
                }
                .padding(.horizontal, Spacing.lg)
            }
        }
    }
}

struct HabitCard: View {
    let item: HabitCardItem

    var body: some View {
        VStack(alignment: .center, spacing: Spacing.sm) {
            // Icon
            ZStack {
                RoundedRectangle(cornerRadius: Radius.md)
                    .fill(item.iconBg)
                    .frame(width: 52, height: 52)
                Image(systemName: item.icon)
                    .font(.system(size: 22, weight: .medium))
                    .foregroundStyle(item.iconFg)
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

            // Empty state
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

// MARK: - Assessments

struct AssessmentsSection: View {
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

            // Empty state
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

// MARK: - Self Tests Carousel

struct SelfTestItem: Identifiable {
    let id = UUID()
    let icon: String
    let iconBg: Color
    let iconFg: Color
    let gradientColors: [Color]
    let title: String
    let subtitle: String
    let duration: String
}

private let selfTests: [SelfTestItem] = [
    .init(
        icon: "sun.max.fill",
        iconBg: .white.opacity(0.25), iconFg: .white,
        gradientColors: [Color(hex: "7B6CF0"), Color(hex: "5548C8")],
        title: "Attitude Towards Life",
        subtitle: "Discover how your mindset shapes your daily experiences and resilience",
        duration: "5 min · 12 questions"
    ),
    .init(
        icon: "heart.text.square.fill",
        iconBg: .white.opacity(0.25), iconFg: .white,
        gradientColors: [Color(hex: "C0396B"), Color(hex: "8B1A4A")],
        title: "Emotional Intelligence",
        subtitle: "Measure your ability to understand and manage emotions effectively",
        duration: "7 min · 16 questions"
    ),
    .init(
        icon: "brain",
        iconBg: .white.opacity(0.25), iconFg: .white,
        gradientColors: [Color(hex: "3DAD78"), Color(hex: "1E7A52")],
        title: "Stress & Anxiety Level",
        subtitle: "Assess your current stress patterns and identify key triggers",
        duration: "4 min · 10 questions"
    ),
    .init(
        icon: "person.fill.checkmark",
        iconBg: .white.opacity(0.25), iconFg: .white,
        gradientColors: [Color(hex: "3A7FC1"), Color(hex: "1A5A9A")],
        title: "Self-Esteem Check",
        subtitle: "Understand your self-worth and confidence across life areas",
        duration: "6 min · 14 questions"
    ),
    .init(
        icon: "moon.zzz.fill",
        iconBg: .white.opacity(0.25), iconFg: .white,
        gradientColors: [Color(hex: "9B59B6"), Color(hex: "6C3483")],
        title: "Sleep Quality Index",
        subtitle: "Evaluate your sleep habits and their effect on mental health",
        duration: "3 min · 8 questions"
    ),
]

struct SelfTestsSection: View {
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
                    ForEach(0..<selfTests.count, id: \.self) { i in
                        Capsule()
                            .fill(i == currentIndex ? Color.dianePrimary : Color.dianeBorder)
                            .frame(width: i == currentIndex ? 16 : 5, height: 5)
                            .animation(Motion.smooth, value: currentIndex)
                    }
                }
            }
            .padding(.horizontal, Spacing.lg)

            TabView(selection: $currentIndex) {
                ForEach(Array(selfTests.enumerated()), id: \.element.id) { idx, test in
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

struct SelfTestCard: View {
    let item: SelfTestItem

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            // Gradient background
            LinearGradient(
                colors: item.gradientColors,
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
                            .fill(item.iconBg)
                            .frame(width: 44, height: 44)
                        Image(systemName: item.icon)
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundStyle(item.iconFg)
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
                    .foregroundStyle(item.gradientColors[0])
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
