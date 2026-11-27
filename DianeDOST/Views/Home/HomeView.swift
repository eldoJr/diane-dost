import SwiftUI

// MARK: - Shimmer modifier

struct ShimmerModifier: ViewModifier {
    @State private var phase: CGFloat = -1
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .overlay(
                GeometryReader { geo in
                    if !reduceMotion {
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
                }
                .allowsHitTesting(false)
            )
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(.linear(duration: 1.4).repeatForever(autoreverses: false)) {
                    phase = 1
                }
            }
    }
}

extension View {
    func shimmer() -> some View { modifier(ShimmerModifier()) }
}

// MARK: - Shared section pieces

/// Section title with optional subtitle and a trailing text action.
private struct HomeSectionHeader: View {
    let title: String
    var subtitle: String? = nil
    var accessory: String? = nil

    var body: some View {
        HStack(alignment: .lastTextBaseline) {
            VStack(alignment: .leading, spacing: Spacing.xs / 2) {
                Text(title)
                    .font(.dianeSubhead)
                    .foregroundStyle(Color.dianeTextPrimary)
                    .accessibilityAddTraits(.isHeader)
                if let subtitle {
                    Text(subtitle)
                        .font(.dianeBodySmall)
                        .foregroundStyle(Color.dianeTextSecondary)
                }
            }
            Spacer(minLength: Spacing.sm)
            if let accessory {
                Text(accessory)
                    .font(.dianeLabel)
                    .foregroundStyle(Color.dianePrimary)
            }
        }
        .padding(.horizontal, Layout.screenMargin)
    }
}

/// Small uppercase tag used on cards.
private struct HomeTag: View {
    let text: String
    let color: Color

    var body: some View {
        Text(text)
            .font(.dianeCaption.weight(.bold))
            .tracking(1)
            .foregroundStyle(color)
            .padding(.horizontal, Spacing.sm)
            .padding(.vertical, Spacing.xs / 2 + 1)
            .background(color.opacity(0.14), in: Capsule())
    }
}

/// Outlined capsule button used for secondary calls to action.
private struct HomeOutlineButton: View {
    let title: String
    var icon: String? = "arrow.right"
    let color: Color
    var action: () -> Void = {}

    var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.xs) {
                Text(title).font(.dianeLabel)
                if let icon {
                    Image(systemName: icon)
                        .font(.dianeCaption.weight(.semibold))
                        .accessibilityHidden(true)
                }
            }
            .foregroundStyle(color)
            .padding(.horizontal, Spacing.lg)
            .frame(minHeight: Layout.minTapTarget)
            .background(Capsule().strokeBorder(color.opacity(0.45), lineWidth: 1))
            .contentShape(Capsule())
        }
        .buttonStyle(DianePressStyle())
    }
}

/// Centered empty state card.
private struct HomeEmptyState: View {
    let icon: String
    let tint: Color
    let title: String
    let message: String
    var cta: String? = nil

    var body: some View {
        VStack(spacing: Spacing.md) {
            Image(systemName: icon)
                .font(.dianeHeadline)
                .foregroundStyle(tint)
                .frame(width: 64, height: 64)
                .background(tint.opacity(0.14), in: Circle())
                .accessibilityHidden(true)
            VStack(spacing: Spacing.xs) {
                Text(title)
                    .font(.dianeSubhead)
                    .foregroundStyle(Color.dianeTextPrimary)
                Text(message)
                    .font(.dianeBodySmall)
                    .foregroundStyle(Color.dianeTextSecondary)
                    .multilineTextAlignment(.center)
            }
            if let cta {
                HomeOutlineButton(title: cta, color: tint)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Spacing.xl)
        .padding(.horizontal, Spacing.lg)
        .dianeCardStyle()
        .padding(.horizontal, Layout.screenMargin)
    }
}

/// Shown when a section's request failed (offline, server down, ...).
private struct HomeErrorState: View {
    let what: String          // e.g. "highlights"
    let onRetry: () -> Void

    var body: some View {
        VStack(spacing: Spacing.md) {
            Image(systemName: "wifi.exclamationmark")
                .font(.dianeHeadline)
                .foregroundStyle(Color.dianeWarning)
                .frame(width: 64, height: 64)
                .background(Color.dianeWarning.opacity(0.14), in: Circle())
                .accessibilityHidden(true)
            VStack(spacing: Spacing.xs) {
                Text("Can't load \(what)")
                    .font(.dianeSubhead)
                    .foregroundStyle(Color.dianeTextPrimary)
                Text("We couldn't reach the server. Check your connection and try again.")
                    .font(.dianeBodySmall)
                    .foregroundStyle(Color.dianeTextSecondary)
                    .multilineTextAlignment(.center)
            }
            HomeOutlineButton(title: "Try again", icon: "arrow.clockwise", color: Color.dianePrimary, action: onRetry)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Spacing.xl)
        .padding(.horizontal, Spacing.lg)
        .dianeCardStyle()
        .padding(.horizontal, Layout.screenMargin)
        .accessibilityElement(children: .contain)
    }
}

/// Placeholder cards for a horizontally scrolling section while it loads.
private struct HomeSkeletonRow: View {
    var width: CGFloat = 176
    var height: CGFloat = 140
    var count: Int = 3

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Spacing.sm) {
                ForEach(0..<count, id: \.self) { _ in
                    VStack(alignment: .leading, spacing: Spacing.sm) {
                        Capsule().fill(Color.dianeBorder).frame(width: 64, height: 16)
                        RoundedRectangle.diane(Radius.xs).fill(Color.dianeBorder).frame(height: 14)
                        RoundedRectangle.diane(Radius.xs).fill(Color.dianeBorderSubtle).frame(width: width * 0.6, height: 12)
                        Spacer(minLength: 0)
                    }
                    .padding(Spacing.md)
                    .frame(width: width, height: height, alignment: .topLeading)
                    .dianeCardStyle()
                    .shimmer()
                }
            }
            .padding(.horizontal, Layout.screenMargin)
            .padding(.vertical, Spacing.sm)
        }
        .scrollDisabled(true)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Loading")
    }
}

// MARK: - Skeleton Card

struct UpcomingSessionSkeleton: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            HStack {
                RoundedRectangle.diane(Radius.md).fill(Color.dianeBorder).frame(width: 52, height: 52)
                Spacer()
                Capsule().fill(Color.dianeBorder).frame(width: 96, height: 22)
            }
            Rectangle().fill(Color.dianeBorderSubtle).frame(height: 1)
            HStack(spacing: Spacing.md) {
                Circle().fill(Color.dianeBorder).frame(width: 40, height: 40)
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    RoundedRectangle.diane(Radius.xs).fill(Color.dianeBorder).frame(width: 120, height: 14)
                    RoundedRectangle.diane(Radius.xs).fill(Color.dianeBorderSubtle).frame(width: 90, height: 11)
                }
            }
            HStack(spacing: Spacing.sm) {
                ForEach(0..<3, id: \.self) { _ in
                    RoundedRectangle.diane(Radius.sm).fill(Color.dianeBorder).frame(height: 34).frame(maxWidth: .infinity)
                }
            }
        }
        .padding(Spacing.lg)
        .dianeCardStyle()
        .shimmer()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Loading upcoming sessions")
    }
}

