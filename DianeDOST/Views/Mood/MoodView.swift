import SwiftUI
import Charts

// MARK: - Mood metadata

private struct MoodMeta {
    let emoji: String
    let label: String
    let color: Color
}

private func moodMeta(for score: Int) -> MoodMeta {
    switch score {
    case 1...2:  return .init(emoji: "😢", label: "Very Low",  color: Color.dianeError)
    case 3...4:  return .init(emoji: "😔", label: "Low",       color: Color.dianeWarning)
    case 5...6:  return .init(emoji: "😐", label: "Neutral",   color: Color.dianeInfo)
    case 7...8:  return .init(emoji: "🙂", label: "Good",      color: Color.dianeSuccess)
    case 9...10: return .init(emoji: "😄", label: "Great",     color: Color.dianeSuccess)
    default:     return .init(emoji: "😐", label: "Neutral",   color: Color.dianeInfo)
    }
}

// MARK: - MoodView

struct MoodView: View {
    @StateObject private var vm = MoodViewModel()
    @State private var showLogSheet = false
    @State private var chartRange = 7

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                LinearGradient.dianeBackground.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: Spacing.xl) {

                        // ── Hero mood card ─────────────────────────────
                        MoodHeroCard(trend: vm.trend, onLog: { showLogSheet = true })
                            .padding(.horizontal, Layout.screenMargin)
                            .redacted(reason: vm.hasLoaded ? [] : .placeholder)

                        // ── Offline ────────────────────────────────────
                        if vm.hasLoaded && vm.fetchFailed && vm.history.isEmpty {
                            DianeStateView(
                                icon: "wifi.exclamationmark",
                                tint: Color.dianeWarning,
                                title: "Can't load your mood history",
                                message: "We couldn't reach the server. Check your connection and try again.",
                                actionTitle: "Try again",
                                actionIcon: "arrow.clockwise"
                            ) { Task { await vm.fetchHistory() } }
                            .padding(.top, Spacing.lg)
                        }

                        // ── Chart ──────────────────────────────────────
                        if vm.history.count > 1 {
                            MoodChartCard(history: vm.history, range: $chartRange)
                                .padding(.horizontal, Spacing.lg)
                        }

                        // ── Recent logs ────────────────────────────────
                        if !vm.history.isEmpty {
                            MoodHistorySection(logs: vm.history)
                        }

                        Spacer().frame(height: 100)
                    }
                    .padding(.top, Spacing.md)
                }
                .scrollBounceBehavior(.basedOnSize)
                .refreshable { await vm.fetchHistory() }

                // ── FAB ────────────────────────────────────────────────
                Button { showLogSheet = true } label: {
                    Label("Log Mood", systemImage: "plus")
                        .font(.dianeLabel)
                        .foregroundStyle(Color.dianeOnPrimary)
                        .padding(.horizontal, Spacing.xl)
                        .frame(minHeight: 52)
                        .background(LinearGradient.dianePrimary, in: Capsule())
                        .dianeElevation(Elevation.action)
                        .contentShape(Capsule())
                }
                .buttonStyle(DianePressStyle())
                .padding(.bottom, Spacing.xl)
            }
            .navigationBarHidden(true)
            .safeAreaInset(edge: .top, spacing: 0) { DianeTopBar(title: "Mood") }
            .sheet(isPresented: $showLogSheet) {
                LogMoodSheet(vm: vm)
                    .presentationCornerRadius(Radius.xl)
            }
        }
        .task { await vm.fetchHistory() }
    }
}

// MARK: - Hero Card

private struct MoodHeroCard: View {
    let trend: MoodTrend?
    let onLog: () -> Void

    @ScaledMetric(relativeTo: .largeTitle) private var heroEmoji: CGFloat = 56
    @ScaledMetric(relativeTo: .body) private var ringSize: CGFloat = 104
    private var avg: Double { trend?.average ?? 0 }
    private var meta: MoodMeta { moodMeta(for: Int(avg.rounded())) }
    private var trimValue: CGFloat { min(max(avg / 10.0, 0), 1) }

