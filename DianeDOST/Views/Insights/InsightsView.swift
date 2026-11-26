import SwiftUI

// MARK: - InsightsView

struct InsightsView: View {
    @StateObject private var vm = InsightsViewModel()
    @State private var selectedType: InsightType? = nil
    @State private var expandedID: String? = nil
    @State private var tab: InsightsTab = .insights
    @State private var detailInsight: Insight? = nil

    enum InsightsTab { case insights, painPoints }

    private var displayed: [Insight] {
        guard let type = selectedType else { return vm.insights }
        return vm.insights.filter { $0.type == type }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient.dianeBackground.ignoresSafeArea()

                VStack(spacing: 0) {
                    // ── Tab picker ─────────────────────────────────────
                    Picker("", selection: $tab) {
                        Text("Insights").tag(InsightsTab.insights)
                        Text("Pain Points").tag(InsightsTab.painPoints)
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal, Spacing.lg)
                    .padding(.vertical, Spacing.sm)
                    .background(Color.dianeChrome)

                    Rectangle().fill(Color.dianeBorderSubtle).frame(height: 1)

                    if tab == .insights {
                        insightsContent
                    } else {
                        PainPointsView()
                    }
                }
            }
            .navigationBarHidden(true)
            .safeAreaInset(edge: .top, spacing: 0) { DianeTopBar(title: "Insights") }
            .navigationDestination(item: $detailInsight) { insight in
                InsightDetailView(insight: insight) {
                    detailInsight = nil
                    withAnimation(Motion.smooth) { tab = .painPoints }
                }
            }
        }
        .task { await vm.fetchInsights() }
    }

    private var insightsContent: some View {
        ScrollView {
            VStack(spacing: Spacing.xl) {

                // ── Summary hero ───────────────────────────────
                if !vm.insights.isEmpty {
                    InsightsSummaryCard(insights: vm.insights)
                        .padding(.horizontal, Spacing.lg)
                        .padding(.top, Spacing.md)
                }

                // ── Type filter chips ──────────────────────────
                if !vm.insights.isEmpty {
                    typeFilterRow
                }

                // ── Content ────────────────────────────────────
                if vm.isLoading && vm.insights.isEmpty {
                    loadingState
                        .padding(.top, Spacing.md)
                } else if displayed.isEmpty {
                    emptyState
                } else {
                    LazyVStack(spacing: Spacing.sm) {
                        ForEach(displayed) { insight in
                            InsightCard(
                                insight: insight,
                                isExpanded: expandedID == insight.id,
                                onTap: {
                                    withAnimation(Motion.smooth) {
                                        expandedID = expandedID == insight.id ? nil : insight.id
                                    }
                                    if !insight.isRead {
                                        Task { await vm.markRead(id: insight.id) }
                                    }
                                },
                                onAction: {
                                    detailInsight = insight
                                    if !insight.isRead {
                                        Task { await vm.markRead(id: insight.id) }
                                    }
                                }
                            )
                            .padding(.horizontal, Spacing.lg)
                        }
                    }
                }

                Spacer().frame(height: Spacing.xxl)
            }
        }
        .scrollBounceBehavior(.basedOnSize)
        .refreshable { await vm.fetchInsights() }
    }

    // MARK: Type filter row

    private var typeFilterRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Spacing.xs) {
                typeChip(label: "All", icon: "square.grid.2x2", type: nil)
                ForEach(InsightType.allCases, id: \.self) { type in
                    typeChip(label: type.displayName, icon: type.icon, type: type)
                }
            }
            .padding(.horizontal, Spacing.lg)
            .padding(.vertical, Spacing.xs)
        }
    }

    @ViewBuilder
    private func typeChip(label: String, icon: String, type: InsightType?) -> some View {
        let isActive = selectedType == type
        let count = type == nil ? vm.insights.count : vm.insights.filter { $0.type == type }.count
        Button {
            withAnimation(Motion.smooth) { selectedType = type }
        } label: {
            HStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 11, weight: .semibold))
                Text(label)
                    .font(.dianeLabel)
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

    // MARK: Loading state

    private var loadingState: some View {
        VStack(spacing: Spacing.sm) {
            ForEach(0..<4, id: \.self) { _ in
                InsightCardSkeleton()
                    .padding(.horizontal, Spacing.lg)
            }
        }
    }

    // MARK: Empty state

    private var emptyState: some View {
        VStack(spacing: Spacing.lg) {
            ZStack {
                Circle()
                    .fill(Color(hex: "EDE9FF"))
                    .frame(width: 88, height: 88)
                Image(systemName: selectedType == nil ? "sparkles" : (selectedType?.icon ?? "sparkles"))
                    .font(.system(size: 34, weight: .medium))
                    .foregroundStyle(Color(hex: "7B6CF0"))
            }

            VStack(spacing: Spacing.xs) {
                Text(selectedType == nil ? "No insights yet" : "No \(selectedType!.displayName.lowercased()) insights")
                    .font(.dianeSubhead)
                    .foregroundStyle(Color.dianeTextPrimary)
                Text(selectedType == nil
                     ? "Diane analyses your sessions and mood logs\nto surface personalised insights over time."
                     : "No insights of this type have been generated yet.\nKeep engaging with Diane to unlock more.")
                    .font(.dianeCaption)
                    .foregroundStyle(Color.dianeTextSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(3)
            }

            if selectedType != nil {
                Button { withAnimation(Motion.smooth) { selectedType = nil } } label: {
                    HStack(spacing: Spacing.xs) {
                        Text("View all insights")
                            .font(.dianeLabel)
                        Image(systemName: "arrow.right")
                            .font(.system(size: 10, weight: .semibold))
                    }
                    .foregroundStyle(Color(hex: "7B6CF0"))
                    .padding(.horizontal, Spacing.lg)
                    .padding(.vertical, Spacing.sm)
                    .background(Capsule().strokeBorder(Color(hex: "7B6CF0").opacity(0.4), lineWidth: 1))
                }
                .buttonStyle(.plain)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Spacing.xxl)
        .padding(.horizontal, Spacing.lg)
    }
}

// MARK: - Summary Hero Card

private struct InsightsSummaryCard: View {
    let insights: [Insight]

    private var unread: Int { insights.filter { !$0.isRead }.count }
    private var patternCount: Int { insights.filter { $0.type == .pattern }.count }
    private var milestoneCount: Int { insights.filter { $0.type == .milestone }.count }
    private var avgConfidence: Double {
        guard !insights.isEmpty else { return 0 }
        return insights.map(\.confidence).reduce(0, +) / Double(insights.count)
    }

    var body: some View {
        VStack(spacing: Spacing.md) {

            // ── Top row (open layout, no card) ─────────────────────────
            HStack(alignment: .center, spacing: Spacing.md) {
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    HStack(spacing: Spacing.xs) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Color.dianePrimary)
                        Text("Your Insights")
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            .tracking(1.2)
                            .foregroundStyle(Color.dianePrimary)
                            .textCase(.uppercase)
                    }
                    Text("Personalised analysis from your sessions and mood patterns.")
                        .font(.dianeBodySmall)
                        .foregroundStyle(Color.dianeTextSecondary)
                        .lineSpacing(2)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: Spacing.sm)

                if unread > 0 {
                    VStack(spacing: 2) {
                        Text("\(unread)")
                            .font(.system(size: 26, weight: .bold, design: .rounded))
                            .foregroundStyle(Color.dianePrimary)
                        Text("unread")
                            .font(.dianeCaption)
                            .foregroundStyle(Color.dianeTextSecondary)
                    }
                    .accessibilityElement(children: .combine)
                }
            }

            // ── Stats row, hairlines only ──────────────────────────────
            HStack(spacing: 0) {
                summaryCell(value: "\(insights.count)", label: "Total")
                divider
                summaryCell(value: "\(patternCount)", label: "Patterns")
                divider
                summaryCell(value: "\(milestoneCount)", label: "Milestones")
                divider
                summaryCell(value: "\(Int(avgConfidence * 100))%", label: "Confidence")
            }
            .padding(.vertical, Spacing.xs)
            .overlay(alignment: .top) { Rectangle().fill(Color.dianeBorderSubtle).frame(height: 1) }
            .overlay(alignment: .bottom) { Rectangle().fill(Color.dianeBorderSubtle).frame(height: 1) }
        }
    }

    private func summaryCell(value: String, label: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.system(size: 17, weight: .bold, design: .rounded))
                .foregroundStyle(Color.dianeTextPrimary)
            Text(label)
                .font(.dianeCaption)
                .foregroundStyle(Color.dianeTextSecondary)
        }
        .frame(maxWidth: .infinity)
    }

    private var divider: some View {
        Rectangle()
            .fill(Color.dianeBorderSubtle)
            .frame(width: 1, height: 28)
    }
}