// MARK: - Main tabs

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
            .tint(Color.dianePrimary)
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
struct ReminderSessionLoader: View {
    let sessionId: String
    @State private var session: Session?
    @State private var failed = false

    var body: some View {
        Group {
            if let session {
                ChatView(session: session)
            } else if failed {
                Text("Session not found")
                    .font(.dianeBody)
                    .foregroundStyle(Color.dianeTextSecondary)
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
                    VStack(alignment: .leading, spacing: Spacing.xs) {
                        Text(greetingLine)
                            .font(.dianeLabel)
                            .foregroundStyle(Color.dianeTextSecondary)
                            .textCase(.uppercase)
                            .tracking(1.2)
                        Text("\(auth.currentUser?.name ?? "there") \(greetingEmoji)")
                            .font(.dianeTitle)
                            .foregroundStyle(Color.dianeTextPrimary)
                            .lineLimit(2)
                            .minimumScaleFactor(0.8)
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.horizontal, Layout.screenMargin)
                    .padding(.top, Spacing.md)

                    // ── Talk to Diane CTA ──────────────────────────────
                    Button { showNewSession = true } label: {
                        HStack(spacing: Spacing.md) {
                            VStack(alignment: .leading, spacing: Spacing.xs) {
                                Text("Talk to Diane")
                                    .font(.dianeHeadline)
                                    .foregroundStyle(Color.dianeOnPrimary)
                                Text("Start a new therapy session")
                                    .font(.dianeBodySmall)
                                    .foregroundStyle(Color.dianeOnPrimary.opacity(0.92))
                            }
                            Spacer(minLength: Spacing.sm)
                            Image(systemName: "arrow.right.circle.fill")
                                .font(.dianeDisplay)
                                .foregroundStyle(Color.dianeOnPrimary.opacity(0.9))
                                .accessibilityHidden(true)
                        }
                        .padding(Spacing.lg)
                        .frame(maxWidth: .infinity)
                        .background(LinearGradient.dianePrimary,
                                    in: RoundedRectangle.diane(Radius.lg))
                        .dianeElevation(Elevation.action)
                        .contentShape(RoundedRectangle.diane(Radius.lg))
                    }
                    .buttonStyle(DianePressStyle())
                    .padding(.horizontal, Layout.screenMargin)
                    .accessibilityHint("Opens the new session wizard")

                    // ── Upcoming Sessions ──────────────────────────────
                    VStack(alignment: .leading, spacing: Spacing.md) {
                        HomeSectionHeader(title: "My Upcoming Sessions")

                        if sessionVM.isLoading || !sessionVM.hasLoaded {
                            UpcomingCarousel(isLoading: true, sessions: [], onJoin: { _ in })
                        } else if sessionVM.fetchFailed && sessionVM.sessions.isEmpty {
                            HomeErrorState(what: "your sessions") { retryUpcoming() }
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

                    HighlightsSection(items: homeVM.highlights, status: homeVM.status(for: .highlights), onRetry: retryHome)
                    ActionCardsSection()
                    MoodCheckInSection()
                    HealthyHabitsSection(items: homeVM.habits, status: homeVM.status(for: .habits), onRetry: retryHome)
                    ArticlesVideosSection(items: homeVM.content, status: homeVM.status(for: .content), onRetry: retryHome)
                    AssessmentsSection(items: homeVM.assessments, status: homeVM.status(for: .assessments), onRetry: retryHome)
                    SelfTestsSection(items: homeVM.selfTests, status: homeVM.status(for: .selfTests), onRetry: retryHome)

                    Spacer().frame(height: Spacing.xxl)
                }
                .frame(maxWidth: 720)
                .frame(maxWidth: .infinity)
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

    private func retryUpcoming() {
        Task { await sessionVM.fetchSessions(status: "scheduled") }
    }

    private func retryHome() {
        Task {
            await sessionVM.fetchSessions(status: "scheduled")
            await homeVM.fetchAll()
        }
    }

    private var emptyUpcoming: some View {
        HStack(spacing: Spacing.md) {
            Image(systemName: "calendar.badge.clock")
                .font(.dianeHeadline)
                .foregroundStyle(Color.dianeTextSecondary)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text("No upcoming sessions")
                    .font(.dianeSubhead)
                    .foregroundStyle(Color.dianeTextPrimary)
                Text("Tap 'Talk to Diane' to schedule one")
                    .font(.dianeBodySmall)
                    .foregroundStyle(Color.dianeTextSecondary)
            }
            Spacer(minLength: 0)
        }
        .padding(Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .dianeCardStyle()
        .padding(.horizontal, Layout.screenMargin)
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Upcoming Carousel

struct UpcomingCarousel: View {
    let isLoading: Bool
    let sessions: [Session]
    let onJoin: (Session) -> Void
    var sessionVM: SessionViewModel? = nil

    @State private var currentIndex = 0
    @ScaledMetric(relativeTo: .body) private var pageHeight: CGFloat = 270

    private let skeletonCount = 2

    var body: some View {
        VStack(spacing: Spacing.sm) {
            if isLoading {
                TabView {
                    ForEach(0..<skeletonCount, id: \.self) { _ in
                        UpcomingSessionSkeleton()
                            .padding(.horizontal, Layout.screenMargin)
                            .padding(.vertical, Spacing.sm)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .frame(height: pageHeight)
            } else {
                TabView(selection: $currentIndex) {
                    ForEach(Array(sessions.enumerated()), id: \.element.id) { idx, session in
                        UpcomingSessionCard(session: session, onJoin: { onJoin(session) }, sessionVM: sessionVM)
                            .padding(.horizontal, Layout.screenMargin)
                            .padding(.vertical, Spacing.sm)
                            .tag(idx)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .frame(height: pageHeight)
                .dianeAnimation(Motion.smooth, value: currentIndex)

                if sessions.count > 1 {
                    HStack(spacing: Spacing.xs + 2) {
                        ForEach(0..<sessions.count, id: \.self) { i in
                            Capsule()
                                .fill(i == currentIndex ? Color.dianePrimary : Color.dianeBorder)
                                .frame(width: i == currentIndex ? 18 : 6, height: 6)
                        }
                    }
                    .dianeAnimation(Motion.smooth, value: currentIndex)
                    .accessibilityHidden(true)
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

    private var whenLabel: String {
        let weekday = session.startedAt.formatted(.dateTime.weekday(.wide))
        let time = session.startedAt.formatted(date: .omitted, time: .shortened)
        return "\(weekday) · \(time)"
    }

    var body: some View {
        VStack(spacing: 0) {

            // ── Header ────────────────────────────────────────────────
            HStack(alignment: .center, spacing: Spacing.md) {
                // Date badge
                VStack(spacing: 0) {
                    Text(session.startedAt.formatted(.dateTime.month(.abbreviated)).uppercased())
                        .font(.dianeCaption.weight(.bold))
                        .foregroundStyle(Color.dianeOnPrimary.opacity(0.92))
                        .tracking(1)
                    Text(session.startedAt.formatted(.dateTime.day()))
                        .font(.dianeHeadline)
                        .foregroundStyle(Color.dianeOnPrimary)
                }
                .frame(minWidth: 56, minHeight: 56)
                .background(LinearGradient.dianePrimary,
                            in: RoundedRectangle.diane(Radius.md))
                .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: Spacing.xs / 2) {
                    Text(session.title ?? "Diane AI Session")
                        .font(.dianeSubhead)
                        .foregroundStyle(Color.dianeTextPrimary)
                        .lineLimit(2)
                    Label(whenLabel, systemImage: "clock")
                        .font(.dianeCaption)
                        .foregroundStyle(Color.dianeTextSecondary)
                        .lineLimit(1)
                }

                Spacer(minLength: Spacing.sm)

                HStack(spacing: Spacing.xs) {
                    Circle()
                        .fill(Color.dianeSuccess)
                        .frame(width: 6, height: 6)
                    Text("Upcoming")
                        .font(.dianeCaption)
                        .foregroundStyle(Color.dianeSuccess)
                }
                .padding(.horizontal, Spacing.sm)
                .padding(.vertical, Spacing.xs)
                .background(Color.dianeSuccess.opacity(0.12), in: Capsule())
            }
            .padding(.horizontal, Spacing.lg)
            .padding(.top, Spacing.lg)
            .padding(.bottom, Spacing.md)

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
                    .overlay(Circle().strokeBorder(Color.dianeBorderSubtle, lineWidth: 1))
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: Spacing.xs / 2) {
                    Text("Diane AI")
                        .font(.dianeLabel)
                        .foregroundStyle(Color.dianeTextPrimary)
                    Text("AI Therapy Session")
                        .font(.dianeCaption)
                        .foregroundStyle(Color.dianeTextSecondary)
                }

                Spacer(minLength: Spacing.sm)

                Button(action: onJoin) {
                    Label("Join", systemImage: "video.fill")
                        .font(.dianeLabel)
                        .foregroundStyle(Color.dianeOnPrimary)
                        .padding(.horizontal, Spacing.lg)
                        .frame(minHeight: Layout.minTapTarget)
                        .background(LinearGradient.dianePrimary, in: Capsule())
                        .contentShape(Capsule())
                }
                .buttonStyle(DianePressStyle())
                .accessibilityLabel("Join session")
            }
            .padding(.horizontal, Spacing.lg)
            .padding(.vertical, Spacing.sm)

            // ── Secondary actions ─────────────────────────────────────
            HStack(spacing: Spacing.sm) {
                chip("Reschedule", icon: "clock.arrow.2.circlepath", tint: Color.dianeTextSecondary) {
                    showRescheduleSheet = true
                }
                chip("Message", icon: "bubble.left.fill", tint: Color.dianeTextSecondary) {}

                Spacer(minLength: 0)

                Button { showCancelConfirm = true } label: {
                    Label("Cancel", systemImage: "xmark.circle")
                        .font(.dianeCaption)
                        .foregroundStyle(Color.dianeError)
                        .frame(minHeight: Layout.minTapTarget)
                        .padding(.horizontal, Spacing.xs)
                        .contentShape(Rectangle())
                }
                .buttonStyle(DianePressStyle(pressedScale: 1))
            }
            .padding(.horizontal, Spacing.lg)
            .padding(.bottom, Spacing.xs)
        }
        .dianeCardStyle()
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
                        DatePicker("New date and time", selection: $newDate, in: Date()..., displayedComponents: [.date, .hourAndMinute])
                            .labelsHidden()
                            .datePickerStyle(.graphical)
                            .tint(Color.dianePrimary)
                            .padding(.horizontal, Spacing.sm)
                            .dianeCardStyle(elevation: Elevation.low)
                            .padding(.horizontal, Layout.screenMargin)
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
            .presentationDetents([.medium, .large])
            .presentationCornerRadius(Radius.xl)
        }
    }

    private func chip(_ label: String, icon: String, tint: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(label, systemImage: icon)
                .font(.dianeCaption)
                .foregroundStyle(tint)
                .padding(.horizontal, Spacing.sm)
                .frame(minHeight: 32)
                .background(
                    Capsule().strokeBorder(Color.dianeBorder, lineWidth: 1)
                )
                .frame(minHeight: Layout.minTapTarget)
                .contentShape(Rectangle())
        }
        .buttonStyle(DianePressStyle())
    }
}

// MARK: - Highlights

struct HighlightsSection: View {
    let items: [HomeHighlight]
    var status: HomeLoadStatus = .loaded
    var onRetry: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            HomeSectionHeader(title: "Highlights")

            switch status {
            case .loading:
                HomeSkeletonRow(width: 176, height: 140)
            case .failed where items.isEmpty:
                HomeErrorState(what: "highlights", onRetry: onRetry)
            default:
                if items.isEmpty {
                    HomeEmptyState(
                        icon: "sparkles",
                        tint: Color.dianePrimary,
                        title: "No highlights right now",
                        message: "Events, offers and new features will show up here."
                    )
                } else {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: Spacing.sm) {
                            ForEach(items) { item in HighlightCard(item: item) }
                        }
                        .padding(.horizontal, Layout.screenMargin)
                    }
                }
            }
        }
    }
}

struct HighlightCard: View {
    let item: HomeHighlight
    @ScaledMetric(relativeTo: .body) private var cardWidth: CGFloat = 176
    @ScaledMetric(relativeTo: .body) private var cardHeight: CGFloat = 140

    // The card background comes from the API and is a light tint in both
    // appearances, so text on it stays dark.
    private let ink = Color(hex: "1A1A2E")

    var body: some View {
        let badgeColor = Color(hex: item.badgeColor)
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text(item.badge)
                .font(.dianeCaption.weight(.bold))
                .tracking(1)
                .foregroundStyle(badgeColor)
                .padding(.horizontal, Spacing.sm)
                .padding(.vertical, Spacing.xs / 2 + 1)
                .background(badgeColor.opacity(0.15), in: Capsule())

            Text(item.title)
                .font(.dianeSubhead)
                .foregroundStyle(ink)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 0)

            HStack {
                Label(item.dateLabel, systemImage: "clock")
                    .font(.dianeCaption)
                    .foregroundStyle(ink.opacity(0.7))
                    .lineLimit(1)

                Spacer(minLength: Spacing.xs)

                Button {} label: {
                    Text("Start")
                        .font(.dianeLabel)
                        .foregroundStyle(.white)
                        .padding(.horizontal, Spacing.md)
                        .frame(minHeight: 28)
                        .background(badgeColor, in: Capsule())
                        .frame(minHeight: Layout.minTapTarget)
                        .contentShape(Rectangle())
                }
                .buttonStyle(DianePressStyle())
            }
        }
        .padding(Spacing.md)
        .frame(width: cardWidth, height: cardHeight)
        .background(Color(hex: item.cardBg), in: RoundedRectangle.diane(Radius.lg))
        .accessibilityElement(children: .contain)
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
        tagColor: Color.dianeSuccess,
        title: "Visit a Mental Health\nClinic Near You",
        subtitle: "Find certified clinics in your area",
        buttonLabel: "Find Clinic"
    ),
    .init(
        image: "ic-chat",
        tag: "INSTANT",
        tagColor: Color.dianePrimary,
        title: "Connect with a\nPsychologist Now",
        subtitle: "Talk to a licensed agent instantly",
        buttonLabel: "Connect"
    ),
    .init(
        image: "ic-book",
        tag: "RESOURCES",
        tagColor: Color.dianeWarning,
        title: "Browse Therapy\nReading Materials",
        subtitle: "Curated books & articles for you",
        buttonLabel: "Explore"
    ),
    .init(
        image: "ic-journal",
        tag: "DAILY",
        tagColor: Color.dianePurple,
        title: "Write in Your\nWellness Journal",
        subtitle: "Track thoughts & reflect on progress",
        buttonLabel: "Open Journal"
    ),
]

struct ActionCardsSection: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            HomeSectionHeader(title: "Quick Actions")

            VStack(spacing: Spacing.sm) {
                ForEach(actionCards) { item in
                    ActionCard(item: item)
                        .padding(.horizontal, Layout.screenMargin)
                }
            }
        }
    }
}

