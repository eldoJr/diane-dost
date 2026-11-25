import SwiftUI

struct SessionListView: View {
    @StateObject private var vm = SessionViewModel()
    @State private var selectedStatus: String? = nil
    @State private var searchText = ""
    @State private var showNewSession = false
    @State private var activeSession: Session?

    @State private var scheduledSession: Session? = nil
    @State private var isEditing = false
    @State private var selectedIDs: Set<String> = []
    @State private var pendingAction: BulkAction? = nil

    enum BulkAction { case delete, archive }

    private let filters: [(label: String, value: String?)] = [
        ("All", nil), ("Scheduled", "scheduled"), ("Active", "active"), ("Closed", "closed"), ("Archived", "archived")
    ]

    private var filtered: [Session] {
        let base = selectedStatus == nil
            ? vm.sessions
            : vm.sessions.filter { $0.status.rawValue == selectedStatus }
        guard !searchText.isEmpty else { return base }
        return base.filter {
            ($0.title ?? "Session").localizedCaseInsensitiveContains(searchText)
        }
    }

    private var allSelected: Bool {
        selectedIDs.count == filtered.count && !filtered.isEmpty
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                LinearGradient.dianeBackground.ignoresSafeArea()

                VStack(spacing: 0) {

                    // ── Search ─────────────────────────────────────────
                    searchBar
                        .padding(.horizontal, Spacing.lg)
                        .padding(.top, Spacing.md)
                        .padding(.bottom, Spacing.sm)

                    // ── Filters ────────────────────────────────────────
                    filterRow
                        .padding(.bottom, Spacing.xs)

                    // ── Select-all bar ─────────────────────────────────
                    if isEditing {
                        selectAllBar
                            .transition(.move(edge: .top).combined(with: .opacity))
                    }

                    Rectangle().fill(Color.dianeBorderSubtle).frame(height: 1)

                    // ── Content ────────────────────────────────────────
                    if vm.isLoading {
                        skeletonList
                    } else if filtered.isEmpty {
                        emptyState
                    } else {
                        List {
                            ForEach(filtered) { session in
                                sessionRow(session)
                                    .listRowInsets(EdgeInsets())
                                    .listRowBackground(Color.clear)
                                    .listRowSeparator(.hidden)
                            }
                            // bottom padding for FAB
                            Color.clear.frame(height: isEditing ? 120 : 100)
                                .listRowInsets(EdgeInsets())
                                .listRowBackground(Color.clear)
                                .listRowSeparator(.hidden)
                        }
                        .listStyle(.plain)
                        .scrollContentBackground(.hidden)
                        .refreshable { await vm.fetchSessions(status: selectedStatus) }
                    }
                }

                // ── FAB ────────────────────────────────────────────────
                if !isEditing {
                    Button { showNewSession = true } label: {
                        HStack(spacing: Spacing.sm) {
                            Image(systemName: "plus")
                                .font(.system(size: 14, weight: .bold))
                            Text("New Session")
                                .font(.dianeLabel)
                        }
                        .foregroundStyle(.white)
                        .padding(.horizontal, Spacing.xl)
                        .padding(.vertical, Spacing.md)
                        .background(LinearGradient.dianePrimary, in: Capsule())
                        .shadow(color: Color.dianePrimary.opacity(0.40), radius: 14, y: 5)
                    }
                    .buttonStyle(.plain)
                    .padding(.bottom, Spacing.xl)
                    .transition(.scale.combined(with: .opacity))
                }

                // ── Bulk bar ───────────────────────────────────────────
                if isEditing && !selectedIDs.isEmpty {
                    bulkActionBar
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .animation(Motion.smooth, value: isEditing)
            .animation(Motion.smooth, value: selectedIDs.isEmpty)
            .navigationBarHidden(true)
            .safeAreaInset(edge: .top, spacing: 0) {
                DianeTopBar(title: "Sessions", trailingItem: AnyView(
                    Button {
                        withAnimation(Motion.smooth) {
                            isEditing.toggle()
                            if !isEditing { selectedIDs.removeAll() }
                        }
                    } label: {
                        Text(isEditing ? "Done" : "Select")
                            .font(.dianeLabel)
                            .foregroundStyle(isEditing ? Color.dianeError : Color.dianeSecondary)
                    }
                    .buttonStyle(.plain)
                ))
            }
            .navigationDestination(for: Session.self) { ChatView(session: $0) }
            .sheet(isPresented: $showNewSession) {
                NewSessionSheet { session in
                    if session.status == .active {
                        activeSession = session
                    }
                }
            }
            .sheet(item: $scheduledSession) { session in
                ScheduledSessionSheet(session: session, vm: vm) {
                    activeSession = $0
                    scheduledSession = nil
                } onDismiss: {
                    scheduledSession = nil
                    Task { await vm.fetchSessions(status: selectedStatus) }
                }
            }
            .navigationDestination(item: $activeSession) { ChatView(session: $0) }
            .confirmationDialog(
                "Delete \(selectedIDs.count) session\(selectedIDs.count == 1 ? "" : "s")?",
                isPresented: Binding(get: { pendingAction == .delete }, set: { if !$0 { pendingAction = nil } }),
                titleVisibility: .visible
            ) {
                Button("Delete", role: .destructive) {
                    Task {
                        for id in selectedIDs { await vm.deleteSession(id: id) }
                        exitEditMode()
                    }
                }
                Button("Cancel", role: .cancel) { pendingAction = nil }
            } message: { Text("This action cannot be undone.") }
            .confirmationDialog(
                "Archive \(selectedIDs.count) session\(selectedIDs.count == 1 ? "" : "s")?",
                isPresented: Binding(get: { pendingAction == .archive }, set: { if !$0 { pendingAction = nil } }),
                titleVisibility: .visible
            ) {
                Button("Archive") {
                    Task {
                        for id in selectedIDs { await vm.archiveSession(id: id) }
                        exitEditMode()
                    }
                }
                Button("Cancel", role: .cancel) { pendingAction = nil }
            }
        }
        .task { await vm.fetchSessions() }
    }