// MARK: - Insight Card

struct InsightCard: View {
    let insight: Insight
    let isExpanded: Bool
    let onTap: () -> Void
    var onAction: () -> Void = {}

    private var config: (icon: String, label: String, color: Color, actionLabel: String, actionIcon: String) {
        switch insight.type {
        case .pattern:
            return ("waveform.path.ecg", "Pattern", Color(hex: "3A7FC1"), "Explore Pattern", "arrow.right.circle")
        case .recommendation:
            return ("lightbulb.fill", "Recommendation", Color(hex: "C98A1A"), "Apply This", "checkmark.circle")
        case .warning:
            return ("exclamationmark.triangle.fill", "Attention Needed", Color(hex: "E5534B"), "Address This", "shield.fill")
        case .milestone:
            return ("star.fill", "Milestone", Color(hex: "3DAD78"), "Celebrate", "hands.sparkles.fill")
        }
    }

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 0) {

                // ── Main row ───────────────────────────────────────────
                HStack(alignment: .top, spacing: Spacing.md) {

                    // Icon badge
                    ZStack {
                        RoundedRectangle(cornerRadius: Radius.sm)
                            .fill(config.color.opacity(insight.isRead ? 0.07 : 0.13))
                            .frame(width: 46, height: 46)
                        Image(systemName: config.icon)
                            .font(.system(size: 19, weight: .medium))
                            .foregroundStyle(config.color.opacity(insight.isRead ? 0.6 : 1.0))
                    }

                    VStack(alignment: .leading, spacing: Spacing.xs) {

                        // Header row
                        HStack(alignment: .center, spacing: Spacing.xs) {
                            Text(config.label.uppercased())
                                .font(.system(size: 9, weight: .bold, design: .rounded))
                                .tracking(1)
                                .foregroundStyle(config.color.opacity(insight.isRead ? 0.6 : 1.0))
                                .padding(.horizontal, Spacing.sm)
                                .padding(.vertical, 3)
                                .background(config.color.opacity(insight.isRead ? 0.06 : 0.10), in: Capsule())

                            Spacer()

                            if !insight.isRead {
                                HStack(spacing: 4) {
                                    Circle()
                                        .fill(Color.dianePrimary)
                                        .frame(width: 6, height: 6)
                                    Text("New")
                                        .font(.system(size: 9, weight: .bold, design: .rounded))
                                        .foregroundStyle(Color.dianePrimary)
                                }
                                .padding(.horizontal, 7)
                                .padding(.vertical, 3)
                                .background(Color.dianePrimary.opacity(0.10), in: Capsule())
                            }

                            Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(Color.dianeTextPlaceholder)
                                .animation(Motion.smooth, value: isExpanded)
                        }

                        // Content — truncated when collapsed
                        Text(insight.content)
                            .font(.dianeBody)
                            .foregroundStyle(insight.isRead ? Color.dianeTextSecondary : Color.dianeTextPrimary)
                            .multilineTextAlignment(.leading)
                            .lineLimit(isExpanded ? nil : 2)
                            .fixedSize(horizontal: false, vertical: true)
                            .animation(Motion.smooth, value: isExpanded)

                        // Footer
                        HStack(spacing: Spacing.xs) {
                            Image(systemName: "clock")
                                .font(.system(size: 10))
                            Text(insight.createdAt, style: .relative)
                                .font(.dianeCaption)

                            Spacer()

                            ConfidenceBadge(confidence: insight.confidence, color: config.color)
                        }
                        .foregroundStyle(Color.dianeTextSecondary)
                    }
                }
                .padding(Spacing.md)

                // ── Expanded detail ────────────────────────────────────
                if isExpanded {
                    VStack(spacing: 0) {
                        Rectangle()
                            .fill(Color.dianeBorderSubtle)
                            .frame(height: 1)
                            .padding(.horizontal, Spacing.md)

                        HStack(spacing: Spacing.sm) {
                            // What this means
                            VStack(alignment: .leading, spacing: Spacing.xs) {
                                Text("What this means")
                                    .font(.dianeCaption)
                                    .foregroundStyle(Color.dianeTextSecondary)
                                    .textCase(.uppercase)
                                    .tracking(0.6)
                                Text(insight.type.explanationText)
                                    .font(.dianeBodySmall)
                                    .foregroundStyle(Color.dianeTextSecondary)
                                    .lineSpacing(3)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)

                            // Action button
                            Button(action: onAction) {
                                VStack(spacing: Spacing.xs) {
                                    Image(systemName: config.actionIcon)
                                        .font(.system(size: 18, weight: .medium))
                                        .foregroundStyle(config.color)
                                    Text(config.actionLabel)
                                        .font(.system(size: 9, weight: .semibold, design: .rounded))
                                        .foregroundStyle(config.color)
                                        .multilineTextAlignment(.center)
                                }
                                .frame(width: 72)
                                .padding(.vertical, Spacing.sm)
                                .background(config.color.opacity(0.08), in: RoundedRectangle(cornerRadius: Radius.sm))
                                .overlay(RoundedRectangle(cornerRadius: Radius.sm)
                                    .strokeBorder(config.color.opacity(0.20), lineWidth: 1))
                            } 
                            .buttonStyle(.plain)
                            .accessibilityLabel(config.actionLabel)
                        }
                        .padding(.horizontal, Spacing.md)
                        .padding(.vertical, Spacing.md)
                    }
                    .transition(.opacity.combined(with: .move(edge: .top)))
                }
            }
            .background(
                RoundedRectangle(cornerRadius: Radius.lg)
                    .fill(Color.dianeSurface)
                    .overlay(
                        RoundedRectangle(cornerRadius: Radius.lg)
                            .strokeBorder(
                                isExpanded
                                    ? config.color.opacity(0.45)
                                    : (insight.isRead ? Color.dianeBorder : config.color.opacity(0.30)),
                                lineWidth: (isExpanded || !insight.isRead) ? 1.5 : 1
                            )
                    )
            )
            .dianeElevation(isExpanded ? Elevation.mid : Elevation.low)
            .opacity(insight.isRead && !isExpanded ? 0.70 : 1.0)
        }
        .buttonStyle(.plain)
        .animation(Motion.smooth, value: isExpanded)
    }
}