struct ActionCard: View {
    let item: ActionCardItem

    var body: some View {
        HStack(spacing: 0) {

            // Illustration panel
            Image(item.image)
                .resizable()
                .scaledToFit()
                .padding(Spacing.sm)
                .frame(width: 96)
                .frame(maxHeight: .infinity)
                .background(item.tagColor.opacity(0.10))
                .accessibilityHidden(true)

            Rectangle()
                .fill(Color.dianeBorderSubtle)
                .frame(width: 1)

            // Content
            VStack(alignment: .leading, spacing: Spacing.sm) {
                HomeTag(text: item.tag, color: item.tagColor)

                Text(item.title)
                    .font(.dianeSubhead)
                    .foregroundStyle(Color.dianeTextPrimary)
                    .fixedSize(horizontal: false, vertical: true)

                Text(item.subtitle)
                    .font(.dianeCaption)
                    .foregroundStyle(Color.dianeTextSecondary)
                    .fixedSize(horizontal: false, vertical: true)

                HomeOutlineButton(title: item.buttonLabel, color: item.tagColor)
            }
            .padding(Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(minHeight: 150)
        .dianeClip(Radius.lg)
        .dianeCardStyle()
    }
}

// MARK: - Mood Check-in

struct MoodCheckInSection: View {
    @State private var selected: String? = nil
    @State private var showLogSheet = false
    @StateObject private var moodVM = MoodViewModel()
    @ScaledMetric(relativeTo: .title) private var emojiSize: CGFloat = 30

    private let moods: [(emoji: String, label: String, color: Color, score: Int)] = [
        ("😄", "Great",    .dianeSuccess, 9),
        ("🙂", "Good",     .dianePrimary, 7),
        ("😐", "Okay",     .dianeInfo,    5),
        ("😔", "Low",      .dianeWarning, 3),
        ("😢", "Sad",      .dianeError,   2),
        ("😤", "Stressed", .dianePurple,  4),
    ]

    private let columns = Array(repeating: GridItem(.flexible(), spacing: Spacing.sm), count: 3)

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: Spacing.xs / 2) {
                    Text("How are you feeling today?")
                        .font(.dianeSubhead)
                        .foregroundStyle(Color.dianeTextPrimary)
                        .accessibilityAddTraits(.isHeader)
                    Text("Tap to log your current mood")
                        .font(.dianeBodySmall)
                        .foregroundStyle(Color.dianeTextSecondary)
                }
                Spacer(minLength: Spacing.sm)
                if selected != nil {
                    Button { showLogSheet = true } label: {
                        Label("Log it", systemImage: "arrow.right")
                            .labelStyle(TrailingIconLabelStyle())
                            .font(.dianeLabel)
                            .foregroundStyle(Color.dianePrimary)
                            .frame(minHeight: Layout.minTapTarget)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(DianePressStyle(pressedScale: 1))
                    .transition(.opacity.combined(with: .move(edge: .trailing)))
                }
            }
            .padding(.horizontal, Layout.screenMargin)
            .dianeAnimation(Motion.smooth, value: selected)

            LazyVGrid(columns: columns, spacing: Spacing.sm) {
                ForEach(moods, id: \.label) { mood in
                    let isSelected = selected == mood.label
                    Button {
                        withAnimation(Motion.bounce) { selected = mood.label }
                    } label: {
                        VStack(spacing: Spacing.xs) {
                            Text(mood.emoji)
                                .font(.system(size: emojiSize))
                                .scaleEffect(isSelected ? 1.15 : 1.0)
                                .accessibilityHidden(true)
                            Text(mood.label)
                                .font(.dianeLabel)
                                .foregroundStyle(isSelected ? mood.color : Color.dianeTextSecondary)
                        }
                        .frame(maxWidth: .infinity, minHeight: 72)
                        .background(
                            RoundedRectangle.diane(Radius.md)
                                .fill(isSelected ? mood.color.opacity(0.14) : Color.dianeSurface)
                        )
                        .overlay(
                            RoundedRectangle.diane(Radius.md)
                                .strokeBorder(isSelected ? mood.color : Color.dianeBorderSubtle,
                                              lineWidth: isSelected ? 2 : 1)
                        )
                        .contentShape(RoundedRectangle.diane(Radius.md))
                    }
                    .buttonStyle(DianePressStyle())
                    .accessibilityLabel(mood.label)
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
            .dianeAnimation(Motion.bounce, value: selected)
            .padding(.horizontal, Layout.screenMargin)
        }
        .sheet(isPresented: $showLogSheet) {
            LogMoodSheet(vm: moodVM, initialScore: moods.first(where: { $0.label == selected })?.score ?? 5)
        }
    }
}

/// Label with the icon after the title.
private struct TrailingIconLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: Spacing.xs) {
            configuration.title
            configuration.icon
        }
    }
}

