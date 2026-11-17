import SwiftUI

struct SessionListView: View {
    @StateObject private var vm = SessionViewModel()
    @State private var selectedStatus: String? = nil
    @State private var searchText = ""
    @State private var showNewSession = false
    @State private var activeSession: Session?

    // ── Edit / selection state ─────────────────────────────────
    @State private var isEditing = false
    @State private var selectedIDs: Set<String> = []
    @State private var pendingAction: BulkAction? = nil

    enum BulkAction { case delete, archive }

    private let filters: [(label: String, value: String?)] = [
        ("All", nil), ("Active", "active"), ("Closed", "closed"), ("Archived", "archived")
    ]

    private var filtered: [Session] {
        guard !searchText.isEmpty else { return vm.sessions }
        return vm.sessions.filter {
            ($0.title ?? "Session").localizedCaseInsensitiveContains(searchText)
        }
    }

    private var allSelected: Bool { selectedIDs.count == filtered.count && !filtered.isEmpty }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                LinearGradient.dianeBackground.ignoresSafeArea()

                VStack(spacing: 0) {

                    // ── Search bar ─────────────────────────────────────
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
                        }
                    }
                    .padding(.horizontal, Spacing.md)
                    .padding(.vertical, Spacing.sm)
                    .background(
                        RoundedRectangle(cornerRadius: Radius.sm)
                            .fill(Color.dianeSurface)
                            .overlay(RoundedRectangle(cornerRadius: Radius.sm)
                                .strokeBorder(Color.dianeBorder, lineWidth: 1))
                    )
                    .padding(.horizontal, Spacing.lg)
                    .padding(.top, Spacing.md)
                    .padding(.bottom, Spacing.sm)

                    // ── Filter pills row ───────────────────────────────
                    HStack(alignment: .center, spacing: Spacing.sm) {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: Spacing.sm) {
                                ForEach(filters, id: \.label) { filterPill($0) }
                            }
                            .padding(.horizontal, Spacing.lg)
                            .padding(.vertical, Spacing.xs)
                        }

                        // Select / Done button
                        Button {
                            withAnimation(Motion.smooth) {
                                isEditing.toggle()
                                if !isEditing { selectedIDs.removeAll() }
                            }
                        } label: {
                            Text(isEditing ? "Done" : "Select")
                                .font(.dianeLabel)
                                .foregroundStyle(isEditing ? Color.dianeError : Color.dianeSecondary)
                                .padding(.horizontal, Spacing.md)
                                .padding(.vertical, Spacing.sm)
                                .background(
                                    Capsule()
                                        .fill(isEditing ? Color.dianeError.opacity(0.08) : Color.dianeSurface)
                                        .overlay(Capsule().strokeBorder(
                                            isEditing ? Color.dianeError.opacity(0.35) : Color.dianeBorder,
                                            lineWidth: 1
                                        ))
                                )
                        }
                        .buttonStyle(.plain)
                        .padding(.trailing, Spacing.lg)
                        .animation(Motion.default, value: isEditing)
                    }
                    .padding(.vertical, Spacing.xs)

                    // ── Select-all bar (edit mode only) ────────────────
                    if isEditing {
                        HStack {
                            Button {
                                withAnimation(Motion.smooth) {
                                    if allSelected {
                                        selectedIDs.removeAll()
                                    } else {
                                        selectedIDs = Set(filtered.map(\.id))
                                    }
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
                        .transition(.move(edge: .top).combined(with: .opacity))
                    }

                    Rectangle().fill(Color.dianeBorder).frame(height: 1)

                    // ── Content ────────────────────────────────────────
                    if vm.isLoading {
                        sessionSkeletons
                    } else if filtered.isEmpty {
                        emptyState
                    } else {
                        ScrollView {
                            LazyVStack(spacing: Spacing.sm) {
                                ForEach(filtered) { session in
                                    sessionRow(session)
                                }
                            }
                            .padding(.horizontal, Spacing.lg)
                            .padding(.top, Spacing.md)
                            .padding(.bottom, isEditing ? 120 : 100)
                        }
                        .refreshable { await vm.fetchSessions(status: selectedStatus) }
                    }
                }

                // ── FAB (hidden in edit mode) ───────────────────────────
                if !isEditing {
                    Button { showNewSession = true } label: {
                        HStack(spacing: Spacing.sm) {
                            Image(systemName: "plus")
                                .font(.system(size: 15, weight: .bold))
                            Text("New Session")
                                .font(.dianeLabel)
                        }
                        .foregroundStyle(.white)
                        .padding(.horizontal, Spacing.lg)
                        .padding(.vertical, Spacing.md)
                        .background(LinearGradient.dianePrimary, in: Capsule())
                        .shadow(color: Color.dianePrimary.opacity(0.4), radius: 12, y: 4)
                    }
                    .buttonStyle(.plain)
                    .padding(.bottom, Spacing.xl)
                    .transition(.scale.combined(with: .opacity))
                }

                // ── Bulk action bar (slides up when items selected) ────
                if isEditing && !selectedIDs.isEmpty {
                    bulkActionBar
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .animation(Motion.smooth, value: isEditing)
            .animation(Motion.smooth, value: selectedIDs.isEmpty)
            .navigationBarHidden(true)
            .safeAreaInset(edge: .top, spacing: 0) { DianeTopBar(title: "Sessions") }
            .navigationDestination(for: Session.self) { session in
                ChatView(session: session)
            }
            .sheet(isPresented: $showNewSession) {
                NewSessionSheet { session in activeSession = session }
            }
            .navigationDestination(item: $activeSession) { session in
                ChatView(session: session)
            }
            // ── Confirmation dialogs ───────────────────────────────────
            .confirmationDialog(
                "Delete \(selectedIDs.count) session\(selectedIDs.count == 1 ? "" : "s")?",
                isPresented: Binding(
                    get: { pendingAction == .delete },
                    set: { if !$0 { pendingAction = nil } }
                ),
                titleVisibility: .visible
            ) {
                Button("Delete", role: .destructive) {
                    vm.sessions.removeAll { selectedIDs.contains($0.id) }
                    exitEditMode()
                }
                Button("Cancel", role: .cancel) { pendingAction = nil }
            } message: {
                Text("This action cannot be undone.")
            }
            .confirmationDialog(
                "Archive \(selectedIDs.count) session\(selectedIDs.count == 1 ? "" : "s")?",
                isPresented: Binding(
                    get: { pendingAction == .archive },
                    set: { if !$0 { pendingAction = nil } }
                ),
                titleVisibility: .visible
            ) {
                Button("Archive") {
                    vm.sessions = vm.sessions.map { s in
                        guard selectedIDs.contains(s.id) else { return s }
                        return Session(id: s.id, userId: s.userId, title: s.title,
                                       status: .archived, moodBefore: s.moodBefore,
                                       moodAfter: s.moodAfter, summary: s.summary,
                                       startedAt: s.startedAt, endedAt: s.endedAt,
                                       createdAt: s.createdAt)
                    }
                    exitEditMode()
                }
                Button("Cancel", role: .cancel) { pendingAction = nil }
            }
        }
        .task { await vm.fetchSessions() }
    }

    // MARK: - Row builder

    @ViewBuilder
    private func sessionRow(_ session: Session) -> some View {
        let isSelected = selectedIDs.contains(session.id)

        HStack(spacing: Spacing.md) {

            // Checkbox (edit mode)
            if isEditing {
                Button {
                    withAnimation(Motion.smooth) {
                        if isSelected { selectedIDs.remove(session.id) }
                        else          { selectedIDs.insert(session.id) }
                    }
                } label: {
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 22))
                        .foregroundStyle(isSelected ? Color.dianePrimary : Color.dianeTextSecondary)
                        .animation(Motion.smooth, value: isSelected)
                }
                .buttonStyle(.plain)
            }

            // Row card — tappable only when not editing
            Group {
                if isEditing {
                    SessionRowView(session: session, isSelected: isSelected)
                        .onTapGesture {
                            withAnimation(Motion.smooth) {
                                if isSelected { selectedIDs.remove(session.id) }
                                else          { selectedIDs.insert(session.id) }
                            }
                        }
                } else {
                    NavigationLink(value: session) {
                        SessionRowView(session: session, isSelected: false)
                    }
                    .buttonStyle(.plain)
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            withAnimation(Motion.smooth) {
                                vm.sessions.removeAll { $0.id == session.id }
                            }
                        } label: {
                            Label("Delete", systemImage: "trash.fill")
                        }

                        Button {
                            withAnimation(Motion.smooth) {
                                vm.sessions = vm.sessions.map { s in
                                    guard s.id == session.id else { return s }
                                    return Session(id: s.id, userId: s.userId, title: s.title,
                                                   status: .archived, moodBefore: s.moodBefore,
                                                   moodAfter: s.moodAfter, summary: s.summary,
                                                   startedAt: s.startedAt, endedAt: s.endedAt,
                                                   createdAt: s.createdAt)
                                }
                            }
                        } label: {
                            Label("Archive", systemImage: "archivebox.fill")
                        }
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

                // Archive
                Button {
                    pendingAction = .archive
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: "archivebox.fill")
                            .font(.system(size: 20))
                        Text("Archive")
                            .font(.dianeCaption)
                    }
                    .foregroundStyle(Color.dianeTextSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, Spacing.md)
                    .background(Color.dianeSurface, in: RoundedRectangle(cornerRadius: Radius.sm))
                    .overlay(RoundedRectangle(cornerRadius: Radius.sm)
                        .strokeBorder(Color.dianeBorder, lineWidth: 1))
                }
                .buttonStyle(.plain)

                // Delete
                Button {
                    pendingAction = .delete
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: "trash.fill")
                            .font(.system(size: 20))
                        Text("Delete")
                            .font(.dianeCaption)
                    }
                    .foregroundStyle(Color.dianeError)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, Spacing.md)
                    .background(Color.dianeError.opacity(0.08), in: RoundedRectangle(cornerRadius: Radius.sm))
                    .overlay(RoundedRectangle(cornerRadius: Radius.sm)
                        .strokeBorder(Color.dianeError.opacity(0.25), lineWidth: 1))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, Spacing.lg)
            .padding(.vertical, Spacing.md)
            .background(.ultraThinMaterial)
        }
    }

    // MARK: - Helpers

    private func exitEditMode() {
        withAnimation(Motion.smooth) {
            isEditing = false
            selectedIDs.removeAll()
            pendingAction = nil
        }
    }

    // MARK: - Filter pill

    @ViewBuilder
    private func filterPill(_ filter: (label: String, value: String?)) -> some View {
        let count = filter.value == nil
            ? vm.sessions.count
            : vm.sessions.filter { $0.status.rawValue == filter.value }.count
        let isSelected = selectedStatus == filter.value

        Button {
            selectedStatus = filter.value
            Task { await vm.fetchSessions(status: filter.value) }
        } label: {
            HStack(spacing: 5) {
                Text(filter.label).font(.dianeLabel)
                if count > 0 {
                    Text("\(count)")
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .foregroundStyle(isSelected ? Color.dianePrimary : Color.dianeTextSecondary)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 2)
                        .background(Capsule().fill(isSelected ? .white : Color.dianeBorder))
                }
            }
            .foregroundStyle(isSelected ? .white : Color.dianeTextSecondary)
            .padding(.horizontal, Spacing.lg)
            .padding(.vertical, Spacing.sm)
            .background(
                Capsule()
                    .fill(isSelected ? AnyShapeStyle(LinearGradient.dianePrimary) : AnyShapeStyle(Color.dianeSurface))
                    .overlay(Capsule().strokeBorder(isSelected ? Color.clear : Color.dianeBorder, lineWidth: 1))
            )
        }
        .buttonStyle(.plain)
        .animation(Motion.default, value: isSelected)
    }

    // MARK: - Skeleton

    private var sessionSkeletons: some View {
        ScrollView {
            LazyVStack(spacing: Spacing.sm) {
                ForEach(0..<6, id: \.self) { _ in SessionRowSkeleton() }
            }
            .padding(.horizontal, Spacing.lg)
            .padding(.top, Spacing.md)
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
                     ? "Start a conversation with DIANE\nto begin your wellness journey"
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
                }
                .buttonStyle(.plain)
            }
            Spacer()
        }
        .padding(.horizontal, Spacing.lg)
    }
}