// MARK: - Confidence Badge

struct ConfidenceBadge: View {
    let confidence: Double
    var color: Color = Color.dianeTextSecondary

    private var label: String {
        switch confidence {
        case 0.85...: return "High confidence"
        case 0.60..<0.85: return "Moderate"
        default: return "Low confidence"
        }
    }

    private var dotColor: Color {
        switch confidence {
        case 0.85...: return .dianeSuccess
        case 0.60..<0.85: return .dianeWarning
        default: return .dianeError
        }
    }

    var body: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(dotColor)
                .frame(width: 5, height: 5)
            Text(label)
                .font(.system(size: 9, weight: .medium, design: .rounded))
                .foregroundStyle(Color.dianeTextSecondary)
        }
        .padding(.horizontal, Spacing.sm)
        .padding(.vertical, 3)
        .background(Color.dianeBorderSubtle, in: Capsule())
    }
}

// MARK: - Skeleton

private struct InsightCardSkeleton: View {
    var body: some View {
        HStack(alignment: .top, spacing: Spacing.md) {
            RoundedRectangle(cornerRadius: Radius.sm)
                .fill(Color.dianeBorder)
                .frame(width: 46, height: 46)

            VStack(alignment: .leading, spacing: Spacing.sm) {
                HStack {
                    Capsule().fill(Color.dianeBorder).frame(width: 88, height: 14)
                    Spacer()
                    Capsule().fill(Color.dianeBorder).frame(width: 44, height: 14)
                }
                RoundedRectangle(cornerRadius: 4).fill(Color.dianeBorderSubtle).frame(height: 13)
                RoundedRectangle(cornerRadius: 4).fill(Color.dianeBorderSubtle).frame(width: 220, height: 13)
                HStack {
                    Capsule().fill(Color.dianeBorder).frame(width: 64, height: 11)
                    Spacer()
                    Capsule().fill(Color.dianeBorder).frame(width: 96, height: 11)
                }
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

// MARK: - InsightType extensions

extension InsightType: CaseIterable {
    public static var allCases: [InsightType] { [.pattern, .recommendation, .warning, .milestone] }

    var displayName: String {
        switch self {
        case .pattern:        return "Patterns"
        case .recommendation: return "Recommendations"
        case .warning:        return "Attention"
        case .milestone:      return "Milestones"
        }
    }

    var icon: String {
        switch self {
        case .pattern:        return "waveform.path.ecg"
        case .recommendation: return "lightbulb.fill"
        case .warning:        return "exclamationmark.triangle.fill"
        case .milestone:      return "star.fill"
        }
    }

    var explanationText: String {
        switch self {
        case .pattern:
            return "Diane detected a recurring behavioural or emotional pattern across your recent sessions. Understanding this pattern can help you make more intentional choices."
        case .recommendation:
            return "Based on your progress and session history, Diane is suggesting a specific action or practice that may support your mental wellness goals."
        case .warning:
            return "Diane has identified something that may need your attention. This is not a diagnosis — it's a prompt to reflect or speak with a professional if needed."
        case .milestone:
            return "You've reached a meaningful point in your wellness journey. Milestones reflect consistent effort and positive growth over time."
        }
    }
}

// MARK: - InsightType presentation

extension InsightType {
    var accentColor: Color {
        switch self {
        case .pattern:        return Color(hex: "3A7FC1")
        case .recommendation: return Color(hex: "C98A1A")
        case .warning:        return Color(hex: "E5534B")
        case .milestone:      return Color(hex: "3DAD78")
        }
    }

    var singularName: String {
        switch self {
        case .pattern:        return "Pattern"
        case .recommendation: return "Recommendation"
        case .warning:        return "Attention Needed"
        case .milestone:      return "Milestone"
        }
    }
}

// MARK: - Insight Detail

struct InsightDetailView: View {
    let insight: Insight
    let onShowPainPoints: () -> Void

    @State private var showSession = false

    private var color: Color { insight.type.accentColor }

    var body: some View {
        ZStack {
            LinearGradient.dianeBackground.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.xl) {

                    // Header: icon, type, time
                    HStack(spacing: Spacing.md) {
                        ZStack {
                            RoundedRectangle(cornerRadius: Radius.md)
                                .fill(color.opacity(0.13))
                                .frame(width: 52, height: 52)
                            Image(systemName: insight.type.icon)
                                .font(.system(size: 22, weight: .medium))
                                .foregroundStyle(color)
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text(insight.type.singularName)
                                .font(.dianeHeadline)
                                .foregroundStyle(Color.dianeTextPrimary)
                            Text(insight.createdAt, format: .dateTime.month(.wide).day().year())
                                .font(.dianeCaption)
                                .foregroundStyle(Color.dianeTextSecondary)
                        }
                        Spacer()
                    }

                    // Full insight text
                    Text(insight.content)
                        .font(.dianeBody)
                        .foregroundStyle(Color.dianeTextPrimary)
                        .lineSpacing(4)
                        .fixedSize(horizontal: false, vertical: true)

                    ConfidenceBadge(confidence: insight.confidence, color: color)

                    Rectangle().fill(Color.dianeBorderSubtle).frame(height: 1)

                    // What this means
                    VStack(alignment: .leading, spacing: Spacing.sm) {
                        Text("What this means")
                            .font(.dianeLabel)
                            .foregroundStyle(Color.dianeTextSecondary)
                            .textCase(.uppercase)
                            .tracking(0.8)
                        Text(insight.type.explanationText)
                            .font(.dianeBody)
                            .foregroundStyle(Color.dianeTextSecondary)
                            .lineSpacing(4)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    // Next steps
                    VStack(spacing: Spacing.sm) {
                        if insight.type == .pattern {
                            actionRow(icon: "waveform.path.ecg",
                                      title: "See related pain points",
                                      subtitle: "Recurring themes across your sessions",
                                      action: onShowPainPoints)
                        }
                        if insight.sessionId != nil {
                            actionRow(icon: "bubble.left.and.bubble.right.fill",
                                      title: "Open source session",
                                      subtitle: "The conversation this came from") {
                                showSession = true
                            }
                        }
                    }
                }
                .padding(Spacing.lg)
            }
        }
        .navigationTitle(insight.type.singularName)
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $showSession) {
            if let id = insight.sessionId { ReminderSessionLoader(sessionId: id) }
        }
    }

    private func actionRow(icon: String, title: String, subtitle: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: Spacing.md) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(color)
                    .frame(width: 36, height: 36)
                    .background(color.opacity(0.12), in: RoundedRectangle(cornerRadius: Radius.sm))
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.dianeSubhead)
                        .foregroundStyle(Color.dianeTextPrimary)
                    Text(subtitle)
                        .font(.dianeCaption)
                        .foregroundStyle(Color.dianeTextSecondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Color.dianeTextPlaceholder)
            }
            .padding(.vertical, Spacing.sm)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