    var body: some View {
        VStack(spacing: Spacing.lg) {

            // ── Score + arc (open layout, no card) ─────────────────────
            HStack(alignment: .center, spacing: Spacing.lg) {

                VStack(alignment: .leading, spacing: Spacing.sm) {
                    Text(trend != nil ? meta.emoji : "✨")
                        .font(.system(size: heroEmoji))
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(trend?.average != nil ? meta.label : "No data yet")
                            .font(.dianeHeadline)
                            .foregroundStyle(Color.dianeTextPrimary)
                        Text(trend != nil ? "Last \(trend!.days) days average" : "Log your first mood")
                            .font(.dianeCaption)
                            .foregroundStyle(Color.dianeTextSecondary)
                    }
                }

                Spacer()

                ZStack {
                    Circle()
                        .stroke(Color.dianeBorderSubtle, lineWidth: 10)
                    Circle()
                        .trim(from: 0, to: trimValue)
                        .stroke(meta.color, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .dianeAnimation(Motion.smooth, value: avg)

                    VStack(spacing: 0) {
                        Text(trend?.average != nil ? String(format: "%.1f", avg) : "–")
                            .font(.dianeSubhead.weight(.bold))
                            .foregroundStyle(meta.color)
                        Text("/ 10")
                            .font(.dianeCaption.weight(.medium))
                            .foregroundStyle(Color.dianeTextSecondary)
                    }
                }
                .frame(width: ringSize, height: ringSize)
                .accessibilityHidden(true)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(trend?.average != nil
                ? "\(meta.label), average \(String(format: "%.1f", avg)) out of 10"
                : "No mood data yet")

            // ── Stats row, separated by hairlines only ─────────────────
            HStack(spacing: 0) {
                statCell(label: "Logs", value: trend != nil ? "\(trend!.total)" : "0")
                dividerLine
                statCell(label: "Streak", value: trend != nil ? "\(trend!.streak)d" : "0d")
                dividerLine
                statCell(label: "Best", value: trend?.best != nil ? "\(trend!.best!)/10" : "–")
            }
            .padding(.vertical, Spacing.xs)
            .overlay(alignment: .top) { Rectangle().fill(Color.dianeBorderSubtle).frame(height: 1) }
            .overlay(alignment: .bottom) { Rectangle().fill(Color.dianeBorderSubtle).frame(height: 1) }
        }
    }

    private func statCell(label: String, value: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.dianeSubhead.weight(.bold))
                .foregroundStyle(Color.dianeTextPrimary)
            Text(label)
                .font(.dianeCaption)
                .foregroundStyle(Color.dianeTextSecondary)
        }
        .frame(maxWidth: .infinity)
    }

    private var dividerLine: some View {
        Rectangle()
            .fill(Color.dianeBorderSubtle)
            .frame(width: 1, height: 32)
    }
}

// MARK: - Chart Card

private struct MoodChartCard: View {
    let history: [MoodLog]
    @Binding var range: Int

    private let ranges = [7, 14, 30]

    private var chartData: [MoodLog] {
        Array(history.prefix(range).reversed())
    }

    private var chartSummary: String {
        let scores = chartData.map(\.score)
        guard let lo = scores.min(), let hi = scores.max(), let last = scores.last else { return "No data" }
        return "\(scores.count) logs. Lowest \(lo), highest \(hi), latest \(last) out of 10."
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {

            // Header
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Mood Trend")
                        .font(.dianeSubhead)
                        .foregroundStyle(Color.dianeTextPrimary)
                    Text("Your emotional journey over time")
                        .font(.dianeCaption)
                        .foregroundStyle(Color.dianeTextSecondary)
                }
                Spacer()
                Picker("Range", selection: $range) {
                    ForEach(ranges, id: \.self) { Text("\($0)d").tag($0) }
                }
                .pickerStyle(.segmented)
                .frame(width: 150)
            }