// MARK: - Session Row

struct SessionRowView: View {
    let session: Session
    var isSelected: Bool = false

    private var formattedDate: String {
        let cal = Calendar.current
        if cal.isDateInToday(session.startedAt) {
            let f = DateFormatter(); f.dateFormat = "h:mm a"
            return "Today · \(f.string(from: session.startedAt))"
        } else if cal.isDateInYesterday(session.startedAt) {
            return "Yesterday"
        } else {
            let f = DateFormatter(); f.dateFormat = "MMM d, yyyy"
            return f.string(from: session.startedAt)
        }
    }

    var body: some View {
        HStack(spacing: Spacing.md) {

            // Avatar
            Image("logo-w")
                .resizable()
                .scaledToFill()
                .frame(width: 46, height: 46)
                .clipShape(Circle())
                .overlay(Circle().strokeBorder(
                    isSelected ? Color.dianePrimary : Color.clear, lineWidth: 2))

            // Text
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(session.title ?? "DIANE Session")
                    .font(.dianeSubhead)
                    .foregroundStyle(Color.dianeTextPrimary)
                    .lineLimit(1)

                HStack(spacing: Spacing.xs) {
                    Image(systemName: "clock").font(.system(size: 10))
                        .foregroundStyle(Color.dianeTextPlaceholder)
                    Text(formattedDate).font(.dianeCaption)
                        .foregroundStyle(Color.dianeTextSecondary)
                }

                if let before = session.moodBefore {
                    HStack(spacing: Spacing.xs) {
                        Image(systemName: "heart.fill").font(.system(size: 9))
                            .foregroundStyle(moodColor(for: before))
                        Text("Mood \(before)").font(.dianeCaption)
                            .foregroundStyle(Color.dianeTextSecondary)
                        if let after = session.moodAfter {
                            Image(systemName: "arrow.right").font(.system(size: 9))
                                .foregroundStyle(Color.dianeTextPlaceholder)
                            Text("\(after)").font(.dianeCaption)
                                .foregroundStyle(moodColor(for: after))
                        }
                    }
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: Spacing.sm) {
                StatusPill(status: session.status)
                Image(systemName: "chevron.right")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Color.dianeTextPlaceholder)
            }
        }
        .padding(Spacing.md)
        .background(
            RoundedRectangle(cornerRadius: Radius.lg)
                .fill(isSelected ? Color.dianePrimary.opacity(0.06) : Color.dianeSurface)
                .overlay(RoundedRectangle(cornerRadius: Radius.lg)
                    .strokeBorder(isSelected ? Color.dianePrimary.opacity(0.4) : Color.dianeBorder, lineWidth: isSelected ? 1.5 : 1))
        )
        .dianeElevation(Elevation.low)
        .animation(Motion.smooth, value: isSelected)
    }
}

// MARK: - Session Row Skeleton

struct SessionRowSkeleton: View {
    var body: some View {
        HStack(spacing: Spacing.md) {
            Circle().fill(Color.dianeBorder).frame(width: 46, height: 46)
            VStack(alignment: .leading, spacing: Spacing.xs) {
                RoundedRectangle(cornerRadius: 4).fill(Color.dianeBorder).frame(width: 140, height: 14)
                RoundedRectangle(cornerRadius: 4).fill(Color.dianeBorderSubtle).frame(width: 90, height: 11)
                RoundedRectangle(cornerRadius: 4).fill(Color.dianeBorderSubtle).frame(width: 110, height: 11)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: Spacing.sm) {
                Capsule().fill(Color.dianeBorder).frame(width: 56, height: 20)
                RoundedRectangle(cornerRadius: 2).fill(Color.dianeBorderSubtle).frame(width: 8, height: 12)
            }
        }
        .padding(Spacing.md)
        .background(
            RoundedRectangle(cornerRadius: Radius.lg)
                .fill(Color.dianeSurface)
                .overlay(RoundedRectangle(cornerRadius: Radius.lg)
                    .strokeBorder(Color.dianeBorder, lineWidth: 1))
        )
        .shimmer()
    }
}