// MARK: - Healthy Habits

struct HealthyHabitsSection: View {
    let items: [HomeHabit]
    var status: HomeLoadStatus = .loaded
    var onRetry: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            HStack(alignment: .lastTextBaseline) {
                VStack(alignment: .leading, spacing: Spacing.xs / 2) {
                    Text("Subscribe & Build")
                        .font(.dianeBodySmall)
                        .foregroundStyle(Color.dianeTextSecondary)
                    Text("Healthy Habits")
                        .font(.dianeHeadline)
                        .foregroundStyle(Color.dianePrimary)
                        .accessibilityAddTraits(.isHeader)
                }
                Spacer(minLength: Spacing.sm)
                Text("See all")
                    .font(.dianeLabel)
                    .foregroundStyle(Color.dianePrimary)
            }
            .padding(.horizontal, Layout.screenMargin)

            switch status {
            case .loading:
                HomeSkeletonRow(width: 176, height: 210)
            case .failed where items.isEmpty:
                HomeErrorState(what: "habits", onRetry: onRetry)
            default:
                if items.isEmpty {
                    HomeEmptyState(
                        icon: "figure.mind.and.body",
                        tint: Color.dianeSuccess,
                        title: "No habits to build yet",
                        message: "Daily routines for sleep, focus and calm will appear here."
                    )
                } else {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: Spacing.sm) {
                            ForEach(items) { card in HabitCard(item: card) }
                        }
                        .padding(.horizontal, Layout.screenMargin)
                        .padding(.vertical, Spacing.sm)
                    }
                }
            }
        }
    }
}

