import SwiftUI

struct SessionListView: View {
    @StateObject private var vm = SessionViewModel()
    @State private var selectedStatus: String? = nil

    private let filters: [(label: String, value: String?)] = [
        ("All", nil), ("Active", "active"), ("Closed", "closed"), ("Archived", "archived")
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient.dianeBackground.ignoresSafeArea()

                VStack(spacing: 0) {
                    // Filter Pills
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: Spacing.sm) {
                            ForEach(filters, id: \.label) { filter in
                                DianePill(
                                    label: filter.label,
                                    isSelected: selectedStatus == filter.value
                                ) {
                                    selectedStatus = filter.value
                                    Task { await vm.fetchSessions(status: filter.value) }
                                }
                            }
                        }
                        .padding(.horizontal, Spacing.lg)
                        .padding(.vertical, Spacing.sm)
                    }

                    if vm.isLoading {
                        Spacer()
                        ProgressView().tint(Color.dianeSecondary)
                        Spacer()
                    } else if vm.sessions.isEmpty {
                        Spacer()
                        VStack(spacing: Spacing.sm) {
                            Image(systemName: "bubble.left.and.bubble.right")
                                .font(.system(size: 48))
                                .foregroundStyle(Color.dianeTextSecondary)
                            Text("No sessions yet")
                                .font(.dianeSubhead)
                                .foregroundStyle(Color.dianeTextSecondary)
                        }
                        Spacer()
                    } else {
                        ScrollView {
                            LazyVStack(spacing: Spacing.sm) {
                                ForEach(vm.sessions) { session in
                                    NavigationLink(value: session) {
                                        SessionRowView(session: session)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal, Spacing.lg)
                            .padding(.top, Spacing.sm)
                        }
                    }
                }
            }
            .navigationTitle("Sessions")
            .navigationBarTitleDisplayMode(.large)
            .navigationBarHidden(true)
            .safeAreaInset(edge: .top, spacing: 0) { DianeTopBar(title: "Sessions") }
            .navigationDestination(for: Session.self) { session in
                ChatView(session: session)
            }
        }
        .task { await vm.fetchSessions() }
    }
}

// MARK: - Session Row

struct SessionRowView: View {
    let session: Session

    var body: some View {
        DianeCard {
            HStack {
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    Text(session.title ?? "Session")
                        .font(.dianeSubhead)
                        .foregroundStyle(Color.dianeTextPrimary)
                    Text(session.startedAt, style: .relative)
                        .font(.dianeCaption)
                        .foregroundStyle(Color.dianeTextSecondary)
                }
                Spacer()
                StatusPill(status: session.status)
            }
        }
    }
}