    // MARK: - Search bar

    private var searchBar: some View {
        HStack(spacing: Spacing.sm) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(Color.dianeTextSecondary)
            TextField("Search sessions…", text: $searchText)
                .font(.dianeBody)
                .foregroundStyle(Color.dianeTextPrimary)
                .autocorrectionDisabled()
            if !searchText.isEmpty {
                Button { searchText = "" } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 14))
                        .foregroundStyle(Color.dianeTextSecondary)
                }
                .buttonStyle(.plain)
                .transition(.scale.combined(with: .opacity))
            }
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.sm)
        .background(
            RoundedRectangle(cornerRadius: Radius.md)
                .fill(Color.dianeSurface)
                .overlay(RoundedRectangle(cornerRadius: Radius.md)
                    .strokeBorder(Color.dianeBorder, lineWidth: 1))
        )
        .animation(Motion.smooth, value: searchText.isEmpty)
    }

    // MARK: - Filter row

    private var filterRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Spacing.xs) {
                ForEach(filters, id: \.label) { filterChip($0) }
            }
            .padding(.horizontal, Spacing.lg)
            .padding(.vertical, Spacing.xs)
        }
    }

    @ViewBuilder
    private func filterChip(_ filter: (label: String, value: String?)) -> some View {
        let count: Int = filter.value == nil
            ? vm.sessions.count
            : vm.sessions.filter { $0.status.rawValue == filter.value }.count
        let isActive = selectedStatus == filter.value

        Button {
            withAnimation(Motion.smooth) { selectedStatus = filter.value }
            Task { await vm.fetchSessions(status: filter.value) }
        } label: {
            HStack(spacing: 5) {
                Text(filter.label).font(.dianeLabel)
                if count > 0 {
                    Text("\(count)")
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .foregroundStyle(isActive ? Color.dianePrimary : Color.dianeTextSecondary)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 2)
                        .background(Capsule().fill(isActive ? .white : Color.dianeBorder))
                }
            }
            .foregroundStyle(isActive ? .white : Color.dianeTextSecondary)
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.sm)
            .background(
                Capsule()
                    .fill(isActive ? AnyShapeStyle(LinearGradient.dianePrimary) : AnyShapeStyle(Color.dianeSurface))
                    .overlay(Capsule().strokeBorder(isActive ? Color.clear : Color.dianeBorder, lineWidth: 1))
            )
        }
        .buttonStyle(.plain)
        .animation(Motion.default, value: isActive)
    }

    // MARK: - Select-all bar

    private var selectAllBar: some View {
        HStack {
            Button {
                withAnimation(Motion.smooth) {
                    selectedIDs = allSelected ? [] : Set(filtered.map(\.id))
                }
            } label: {
                HStack(spacing: Spacing.sm) {
                    Image(systemName: allSelected ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 18))
                        .foregroundStyle(allSelected ? Color.dianePrimary : Color.dianeTextSecondary)
                    Text(allSelected ? "Deselect All" : "Select All")
                        .font(.dianeLabel)
                        .foregroundStyle(Color.dianeTextSecondary)
                }
            }
            .buttonStyle(.plain)
            Spacer()
            if !selectedIDs.isEmpty {
                Text("\(selectedIDs.count) selected")
                    .font(.dianeCaption)
                    .foregroundStyle(Color.dianePrimary)
            }
        }
        .padding(.horizontal, Spacing.lg)
        .padding(.vertical, Spacing.sm)
        .background(Color.dianeSurface)
    }

    // MARK: - Row builder

    @ViewBuilder
    private func sessionRow(_ session: Session) -> some View {
        let isSelected = selectedIDs.contains(session.id)

        HStack(spacing: Spacing.sm) {
            if isEditing {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 22))
                    .foregroundStyle(isSelected ? Color.dianePrimary : Color.dianeTextSecondary)
                    .animation(Motion.smooth, value: isSelected)
                    .padding(.leading, Spacing.lg)
                    .onTapGesture { toggleSelect(session.id) }
            }

            Group {
                if isEditing {
                    SessionRowItem(session: session, isSelected: isSelected)
                        .onTapGesture { toggleSelect(session.id) }
                } else if session.status == .scheduled {
                    Button {
                        scheduledSession = session
                    } label: {
                        SessionRowItem(session: session, isSelected: false)
                    }
                    .buttonStyle(.plain)
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        Button(role: .destructive) {
                            Task { await vm.deleteSession(id: session.id) }
                        } label: { Label("Delete", systemImage: "trash.fill") }
                        Button {
                            scheduledSession = session
                        } label: { Label("Reschedule", systemImage: "calendar.badge.clock") }
                        .tint(Color.dianeWarning)
                    }
                } else {
                    NavigationLink(value: session) {
                        SessionRowItem(session: session, isSelected: false)
                    }
                    .buttonStyle(.plain)
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            Task { await vm.deleteSession(id: session.id) }
                        } label: { Label("Delete", systemImage: "trash.fill") }

                        Button {
                            Task { await vm.archiveSession(id: session.id) }
                        } label: { Label("Archive", systemImage: "archivebox.fill") }
                        .tint(Color.dianeTextSecondary)
                    }
                }
            }
        }
    }

    // MARK: - Bulk action bar

    private var bulkActionBar: some View {
        VStack(spacing: 0) {
            Rectangle().fill(Color.dianeBorder).frame(height: 1)
            HStack(spacing: Spacing.md) {
                bulkButton(label: "Archive", icon: "archivebox.fill",
                           color: Color.dianeTextSecondary, bg: Color.dianeSurface) {
                    pendingAction = .archive
                }
                bulkButton(label: "Delete", icon: "trash.fill",
                           color: Color.dianeError, bg: Color.dianeError.opacity(0.08)) {
                    pendingAction = .delete
                }
            }
            .padding(.horizontal, Spacing.lg)
            .padding(.vertical, Spacing.md)
            .background(.ultraThinMaterial)
        }
    }

    @ViewBuilder
    private func bulkButton(label: String, icon: String, color: Color, bg: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: Spacing.sm) {
                Image(systemName: icon).font(.system(size: 15, weight: .medium))
                Text(label).font(.dianeLabel)
            }
            .foregroundStyle(color)
            .frame(maxWidth: .infinity)
            .padding(.vertical, Spacing.md)
            .background(bg, in: RoundedRectangle(cornerRadius: Radius.md))
            .overlay(RoundedRectangle(cornerRadius: Radius.md)
                .strokeBorder(color.opacity(0.25), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    // MARK: - Helpers

    private func toggleSelect(_ id: String) {
        withAnimation(Motion.smooth) {
            if selectedIDs.contains(id) { selectedIDs.remove(id) }
            else { selectedIDs.insert(id) }
        }
    }

    private func exitEditMode() {
        withAnimation(Motion.smooth) {
            isEditing = false
            selectedIDs.removeAll()
            pendingAction = nil
        }
    }

    // MARK: - Skeleton

    private var skeletonList: some View {
        ScrollView {
            VStack(spacing: 0) {
                ForEach(0..<8, id: \.self) { _ in SessionRowSkeleton() }
            }
        }
        .allowsHitTesting(false)
    }

    // MARK: - Empty state

    private var emptyState: some View {
        VStack(spacing: Spacing.lg) {
            Spacer()
            ZStack {
                Circle().fill(Color(hex: "EDE9FF")).frame(width: 80, height: 80)
                Image(systemName: "bubble.left.and.bubble.right.fill")
                    .font(.system(size: 32, weight: .medium))
                    .foregroundStyle(Color(hex: "7B6CF0"))
            }
            VStack(spacing: Spacing.xs) {
                Text(searchText.isEmpty ? "No sessions yet" : "No results found")
                    .font(.dianeSubhead).foregroundStyle(Color.dianeTextPrimary)
                Text(searchText.isEmpty
                     ? "Start a conversation with Diane\nto begin your wellness journey"
                     : "Try a different search term")
                    .font(.dianeCaption).foregroundStyle(Color.dianeTextSecondary)
                    .multilineTextAlignment(.center)
            }
            if searchText.isEmpty {
                Button { showNewSession = true } label: {
                    HStack(spacing: Spacing.xs) {
                        Image(systemName: "plus").font(.system(size: 12, weight: .bold))
                        Text("Start a Session").font(.dianeLabel)
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, Spacing.xl)
                    .padding(.vertical, Spacing.md)
                    .background(LinearGradient.dianePrimary, in: Capsule())
                    .shadow(color: Color.dianePrimary.opacity(0.30), radius: 10, y: 4)
                }
                .buttonStyle(.plain)
            }
            Spacer()
        }
        .padding(.horizontal, Spacing.lg)
    }
}

// MARK: - Session Row Item  (WhatsApp-style flat row)

struct SessionRowItem: View {
    let session: Session
    var isSelected: Bool = false

    // Simulated message count — replace with real data when available
    private var messageCount: Int { session.messageCount ?? 0 }

    private var isActive: Bool { session.status == .active }

    private var timeString: String {
        let cal = Calendar.current
        let date = session.status == .scheduled ? (session.scheduledAt ?? session.startedAt) : session.startedAt
        if cal.isDateInToday(date) {
            let f = DateFormatter(); f.dateFormat = "h:mm a"
            return f.string(from: date)
        } else if cal.isDateInYesterday(date) {
            return "Yesterday"
        } else {
            let f = DateFormatter(); f.dateFormat = "MMM d"
            return f.string(from: date)
        }
    }

    private var lastMessage: String {
        if let summary = session.summary, !summary.isEmpty { return summary }
        return "Tap to continue your session with Diane"
    }

    var body: some View {
        HStack(alignment: .center, spacing: Spacing.md) {

            // ── Avatar ─────────────────────────────────────────────────
            ZStack {
                // Outer status ring
                Circle()
                    .strokeBorder(
                        isActive ? Color.dianeSuccess : Color.dianeBorder,
                        lineWidth: isActive ? 2.5 : 1.5
                    )
                    .frame(width: 54, height: 54)

                // Avatar image
                Image("logo-w")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 48, height: 48)
                    .clipShape(Circle())
                    .overlay(
                        // Selection overlay
                        Circle()
                            .fill(Color.dianePrimary.opacity(isSelected ? 0.45 : 0))
                            .overlay(
                                Image(systemName: "checkmark")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundStyle(.white)
                                    .opacity(isSelected ? 1 : 0)
                            )
                    )

                // Active green dot indicator
                if isActive {
                    Circle()
                        .fill(Color.dianeSuccess)
                        .frame(width: 12, height: 12)
                        .overlay(Circle().strokeBorder(Color.dianeBackground, lineWidth: 2))
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                        .padding(2)
                }
            }
            .frame(width: 54, height: 54)
            .animation(Motion.smooth, value: isSelected)
            .padding(.leading, Spacing.lg)

            // ── Content ────────────────────────────────────────────────
            VStack(alignment: .leading, spacing: 3) {

                // Top row: title + time
                HStack(alignment: .firstTextBaseline) {
                    Text(session.title ?? "Diane Session")
                        .font(.dianeSubhead)
                        .foregroundStyle(Color.dianeTextPrimary)
                        .lineLimit(1)

                    Spacer()

                    Text(timeString)
                        .font(.dianeCaption)
                        .foregroundStyle(isActive ? Color.dianePrimary : Color.dianeTextPlaceholder)
                }

                // Bottom row: last message + message count badge
                HStack(alignment: .center, spacing: Spacing.xs) {
                    // Delivered checkmark
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 11))
                        .foregroundStyle(isActive ? Color.dianePrimary : Color.dianeTextPlaceholder)

                    Text(lastMessage)
                        .font(.dianeBodySmall)
                        .foregroundStyle(Color.dianeTextSecondary)
                        .lineLimit(1)

                    Spacer()

                    // Message count badge
                    if messageCount > 0 {
                        Text("\(messageCount)")
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                            .padding(.horizontal, messageCount > 9 ? 6 : 7)
                            .padding(.vertical, 3)
                            .background(
                                isActive ? Color.dianePrimary : Color.dianeTextSecondary.opacity(0.5),
                                in: Capsule()
                            )
                    }
                }
            }
            .padding(.trailing, Spacing.lg)
            .padding(.vertical, Spacing.md)

            // ── Bottom separator ───────────────────────────────────────
        }
        .background(
            isSelected
                ? Color.dianePrimary.opacity(0.05)
                : Color.clear
        )
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(Color.dianeBorderSubtle)
                .frame(height: 0.5)
                .padding(.leading, 54 + Spacing.md + Spacing.lg)
        }
        .animation(Motion.smooth, value: isSelected)
    }
}