struct HabitCard: View {
    let item: HomeHabit
    @ScaledMetric(relativeTo: .body) private var cardWidth: CGFloat = 176

    var body: some View {
        VStack(alignment: .center, spacing: Spacing.sm) {
            Image(systemName: item.icon)
                .font(.dianeHeadline.weight(.medium))
                .foregroundStyle(Color(hex: item.iconFg))
                .frame(width: 52, height: 52)
                .background(Color(hex: item.iconBg), in: RoundedRectangle.diane(Radius.md))
                .accessibilityHidden(true)

            Text(item.title)
                .font(.dianeLabel)
                .foregroundStyle(Color.dianeTextPrimary)
                .multilineTextAlignment(.center)
                .lineLimit(2)

            Text(item.subtitle)
                .font(.dianeCaption)
                .foregroundStyle(Color.dianeTextSecondary)
                .multilineTextAlignment(.center)
                .lineLimit(3)
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 0)

            Button {} label: {
                Text("Subscribe")
                    .font(.dianeLabel)
                    .foregroundStyle(Color.dianeOnPrimary)
                    .frame(maxWidth: .infinity, minHeight: Layout.minTapTarget)
                    .background(LinearGradient.dianePrimary, in: RoundedRectangle.diane(Radius.md))
                    .contentShape(RoundedRectangle.diane(Radius.md))
            }
            .buttonStyle(DianePressStyle())
        }
        .padding(Spacing.md)
        .frame(width: cardWidth)
        .dianeCardStyle()
    }
}

// MARK: - Articles & Videos

struct ArticlesVideosSection: View {
    let items: [HomeContent]
    var status: HomeLoadStatus = .loaded
    var onRetry: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            HomeSectionHeader(title: "Articles & Videos",
                              subtitle: "For Self-Improvement",
                              accessory: "Browse")

            if status == .loading {
                HomeSkeletonRow(width: 232, height: 210)
            } else if status == .failed && items.isEmpty {
                HomeErrorState(what: "articles and videos", onRetry: onRetry)
            } else if items.isEmpty {
                HomeEmptyState(
                    icon: "play.rectangle.on.rectangle",
                    tint: Color.dianePrimary,
                    title: "No content yet",
                    message: "Articles and videos curated for your wellness journey will appear here",
                    cta: "Explore Library"
                )
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: Spacing.sm) {
                        ForEach(items) { item in ContentCard(item: item) }
                    }
                    .padding(.horizontal, Layout.screenMargin)
                    .padding(.vertical, Spacing.sm)
                }
            }
        }
    }
}

/// Article or video from `/home/content`. Opens its URL when one is provided.
struct ContentCard: View {
    let item: HomeContent
    @ScaledMetric(relativeTo: .body) private var cardWidth: CGFloat = 232

    var body: some View {
        if let urlString = item.url, let url = URL(string: urlString) {
            Link(destination: url) { card }
                .buttonStyle(DianePressStyle())
        } else {
            card
        }
    }

    private var card: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            thumbnail
                .frame(height: 112)
                .frame(maxWidth: .infinity)
                .dianeClip(Radius.md)
                .accessibilityHidden(true)

            HStack(spacing: Spacing.xs) {
                HomeTag(text: item.type.uppercased(), color: Color.dianePrimary)
                if let duration = item.duration {
                    Text(duration)
                        .font(.dianeCaption)
                        .foregroundStyle(Color.dianeTextSecondary)
                }
            }

            Text(item.title)
                .font(.dianeSubhead)
                .foregroundStyle(Color.dianeTextPrimary)
                .multilineTextAlignment(.leading)
                .lineLimit(2)

            if let subtitle = item.subtitle {
                Text(subtitle)
                    .font(.dianeCaption)
                    .foregroundStyle(Color.dianeTextSecondary)
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)
            }
        }
        .padding(Spacing.sm)
        .frame(width: cardWidth, alignment: .leading)
        .dianeCardStyle()
    }

    @ViewBuilder
    private var thumbnail: some View {
        if let t = item.thumbnail, let url = URL(string: t) {
            AsyncImage(url: url) { phase in
                switch phase {
                case .success(let image): image.resizable().scaledToFill()
                default: placeholder
                }
            }
        } else {
            placeholder
        }
    }

    private var placeholder: some View {
        ZStack {
            Color.dianePrimary.opacity(0.12)
            Image(systemName: item.type.lowercased() == "video" ? "play.circle.fill" : "doc.text.fill")
                .font(.dianeHeadline)
                .foregroundStyle(Color.dianePrimary)
        }
    }
}

// MARK: - Assessments

struct AssessmentsSection: View {
    let items: [HomeAssessment]
    var status: HomeLoadStatus = .loaded
    var onRetry: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            HomeSectionHeader(title: "Assessments",
                              subtitle: "Know yourself better",
                              accessory: "View all")

            if status == .loading {
                HomeSkeletonRow(width: 200, height: 150)
            } else if status == .failed && items.isEmpty {
                HomeErrorState(what: "assessments", onRetry: onRetry)
            } else if items.isEmpty {
                HomeEmptyState(
                    icon: "checklist.checked",
                    tint: Color.dianeSuccess,
                    title: "No assessments taken",
                    message: "Complete assessments to gain deeper insights into your mental wellness",
                    cta: "Start Assessment"
                )
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: Spacing.sm) {
                        ForEach(items) { item in AssessmentCard(item: item) }
                    }
                    .padding(.horizontal, Layout.screenMargin)
                    .padding(.vertical, Spacing.sm)
                }
            }
        }
    }
}

struct AssessmentCard: View {
    let item: HomeAssessment
    @ScaledMetric(relativeTo: .body) private var cardWidth: CGFloat = 200

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Image(systemName: item.icon)
                .font(.dianeSubhead)
                .foregroundStyle(Color(hex: item.iconFg))
                .frame(width: 44, height: 44)
                .background(Color(hex: item.iconBg), in: RoundedRectangle.diane(Radius.md))
                .accessibilityHidden(true)
            Text(item.title)
                .font(.dianeSubhead)
                .foregroundStyle(Color.dianeTextPrimary)
                .lineLimit(2)
            Text(item.subtitle)
                .font(.dianeCaption)
                .foregroundStyle(Color.dianeTextSecondary)
                .lineLimit(3)
            Spacer(minLength: 0)
        }
        .padding(Spacing.md)
        .frame(width: cardWidth, alignment: .leading)
        .frame(minHeight: 150, alignment: .topLeading)
        .dianeCardStyle()
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Self Tests Carousel