            // Chart
            Chart(chartData, id: \.id) { log in
                LineMark(
                    x: .value("Date", log.loggedAt),
                    y: .value("Mood", log.score)
                )
                .foregroundStyle(LinearGradient.dianePrimary)
                .interpolationMethod(.catmullRom)
                .lineStyle(StrokeStyle(lineWidth: 2.5))

                AreaMark(
                    x: .value("Date", log.loggedAt),
                    y: .value("Mood", log.score)
                )
                .foregroundStyle(LinearGradient.dianeChartFill)
                .interpolationMethod(.catmullRom)

                PointMark(
                    x: .value("Date", log.loggedAt),
                    y: .value("Mood", log.score)
                )
                .foregroundStyle(Color.dianePrimary)
                .symbolSize(30)
            }
            .chartYScale(domain: 1...10)
            .chartYAxis {
                AxisMarks(values: [1, 5, 10]) { val in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [4]))
                        .foregroundStyle(Color.dianeBorderSubtle)
                    AxisValueLabel {
                        if let v = val.as(Int.self) {
                            Text("\(v)")
                                .font(.dianeCaption)
                                .foregroundStyle(Color.dianeTextSecondary)
                        }
                    }
                }
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .day, count: range > 14 ? 7 : 3)) { _ in
                    AxisValueLabel(format: .dateTime.month(.abbreviated).day())
                        .font(.dianeCaption)
                        .foregroundStyle(Color.dianeTextSecondary)
                }
            }
            .frame(height: 160)
            .dianeAnimation(Motion.smooth, value: range)
            .accessibilityLabel("Mood trend chart")
            .accessibilityValue(chartSummary)
        }
        .padding(Spacing.lg)
        .dianeCardStyle()
    }
}

// MARK: - History Section

private struct MoodHistorySection: View {
    let logs: [MoodLog]

    // Group logs by calendar day
    private var grouped: [(key: Date, logs: [MoodLog])] {
        let cal = Calendar.current
        let dict = Dictionary(grouping: logs.prefix(20)) { log in
            cal.startOfDay(for: log.loggedAt)
        }
        return dict.sorted { $0.key > $1.key }.map { (key: $0.key, logs: $0.value) }
    }

    private func dayLabel(_ date: Date) -> String {
        let cal = Calendar.current
        if cal.isDateInToday(date)     { return "Today" }
        if cal.isDateInYesterday(date) { return "Yesterday" }
        return date.formatted(.dateTime.weekday(.wide).month(.abbreviated).day())
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Text("Recent Logs")
                .font(.dianeSubhead)
                .foregroundStyle(Color.dianeTextPrimary)
                .padding(.horizontal, Spacing.lg)

            ForEach(grouped, id: \.key) { group in
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    // Day header
                    Text(dayLabel(group.key))
                        .font(.dianeLabel)
                        .foregroundStyle(Color.dianeTextSecondary)
                        .textCase(.uppercase)
                        .tracking(0.8)
                        .padding(.horizontal, Spacing.lg)

                    ForEach(group.logs) { log in
                        MoodLogRow(log: log)
                            .padding(.horizontal, Spacing.lg)
                    }
                }
            }
        }
    }
}

// MARK: - Mood Log Row

struct MoodLogRow: View {
    let log: MoodLog
    @ScaledMetric(relativeTo: .title2) private var rowEmoji: CGFloat = 24

    private var meta: MoodMeta { moodMeta(for: log.score) }

    private var timeString: String {
        log.loggedAt.formatted(date: .omitted, time: .shortened)
    }

    var body: some View {
        HStack(spacing: Spacing.md) {

            // Emoji badge
            ZStack {
                RoundedRectangle.diane(Radius.sm)
                    .fill(meta.color.opacity(0.12))
                    .frame(width: 46, height: 46)
                Text(meta.emoji)
                    .font(.system(size: rowEmoji))
            }

            // Content
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: Spacing.xs) {
                    Text(meta.label)
                        .font(.dianeSubhead)
                        .foregroundStyle(Color.dianeTextPrimary)
                    Text("· \(log.score)/10")
                        .font(.dianeCaption)
                        .foregroundStyle(meta.color)
                }

                if let note = log.note, !note.isEmpty {
                    Text(note)
                        .font(.dianeCaption)
                        .foregroundStyle(Color.dianeTextSecondary)
                        .lineLimit(2)
                }

                if !log.tags.isEmpty {
                    HStack(spacing: 4) {
                        ForEach(log.tags.prefix(3), id: \.self) { tag in
                            Text(tag)
                                .font(.dianeCaption.weight(.medium))
                                .foregroundStyle(Color.dianePrimary)
                                .padding(.horizontal, Spacing.xs)
                                .padding(.vertical, 2)
                                .background(Color.dianePrimary.opacity(0.10), in: Capsule())
                        }
                    }
                }
            }