// MARK: - Session Row Skeleton

struct SessionRowSkeleton: View {
    var body: some View {
        HStack(alignment: .center, spacing: Spacing.md) {
            Circle()
                .fill(Color.dianeBorder)
                .frame(width: 54, height: 54)
                .padding(.leading, Spacing.lg)

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    RoundedRectangle(cornerRadius: 4).fill(Color.dianeBorder).frame(width: 140, height: 13)
                    Spacer()
                    RoundedRectangle(cornerRadius: 4).fill(Color.dianeBorderSubtle).frame(width: 40, height: 11)
                }
                HStack {
                    RoundedRectangle(cornerRadius: 4).fill(Color.dianeBorderSubtle).frame(width: 200, height: 11)
                    Spacer()
                    Capsule().fill(Color.dianeBorder).frame(width: 24, height: 18)
                }
            }
            .padding(.trailing, Spacing.lg)
            .padding(.vertical, Spacing.md)
        }
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(Color.dianeBorderSubtle)
                .frame(height: 0.5)
                .padding(.leading, 54 + Spacing.md + Spacing.lg)
        }
        .shimmer()
    }
}

// Alias kept for any remaining HomeView references
typealias SessionRowView = SessionRowItem
typealias SessionRowCard = SessionRowItem

// MARK: - Scheduled Session Sheet