struct SelfTestsSection: View {
    let items: [HomeSelfTest]
    var status: HomeLoadStatus = .loaded
    var onRetry: () -> Void = {}
    @State private var currentIndex = 0
    @ScaledMetric(relativeTo: .body) private var pageHeight: CGFloat = 250

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            HStack(alignment: .lastTextBaseline) {
                VStack(alignment: .leading, spacing: Spacing.xs / 2) {
                    Text("Discover Yourself")
                        .font(.dianeSubhead)
                        .foregroundStyle(Color.dianeTextPrimary)
                        .accessibilityAddTraits(.isHeader)
                    Text("Take a self-test")
                        .font(.dianeBodySmall)
                        .foregroundStyle(Color.dianeTextSecondary)
                }
                Spacer(minLength: Spacing.sm)
                HStack(spacing: Spacing.xs) {
                    ForEach(0..<items.count, id: \.self) { i in
                        Capsule()
                            .fill(i == currentIndex ? Color.dianePrimary : Color.dianeBorder)
                            .frame(width: i == currentIndex ? 16 : 5, height: 5)
                    }
                }
                .dianeAnimation(Motion.smooth, value: currentIndex)
                .accessibilityHidden(true)
            }
            .padding(.horizontal, Layout.screenMargin)

            if status == .loading {
                RoundedRectangle.diane(Radius.xl)
                    .fill(Color.dianeSurface)
                    .overlay(RoundedRectangle.diane(Radius.xl).strokeBorder(Color.dianeBorderSubtle, lineWidth: 1))
                    .frame(height: pageHeight - Spacing.xl)
                    .shimmer()
                    .clipShape(RoundedRectangle.diane(Radius.xl))
                    .padding(.horizontal, Layout.screenMargin)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("Loading self tests")
            } else if status == .failed && items.isEmpty {
                HomeErrorState(what: "self tests", onRetry: onRetry)
            } else if items.isEmpty {
                HomeEmptyState(
                    icon: "brain.head.profile",
                    tint: Color.dianeInfo,
                    title: "No self tests available",
                    message: "Short quizzes to understand your mood, stress and habits will appear here."
                )
            } else {
                TabView(selection: $currentIndex) {
                    ForEach(Array(items.enumerated()), id: \.element.id) { idx, test in
                        SelfTestCard(item: test)
                            .padding(.horizontal, Layout.screenMargin)
                            .padding(.vertical, Spacing.sm)
                            .tag(idx)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .frame(height: pageHeight)
                .dianeAnimation(Motion.smooth, value: currentIndex)
            }
        }
    }
}

struct SelfTestCard: View {
    let item: HomeSelfTest

    var body: some View {
        // Gradient and icon colours come from the API.
        let gradientColors = [Color(hex: item.gradientStart), Color(hex: item.gradientEnd)]
        ZStack(alignment: .bottomLeading) {
            LinearGradient(
                colors: gradientColors,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Circle()
                .fill(.white.opacity(0.06))
                .frame(width: 180, height: 180)
                .offset(x: 160, y: -60)
            Circle()
                .fill(.white.opacity(0.06))
                .frame(width: 120, height: 120)
                .offset(x: 200, y: 40)

            VStack(alignment: .leading, spacing: Spacing.md) {
                HStack(alignment: .top) {
                    Image(systemName: item.icon)
                        .font(.dianeSubhead)
                        .foregroundStyle(Color(hex: item.iconFg))
                        .frame(width: 44, height: 44)
                        .background(Color(hex: item.iconBg), in: RoundedRectangle.diane(Radius.md))
                        .accessibilityHidden(true)
                    Spacer()
                    Label(item.duration, systemImage: "clock")
                        .font(.dianeCaption)
                        .foregroundStyle(.white.opacity(0.92))
                        .padding(.horizontal, Spacing.sm)
                        .padding(.vertical, Spacing.xs)
                        .background(.white.opacity(0.18), in: Capsule())
                }

                Text(item.title)
                    .font(.dianeHeadline)
                    .foregroundStyle(.white)
                    .lineLimit(2)

                Text(item.subtitle)
                    .font(.dianeBodySmall)
                    .foregroundStyle(.white.opacity(0.9))
                    .lineLimit(2)

                Button {} label: {
                    HStack(spacing: Spacing.xs) {
                        Text("Take Test").font(.dianeLabel)
                        Image(systemName: "arrow.right")
                            .font(.dianeCaption.weight(.bold))
                            .accessibilityHidden(true)
                    }
                    .foregroundStyle(gradientColors[0])
                    .padding(.horizontal, Spacing.lg)
                    .frame(minHeight: Layout.minTapTarget)
                    .background(.white, in: Capsule())
                    .contentShape(Capsule())
                }
                .buttonStyle(DianePressStyle())
            }
            .padding(Spacing.lg)
        }
        .dianeClip(Radius.xl)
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
        name: "Anxiety, Stress & Burnout", icon: "brain.head.profile", color: Color.dianePrimary,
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
        name: "Mood, Depression & Low Motivation", icon: "cloud.drizzle.fill", color: Color.dianeInfo,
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
        name: "Relationships & Social Dynamics", icon: "person.2.fill", color: Color.dianePink,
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
        name: "Self-Esteem, Identity & Self-Discovery", icon: "sparkles", color: Color.dianePurple,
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
        name: "Career, Academics & Decision-Making", icon: "briefcase.fill", color: Color.dianeWarning,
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
        name: "Grief, Loss & Life Transitions", icon: "leaf.fill", color: Color.dianeSuccess,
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
        name: "Emotional Regulation & Impulse Control", icon: "heart.text.square.fill", color: Color.dianeError,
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
        name: "Habits, Sleep & Daily Mental Wellness", icon: "bolt.heart.fill", color: Color.dianeWarning,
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
        name: "Sexual Wellness & Intimacy", icon: "heart.circle.fill", color: Color.dianePink,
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

// MARK: - Wizard option card
// One row component for every selectable option in the wizard.

private struct WizardOptionCard: View {
    enum Accessory {
        case chevron(badge: String?)   // navigates on tap
        case selection(Bool)           // toggles / chooses
    }

    let icon: String
    let title: String
    let subtitle: String
    let color: Color
    let accessory: Accessory
    var isProminent: Bool = false      // larger padding + headline title
    let action: () -> Void

    private var isSelected: Bool {
        if case .selection(let on) = accessory { return on }
        return false
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.md) {
                Image(systemName: icon)
                    .font(.dianeBody.weight(.semibold))
                    .foregroundStyle(color)
                    .frame(width: 40, height: 40)
                    .background(color.opacity(isSelected ? 0.22 : 0.12), in: RoundedRectangle.diane(Radius.sm))
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: Spacing.xs / 2) {
                    Text(title)
                        .font(isProminent ? .dianeSubhead : .dianeBody.weight(.medium))
                        .foregroundStyle(Color.dianeTextPrimary)
                        .multilineTextAlignment(.leading)
                        .lineLimit(2)
                    Text(subtitle)
                        .font(.dianeBodySmall)
                        .foregroundStyle(Color.dianeTextSecondary)
                        .multilineTextAlignment(.leading)
                        .lineLimit(2)
                }

                Spacer(minLength: Spacing.sm)

                switch accessory {
                case .chevron(let badge):
                    HStack(spacing: Spacing.xs) {
                        if let badge {
                            Text(badge)
                                .font(.dianeCaption)
                                .foregroundStyle(color)
                        }
                        Image(systemName: "chevron.right")
                            .font(.dianeCaption.weight(.semibold))
                            .foregroundStyle(Color.dianeTextSecondary)
                    }
                    .accessibilityHidden(true)
                case .selection(let on):
                    Image(systemName: on ? "checkmark.circle.fill" : "circle")
                        .font(.dianeSubhead)
                        .foregroundStyle(on ? color : Color.dianeBorder)
                        .accessibilityHidden(true)
                }
            }
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, isProminent ? Spacing.md : Spacing.sm)
            .frame(maxWidth: .infinity, minHeight: 60, alignment: .leading)
            .background(
                RoundedRectangle.diane(Radius.md)
                    .fill(isSelected ? color.opacity(0.08) : Color.dianeSurface)
                    .overlay(
                        RoundedRectangle.diane(Radius.md)
                            .strokeBorder(isSelected ? color : Color.dianeBorderSubtle,
                                          lineWidth: isSelected ? 2 : 1)
                    )
            )
            .contentShape(RoundedRectangle.diane(Radius.md))
        }
        .buttonStyle(DianePressStyle())
        .dianeAnimation(Motion.smooth, value: isSelected)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

// MARK: - New Session Sheet (6-step wizard)

struct NewSessionSheet: View {
    let onSessionCreated: (Session) -> Void
    @StateObject private var vm = SessionViewModel()
    @Environment(\.dismiss) var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    enum ScheduleChoice { case now, later }