            Spacer()

            Text(timeString)
                .font(.dianeCaption)
                .foregroundStyle(Color.dianeTextSecondary)
        }
        .padding(Spacing.md)
        .dianeCardStyle()
    }
}

// MARK: - Log Mood Sheet

struct LogMoodSheet: View {
    @ScaledMetric(relativeTo: .largeTitle) private var sheetEmoji: CGFloat = 64
    @ObservedObject var vm: MoodViewModel
    var initialScore: Int = 5
    @Environment(\.dismiss) var dismiss

    @State private var score: Int = 5
    @State private var note = ""
    @State private var tags: [String] = []

    private let suggestedTags = [
        ("calm", "🌿"), ("anxious", "😰"), ("productive", "⚡️"),
        ("tired", "😴"), ("happy", "😊"), ("sad", "😢"),
        ("focused", "🎯"), ("overwhelmed", "🌊"), ("grateful", "🙏"), ("hopeful", "✨")
    ]

    private var meta: MoodMeta { moodMeta(for: score) }

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient.dianeBackground.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: Spacing.xl) {

                        // ── Emoji + label hero ─────────────────────────
                        VStack(spacing: Spacing.sm) {
                            Text(meta.emoji)
                                .font(.system(size: sheetEmoji))
                                .contentTransition(.symbolEffect(.replace))
                                .dianeAnimation(Motion.bounce, value: score)

                            Text(meta.label)
                                .font(.dianeHeadline)
                                .foregroundStyle(meta.color)
                                .contentTransition(.numericText())
                                .dianeAnimation(Motion.smooth, value: score)

                            Text("Score: \(score) / 10")
                                .font(.dianeCaption)
                                .foregroundStyle(Color.dianeTextSecondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, Spacing.md)

                        // ── Score stepper row ──────────────────────────
                        HStack(spacing: Spacing.lg) {
                            Button {
                                withAnimation(Motion.bounce) { if score > 1 { score -= 1 } }
                            } label: {
                                Image(systemName: "minus")
                                    .font(.dianeSubhead.weight(.bold))
                                    .foregroundStyle(score > 1 ? Color.dianeTextPrimary : Color.dianeTextDisabled)
                                    .frame(width: 44, height: 44)
                                    .background(Color.dianeSurface, in: RoundedRectangle.diane(Radius.sm))
                                    .overlay(RoundedRectangle.diane(Radius.sm)
                                        .strokeBorder(Color.dianeBorder, lineWidth: 1))
                                    .frame(minWidth: Layout.minTapTarget, minHeight: Layout.minTapTarget)
                            }
                            .buttonStyle(DianePressStyle())
                            .disabled(score <= 1)

                            // Score dots
                            HStack(spacing: 6) {
                                ForEach(1...10, id: \.self) { i in
                                    Circle()
                                        .fill(i <= score ? meta.color : Color.dianeBorder)
                                        .frame(width: i == score ? 10 : 7, height: i == score ? 10 : 7)
                                        .dianeAnimation(Motion.smooth, value: score)
                                }
                            }

                            Button {
                                withAnimation(Motion.bounce) { if score < 10 { score += 1 } }
                            } label: {
                                Image(systemName: "plus")
                                    .font(.dianeSubhead.weight(.bold))
                                    .foregroundStyle(score < 10 ? Color.dianeTextPrimary : Color.dianeTextDisabled)
                                    .frame(width: 44, height: 44)
                                    .background(Color.dianeSurface, in: RoundedRectangle.diane(Radius.sm))
                                    .overlay(RoundedRectangle.diane(Radius.sm)
                                        .strokeBorder(Color.dianeBorder, lineWidth: 1))
                                    .frame(minWidth: Layout.minTapTarget, minHeight: Layout.minTapTarget)
                            }
                            .buttonStyle(DianePressStyle())
                            .disabled(score >= 10)
                        }
                        .padding(.horizontal, Spacing.lg)
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel("Mood score")
                        .accessibilityValue("\(score) out of 10, \(meta.label)")
                        .accessibilityAdjustableAction { direction in
                            switch direction {
                            case .increment: if score < 10 { score += 1 }
                            case .decrement: if score > 1 { score -= 1 }
                            @unknown default: break
                            }
                        }

                        // ── Tags ───────────────────────────────────────
                        VStack(alignment: .leading, spacing: Spacing.sm) {
                            HStack {
                                Text("How does it feel?")
                                    .font(.dianeSubhead)
                                    .foregroundStyle(Color.dianeTextPrimary)
                                Spacer()
                                if !tags.isEmpty {
                                    Text("\(tags.count) selected")
                                        .font(.dianeCaption)
                                        .foregroundStyle(Color.dianePrimary)
                                }
                            }
                            .padding(.horizontal, Spacing.lg)

                            let columns = [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())]
                            LazyVGrid(columns: columns, spacing: Spacing.sm) {
                                ForEach(suggestedTags, id: \.0) { tag, emoji in
                                    let selected = tags.contains(tag)
                                    Button {
                                        withAnimation(Motion.smooth) {
                                            if selected { tags.removeAll { $0 == tag } }
                                            else { tags.append(tag) }
                                        }
                                    } label: {
                                        HStack(spacing: Spacing.xs) {
                                            Text(emoji)
                                                .font(.dianeBodySmall)
                                                .accessibilityHidden(true)
                                            Text(tag)
                                                .font(.dianeCaption)
                                                .lineLimit(1)
                                        }
                                        .foregroundStyle(selected ? Color.dianeTextPrimary : Color.dianeTextSecondary)
                                        .frame(maxWidth: .infinity, minHeight: Layout.minTapTarget)
                                        .background(
                                            selected ? meta.color.opacity(0.16) : Color.dianeSurface,
                                            in: RoundedRectangle.diane(Radius.sm)
                                        )
                                        .overlay(
                                            RoundedRectangle.diane(Radius.sm)
                                                .strokeBorder(
                                                    selected ? meta.color : Color.dianeBorder,
                                                    lineWidth: selected ? 2 : 1
                                                )
                                        )
                                        .contentShape(RoundedRectangle.diane(Radius.sm))
                                    }
                                    .buttonStyle(DianePressStyle())
                                    .accessibilityAddTraits(selected ? .isSelected : [])
                                    .dianeAnimation(Motion.smooth, value: selected)
                                }
                            }
                            .padding(.horizontal, Spacing.lg)
                        }

                        // ── Note ───────────────────────────────────────
                        VStack(alignment: .leading, spacing: Spacing.sm) {
                            Text("Add a note")
                                .font(.dianeSubhead)
                                .foregroundStyle(Color.dianeTextPrimary)
                                .padding(.horizontal, Spacing.lg)

                            ZStack(alignment: .topLeading) {
                                if note.isEmpty {
                                    Text("What's on your mind? (optional)")
                                        .font(.dianeBody)
                                        .foregroundStyle(Color.dianeTextSecondary)
                                        .padding(.horizontal, 5)
                                        .padding(.vertical, 8)
                                        .allowsHitTesting(false)
                                }
                                TextEditor(text: $note)
                                    .accessibilityLabel("Note")
                                    .tint(Color.dianePrimary)
                                    .font(.dianeBody)
                                    .foregroundStyle(Color.dianeTextPrimary)
                                    .scrollContentBackground(.hidden)
                                    .frame(minHeight: 80, maxHeight: 140)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .padding(Spacing.md)
                            .dianeCardStyle(radius: Radius.md, elevation: Elevation.low)
                            .padding(.horizontal, Spacing.lg)
                        }

                        if let error = vm.errorMessage {
                            DianeErrorBanner(message: error)
                                .padding(.horizontal, Spacing.lg)
                        }

                        // ── Save ───────────────────────────────────────
                        DianePrimaryButton("Save Mood", isLoading: vm.isLoading) {
                            Task {
                                await vm.logMood(score: score, note: note.isEmpty ? nil : note, tags: tags)
                                if vm.logSuccess { dismiss() }
                            }
                        }
                        .padding(.horizontal, Spacing.lg)

                        Spacer().frame(height: Spacing.xl)
                    }
                }
            }
            .onAppear { score = initialScore }
            .navigationTitle("How are you feeling?")
            .navigationBarTitleDisplayMode(.inline)
            .scrollDismissesKeyboard(.interactively)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(Color.dianeTextSecondary)
                }
            }
        }
    }
}