struct ScheduledSessionSheet: View {
    let session: Session
    let vm: SessionViewModel
    let onBegin: (Session) -> Void
    let onDismiss: () -> Void

    @State private var showReschedule = false
    @State private var newDate = Date()
    @State private var isLoading = false
    @Environment(\.dismiss) private var dismiss

    private var scheduledDate: Date { session.scheduledAt ?? session.startedAt }

    private var formattedDate: String {
        let f = DateFormatter()
        f.dateStyle = .full
        f.timeStyle = .short
        return f.string(from: scheduledDate)
    }

    private var countdown: String {
        let diff = scheduledDate.timeIntervalSinceNow
        guard diff > 0 else { return "Ready to begin" }
        let h = Int(diff) / 3600
        let m = (Int(diff) % 3600) / 60
        if h > 0 { return "In \(h)h \(m)m" }
        return "In \(m) min"
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient.dianeBackground.ignoresSafeArea()

                VStack(spacing: Spacing.xl) {

                    // ── Hero ──────────────────────────────────────────
                    VStack(spacing: Spacing.md) {
                        ZStack {
                            Circle()
                                .fill(Color.dianeWarning.opacity(0.12))
                                .frame(width: 72, height: 72)
                            Image(systemName: "calendar.badge.clock")
                                .font(.system(size: 28, weight: .semibold))
                                .foregroundStyle(Color.dianeWarning)
                        }
                        VStack(spacing: 4) {
                            Text(session.title ?? "Scheduled Session")
                                .font(.dianeSubhead)
                                .foregroundStyle(Color.dianeTextPrimary)
                                .multilineTextAlignment(.center)
                            Text(countdown)
                                .font(.dianeLabel)
                                .foregroundStyle(Color.dianeWarning)
                                .padding(.horizontal, Spacing.md)
                                .padding(.vertical, Spacing.xs)
                                .background(Color.dianeWarning.opacity(0.12), in: Capsule())
                        }
                    }
                    .padding(.top, Spacing.lg)

                    // ── Info card ─────────────────────────────────────
                    VStack(spacing: 0) {
                        infoRow(icon: "calendar", label: "Scheduled for", value: formattedDate)
                        Divider().padding(.leading, 44)
                        if let mode = session.mode {
                            infoRow(icon: "bubble.left.and.bubble.right", label: "Mode", value: mode.capitalized)
                            Divider().padding(.leading, 44)
                        }
                        if let topics = session.topics, !topics.isEmpty {
                            infoRow(icon: "tag", label: "Topics", value: topics.prefix(3).joined(separator: ", "))
                        }
                    }
                    .background(
                        RoundedRectangle(cornerRadius: Radius.lg)
                            .fill(Color.dianeSurface)
                            .overlay(RoundedRectangle(cornerRadius: Radius.lg)
                                .strokeBorder(Color.dianeBorder, lineWidth: 1))
                    )
                    .padding(.horizontal, Spacing.lg)

                    // ── Reschedule date picker ─────────────────────────
                    if showReschedule {
                        VStack(spacing: Spacing.sm) {
                            DatePicker(
                                "",
                                selection: $newDate,
                                in: Date()...,
                                displayedComponents: [.date, .hourAndMinute]
                            )
                            .datePickerStyle(.graphical)
                            .tint(Color.dianePrimary)
                            .padding(.horizontal, Spacing.sm)
                            .background(
                                RoundedRectangle(cornerRadius: Radius.lg)
                                    .fill(Color.dianeSurface)
                                    .overlay(RoundedRectangle(cornerRadius: Radius.lg)
                                        .strokeBorder(Color.dianeBorder, lineWidth: 1))
                            )
                            .padding(.horizontal, Spacing.lg)

                            Button {
                                Task {
                                    isLoading = true
                                    await vm.rescheduleSession(id: session.id, scheduledAt: newDate)
                                    isLoading = false
                                    showReschedule = false
                                    onDismiss()
                                    dismiss()
                                }
                            } label: {
                                ZStack {
                                    if isLoading {
                                        ProgressView().tint(.white)
                                    } else {
                                        HStack(spacing: Spacing.xs) {
                                            Image(systemName: "calendar.badge.checkmark")
                                                .font(.system(size: 12, weight: .bold))
                                            Text("Confirm Reschedule")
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
                            }
                            .buttonStyle(.plain)
                            .disabled(isLoading)
                            .padding(.horizontal, Spacing.lg)
                        }
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }

                    Spacer()

                    // ── Actions ───────────────────────────────────────
                    VStack(spacing: Spacing.sm) {
                        // Begin Now — activates the session via /start
                        Button {
                            onBegin(session)
                            dismiss()
                        } label: {
                            HStack(spacing: Spacing.xs) {
                                Image(systemName: "bolt.fill")
                                    .font(.system(size: 12, weight: .bold))
                                Text("Begin Now")
                                    .font(.dianeLabel)
                            }
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, Spacing.md)
                            .background(LinearGradient.dianePrimary, in: RoundedRectangle(cornerRadius: Radius.md))
                            .shadow(color: Color.dianePrimary.opacity(0.30), radius: 8, y: 3)
                        }
                        .buttonStyle(.plain)

                        HStack(spacing: Spacing.sm) {
                            // Reschedule
                            Button {
                                withAnimation(Motion.smooth) {
                                    newDate = scheduledDate
                                    showReschedule.toggle()
                                }
                            } label: {
                                HStack(spacing: Spacing.xs) {
                                    Image(systemName: "calendar.badge.clock")
                                        .font(.system(size: 12, weight: .semibold))
                                    Text(showReschedule ? "Cancel" : "Reschedule")
                                        .font(.dianeLabel)
                                }
                                .foregroundStyle(Color.dianeWarning)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, Spacing.md)
                                .background(
                                    RoundedRectangle(cornerRadius: Radius.md)
                                        .fill(Color.dianeWarning.opacity(0.08))
                                        .overlay(RoundedRectangle(cornerRadius: Radius.md)
                                            .strokeBorder(Color.dianeWarning.opacity(0.30), lineWidth: 1))
                                )
                            }
                            .buttonStyle(.plain)

                            // Cancel session
                            Button {
                                Task {
                                    isLoading = true
                                    await vm.cancelSession(id: session.id)
                                    isLoading = false
                                    onDismiss()
                                    dismiss()
                                }
                            } label: {
                                HStack(spacing: Spacing.xs) {
                                    Image(systemName: "xmark.circle")
                                        .font(.system(size: 12, weight: .semibold))
                                    Text("Cancel")
                                        .font(.dianeLabel)
                                }
                                .foregroundStyle(Color.dianeError)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, Spacing.md)
                                .background(
                                    RoundedRectangle(cornerRadius: Radius.md)
                                        .fill(Color.dianeError.opacity(0.08))
                                        .overlay(RoundedRectangle(cornerRadius: Radius.md)
                                            .strokeBorder(Color.dianeError.opacity(0.30), lineWidth: 1))
                                )
                            }
                            .buttonStyle(.plain)
                            .disabled(isLoading)
                        }
                    }
                    .padding(.horizontal, Spacing.lg)
                    .padding(.bottom, Spacing.xl)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                        .foregroundStyle(Color.dianeTextSecondary)
                }
                ToolbarItem(placement: .principal) {
                    StatusPill(status: .scheduled)
                }
            }
            .animation(Motion.smooth, value: showReschedule)
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    @ViewBuilder
    private func infoRow(icon: String, label: String, value: String) -> some View {
        HStack(spacing: Spacing.md) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(Color.dianeSecondary)
                .frame(width: 20)
                .padding(.leading, Spacing.md)
            VStack(alignment: .leading, spacing: 1) {
                Text(label)
                    .font(.dianeCaption)
                    .foregroundStyle(Color.dianeTextSecondary)
                Text(value)
                    .font(.dianeBodySmall)
                    .foregroundStyle(Color.dianeTextPrimary)
                    .lineLimit(2)
            }
            Spacer()
        }
        .padding(.vertical, Spacing.md)
    }
}