    @State private var step = 0                          // 0 expert · 1 category · 2 subcategory · 3 mode · 4 begin/schedule · 5 date
    @State private var goingForward = true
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
                    progressBar
                        .padding(.horizontal, Layout.screenMargin)
                        .padding(.top, Spacing.sm)
                        .padding(.bottom, Spacing.md)

                    ZStack {
                        switch step {
                        case 0: step0
                        case 1: step1
                        case 2: step2
                        case 3: step3
                        case 4: step4
                        default: step5
                        }
                    }
                    .id(step)
                    .transition(stepTransition)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                    bottomBar
                }
                .dianeAnimation(Motion.smooth, value: step)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(Color.dianeTextSecondary)
                }
                ToolbarItem(placement: .principal) {
                    Text("Step \(step + 1) of \(totalSteps)")
                        .font(.dianeLabel)
                        .foregroundStyle(Color.dianeTextSecondary)
                }
            }
            .sensoryFeedback(.selection, trigger: step)
            .sensoryFeedback(.selection, trigger: selectedTopics.count)
        }
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(Radius.xl)
        .onDisappear {
            if let s = pendingSession, s.status == .active { onSessionCreated(s) }
        }
    }

    // MARK: Chrome

    private var progressBar: some View {
        HStack(spacing: Spacing.xs) {
            ForEach(0..<totalSteps, id: \.self) { i in
                Capsule()
                    .fill(i <= step ? Color.dianePrimary : Color.dianeBorderSubtle)
                    .frame(height: 4)
            }
        }
        .dianeAnimation(Motion.smooth, value: step)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Progress")
        .accessibilityValue("Step \(step + 1) of \(totalSteps)")
    }

    private var stepTransition: AnyTransition {
        if reduceMotion { return .opacity }
        return .asymmetric(
            insertion: .move(edge: goingForward ? .trailing : .leading).combined(with: .opacity),
            removal:   .move(edge: goingForward ? .leading  : .trailing).combined(with: .opacity)
        )
    }

    private func go(to newStep: Int) {
        goingForward = newStep > step
        withAnimation(Motion.smooth) { step = newStep }
    }

    /// Scrollable container so large text sizes never push content off screen.
    private func stepScroll<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        ScrollView {
            VStack(spacing: Spacing.lg) { content() }
                .padding(.horizontal, Layout.screenMargin)
                .padding(.bottom, Spacing.lg)
                .frame(maxWidth: 560)
                .frame(maxWidth: .infinity)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollIndicators(.hidden)
    }

    // MARK: - Step 0 · Expert choice

    private var step0: some View {
        stepScroll {
            stepHeader(
                icon: "person.badge.shield.checkmark.fill",
                iconColor: Color.dianePrimary,
                title: "Choose Your Expert",
                subtitle: "How would you like to be matched?"
            )

            Button {
                expertChoice = .diane
                go(to: 1)
            } label: {
                HStack(spacing: Spacing.md) {
                    Image(systemName: "sparkles")
                        .font(.dianeSubhead)
                        .foregroundStyle(Color.dianeOnPrimary)
                        .frame(width: 44, height: 44)
                        .background(.white.opacity(0.22), in: RoundedRectangle.diane(Radius.md))
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: Spacing.xs / 2) {
                        Text("Let Diane Choose")
                            .font(.dianeSubhead)
                            .foregroundStyle(Color.dianeOnPrimary)
                        Text("AI-matched to your needs")
                            .font(.dianeBodySmall)
                            .foregroundStyle(Color.dianeOnPrimary.opacity(0.92))
                    }
                    Spacer(minLength: Spacing.sm)
                    Image(systemName: "arrow.right")
                        .font(.dianeBody.weight(.semibold))
                        .foregroundStyle(Color.dianeOnPrimary.opacity(0.9))
                        .accessibilityHidden(true)
                }
                .padding(Spacing.lg)
                .frame(maxWidth: .infinity)
                .background(LinearGradient.dianePrimary, in: RoundedRectangle.diane(Radius.lg))
                .dianeElevation(Elevation.action)
                .contentShape(RoundedRectangle.diane(Radius.lg))
            }
            .buttonStyle(DianePressStyle())
            .accessibilityElement(children: .combine)

            Button {
                expertChoice = .manual
                go(to: 1)
            } label: {
                HStack(spacing: Spacing.xs) {
                    Text("Browse & choose my own expert")
                        .font(.dianeBody)
                    Image(systemName: "chevron.right")
                        .font(.dianeCaption.weight(.semibold))
                        .accessibilityHidden(true)
                }
                .foregroundStyle(Color.dianePrimary)
                .frame(maxWidth: .infinity, minHeight: Layout.minTapTarget)
                .contentShape(Rectangle())
            }
            .buttonStyle(DianePressStyle(pressedScale: 1))
        }
    }

    // MARK: - Step 1 · Category list

    private var step1: some View {
        stepScroll {
            stepHeader(
                icon: "list.bullet.rectangle.portrait.fill",
                iconColor: Color.dianeInfo,
                title: "What Would You Like to Work On?",
                subtitle: "Choose a focus area to get started"
            )
            VStack(spacing: Spacing.sm) {
                ForEach(topicCategories) { cat in
                    WizardOptionCard(
                        icon: cat.icon,
                        title: cat.name,
                        subtitle: cat.subtitle,
                        color: cat.color,
                        accessory: .chevron(badge: "\(cat.topics.count)")
                    ) {
                        selectedCategory = cat
                        selectedTopics.removeAll()
                        go(to: 2)
                    }
                }
            }
        }
    }

    // MARK: - Step 2 · Subcategory list

    private var step2: some View {
        stepScroll {
            if let cat = selectedCategory {
                Button { go(to: 1) } label: {
                    Label(cat.name, systemImage: "chevron.left")
                        .font(.dianeLabel)
                        .foregroundStyle(cat.color)
                        .frame(maxWidth: .infinity, minHeight: Layout.minTapTarget, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(DianePressStyle(pressedScale: 1))
                .accessibilityLabel("Back to focus areas, \(cat.name)")

                stepHeader(
                    icon: cat.icon,
                    iconColor: cat.color,
                    title: "Pick Your Topics",
                    subtitle: "Select all that apply. You can choose more than one."
                )

                VStack(spacing: Spacing.sm) {
                    ForEach(cat.topics) { topic in
                        let isOn = selectedTopics.contains(topic)
                        WizardOptionCard(
                            icon: topic.icon,
                            title: topic.title,
                            subtitle: topic.subtitle,
                            color: cat.color,
                            accessory: .selection(isOn)
                        ) {
                            if isOn { selectedTopics.remove(topic) }
                            else    { selectedTopics.insert(topic) }
                        }
                    }
                }
            }
        }
    }

    // MARK: - Step 3 · Session mode

    private var step3: some View {
        stepScroll {
            stepHeader(
                icon: "rectangle.on.rectangle.angled",
                iconColor: Color.dianePurple,
                title: "Choose Session Mode",
                subtitle: "How would you like to connect with your therapist?"
            )
            VStack(spacing: Spacing.sm) {
                modeCard(.chat,  icon: "bubble.left.and.bubble.right.fill", title: "Chat Session",
                         subtitle: "Text-based therapy at your own pace, anytime", color: Color.dianePrimary)
                modeCard(.voice, icon: "mic.fill", title: "Voice Call",
                         subtitle: "Speak directly with your therapist over audio", color: Color.dianeSuccess)
                modeCard(.video, icon: "video.fill", title: "Video Session",
                         subtitle: "Face-to-face therapy for a more personal connection", color: Color.dianeInfo)
            }
        }
    }

    private func modeCard(_ mode: SessionMode, icon: String, title: String, subtitle: String, color: Color) -> some View {
        WizardOptionCard(
            icon: icon, title: title, subtitle: subtitle, color: color,
            accessory: .selection(sessionMode == mode)
        ) { sessionMode = mode }
    }

    // MARK: - Step 4 · Begin now vs schedule

    private var step4: some View {
        stepScroll {
            stepHeader(
                icon: "clock.badge.questionmark",
                iconColor: Color.dianeWarning,
                title: "When Would You Like to Start?",
                subtitle: "Begin right now or schedule for a future time"
            )
            VStack(spacing: Spacing.sm) {
                WizardOptionCard(
                    icon: "bolt.fill", title: "Begin Now",
                    subtitle: "Jump straight into your session with Diane",
                    color: Color.dianePrimary, accessory: .selection(scheduleChoice == .now), isProminent: true
                ) { scheduleChoice = .now }
                WizardOptionCard(
                    icon: "calendar.badge.clock", title: "Schedule for Later",
                    subtitle: "Pick a date and time that works best for you",
                    color: Color.dianeWarning, accessory: .selection(scheduleChoice == .later), isProminent: true
                ) { scheduleChoice = .later }
            }
        }
    }

    // MARK: - Step 5 · Date & time (schedule path only)

    private var step5: some View {
        stepScroll {
            stepHeader(
                icon: "calendar.badge.clock",
                iconColor: Color.dianeWarning,
                title: "Pick a Date & Time",
                subtitle: "Choose when you'd like your session to begin"
            )
            DatePicker(
                "Session date and time",
                selection: $selectedDate,
                in: Date()...,
                displayedComponents: [.date, .hourAndMinute]
            )
            .labelsHidden()
            .datePickerStyle(.graphical)
            .tint(Color.dianePrimary)
            .padding(Spacing.sm)
            .dianeCardStyle()
        }
    }

    // MARK: - Bottom bar

    private var canContinue: Bool { !(step == 2 && selectedTopics.isEmpty) }

    private var primaryTitle: String {
        switch step {
        case 2:  return selectedTopics.isEmpty ? "Continue" : "Continue (\(selectedTopics.count))"
        case 4:  return scheduleChoice == .now ? "Begin Now" : "Pick a Date"
        case 5:  return "Schedule Session"
        default: return "Continue"
        }
    }

    private var bottomBar: some View {
        VStack(spacing: Spacing.sm) {
            if let error = vm.errorMessage {
                DianeErrorBanner(message: error)
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
            }
            HStack(spacing: Spacing.sm) {
                if step > 0 {
                    DianeSecondaryButton(title: "Back") { go(to: step - 1) }
                        .frame(width: 112)
                        .transition(.move(edge: .leading).combined(with: .opacity))
                }
                // Step 1 advances by tapping a category, so it has no Continue button.
                if step != 1 {
                    DianePrimaryButton(primaryTitle, isLoading: vm.isLoading) {
                        switch step {
                        case 4 where scheduleChoice == .now:
                            Task { await createSession(scheduled: false) }
                        case 5:
                            Task { await createSession(scheduled: true) }
                        default:
                            go(to: step + 1)
                        }
                    }
                    .disabled(!canContinue)
                }
            }
        }
        .padding(.horizontal, Layout.screenMargin)
        .padding(.top, Spacing.md)
        .padding(.bottom, Spacing.md)
        .frame(maxWidth: .infinity)
        .background(
            Rectangle()
                .fill(DianeMaterial.bar)
                .ignoresSafeArea(edges: .bottom)
                .overlay(alignment: .top) {
                    Rectangle().fill(Color.dianeBorderSubtle).frame(height: 1)
                }
        )
        .dianeAnimation(Motion.smooth, value: step)
        .dianeAnimation(Motion.default, value: vm.errorMessage)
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

    private func stepHeader(icon: String, iconColor: Color, title: String, subtitle: String) -> some View {
        VStack(spacing: Spacing.sm) {
            Image(systemName: icon)
                .font(.dianeSubhead.weight(.semibold))
                .foregroundStyle(iconColor)
                .frame(width: 52, height: 52)
                .background(iconColor.opacity(0.14), in: Circle())
                .accessibilityHidden(true)
            Text(title)
                .font(.dianeHeadline)
                .foregroundStyle(Color.dianeTextPrimary)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)
            Text(subtitle)
                .font(.dianeBody)
                .foregroundStyle(Color.dianeTextSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, Spacing.sm)
    }
}
