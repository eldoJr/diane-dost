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
    case 1...2:  return .init(emoji: "😢", label: "Very Low",  color: Color(hex: "E5534B"))
    case 3...4:  return .init(emoji: "😔", label: "Low",       color: Color(hex: "C98A1A"))
    case 5...6:  return .init(emoji: "😐", label: "Neutral",   color: Color(hex: "3A7FC1"))
    case 7...8:  return .init(emoji: "🙂", label: "Good",      color: Color(hex: "3DAD78"))
    case 9...10: return .init(emoji: "😄", label: "Great",     color: Color(hex: "3DAD78"))
    default:     return .init(emoji: "😐", label: "Neutral",   color: Color(hex: "3A7FC1"))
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
                            .padding(.horizontal, Spacing.lg)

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

                // ── FAB ────────────────────────────────────────────────
                Button { showLogSheet = true } label: {
                    HStack(spacing: Spacing.sm) {
                        Image(systemName: "plus")
                            .font(.system(size: 14, weight: .bold))
                        Text("Log Mood")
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

                if vm.isLoading && vm.history.isEmpty {
                    ProgressView().tint(Color.dianeSecondary)
                }
            }
            .navigationBarHidden(true)
            .safeAreaInset(edge: .top, spacing: 0) { DianeTopBar(title: "Mood") }
            .sheet(isPresented: $showLogSheet) {
                LogMoodSheet(vm: vm)
            }
        }
        .task { await vm.fetchHistory() }
    }
}

// MARK: - Hero Card

private struct MoodHeroCard: View {
    let trend: MoodTrend?
    let onLog: () -> Void

    private var avg: Double { trend?.average ?? 0 }
    private var meta: MoodMeta { moodMeta(for: Int(avg.rounded())) }
    private var trimValue: CGFloat { min(max(avg / 10.0, 0), 1) }

    var body: some View {
        VStack(spacing: 0) {

            // ── Top: score + arc ───────────────────────────────────────
            HStack(alignment: .center, spacing: Spacing.lg) {

                // Emoji + label
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    Text(trend != nil ? meta.emoji : "✨")
                        .font(.system(size: 44))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(trend?.average != nil ? meta.label : "No data yet")
                            .font(.dianeSubhead)
                            .foregroundStyle(Color.dianeTextPrimary)
                        Text(trend != nil ? "Last \(trend!.days) days average" : "Log your first mood")
                            .font(.dianeCaption)
                            .foregroundStyle(Color.dianeTextSecondary)
                    }
                }

                Spacer()

                // Arc gauge
                ZStack {
                    Circle()
                        .stroke(Color.dianeBorder, lineWidth: 8)
                        .frame(width: 80, height: 80)

                    Circle()
                        .trim(from: 0, to: trimValue)
                        .stroke(
                            meta.color,
                            style: StrokeStyle(lineWidth: 8, lineCap: .round)
                        )
                        .frame(width: 80, height: 80)
                        .rotationEffect(.degrees(-90))
                        .animation(Motion.smooth, value: avg)

                    VStack(spacing: 0) {
                        Text(trend?.average != nil ? String(format: "%.1f", avg) : "–")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundStyle(meta.color)
                        Text("/ 10")
                            .font(.system(size: 10, weight: .medium, design: .rounded))
                            .foregroundStyle(Color.dianeTextSecondary)
                    }
                }
            }
            .padding(Spacing.lg)

            // ── Divider ────────────────────────────────────────────────
            Rectangle()
                .fill(Color.dianeBorderSubtle)
                .frame(height: 1)
                .padding(.horizontal, Spacing.lg)

            // ── Stats row ──────────────────────────────────────────────
            HStack(spacing: 0) {
                statCell(label: "Logs", value: trend != nil ? "\(trend!.total)" : "0")
                dividerLine
                statCell(label: "Streak", value: trend != nil ? "\(trend!.streak)d" : "0d")
                dividerLine
                statCell(label: "Best", value: trend?.best != nil ? "\(trend!.best!)/10" : "–")
            }
            .padding(.vertical, Spacing.md)
        }
        .background(
            RoundedRectangle(cornerRadius: Radius.lg)
                .fill(Color.dianeSurface)
                .overlay(RoundedRectangle(cornerRadius: Radius.lg)
                    .strokeBorder(Color.dianeBorder, lineWidth: 1))
        )
        .dianeElevation(Elevation.low)
    }

    private func statCell(label: String, value: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.system(size: 18, weight: .bold, design: .rounded))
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
                // Range selector
                HStack(spacing: 4) {
                    ForEach(ranges, id: \.self) { r in
                        Button { withAnimation(Motion.smooth) { range = r } } label: {
                            Text("\(r)d")
                                .font(.dianeCaption)
                                .foregroundStyle(range == r ? .white : Color.dianeTextSecondary)
                                .padding(.horizontal, Spacing.sm)
                                .padding(.vertical, 4)
                                .background(
                                    range == r
                                        ? AnyShapeStyle(LinearGradient.dianePrimary)
                                        : AnyShapeStyle(Color.dianeSurface),
                                    in: Capsule()
                                )
                                .overlay(
                                    Capsule().strokeBorder(
                                        range == r ? Color.clear : Color.dianeBorder,
                                        lineWidth: 1
                                    )
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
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
                                .foregroundStyle(Color.dianeTextPlaceholder)
                        }
                    }
                }
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .day, count: range > 14 ? 7 : 3)) { _ in
                    AxisValueLabel(format: .dateTime.month(.abbreviated).day())
                        .font(.dianeCaption)
                        .foregroundStyle(Color.dianeTextPlaceholder)
                }
            }
            .frame(height: 140)
            .animation(Motion.smooth, value: range)
        }
        .padding(Spacing.lg)
        .background(
            RoundedRectangle(cornerRadius: Radius.lg)
                .fill(Color.dianeSurface)
                .overlay(RoundedRectangle(cornerRadius: Radius.lg)
                    .strokeBorder(Color.dianeBorder, lineWidth: 1))
        )
        .dianeElevation(Elevation.low)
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
        let f = DateFormatter(); f.dateFormat = "EEEE, MMM d"
        return f.string(from: date)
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
                        .font(.dianeCaption)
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

    private var meta: MoodMeta { moodMeta(for: log.score) }

    private var timeString: String {
        let f = DateFormatter(); f.dateFormat = "h:mm a"
        return f.string(from: log.loggedAt)
    }

    var body: some View {
        HStack(spacing: Spacing.md) {

            // Emoji badge
            ZStack {
                RoundedRectangle(cornerRadius: Radius.sm)
                    .fill(meta.color.opacity(0.12))
                    .frame(width: 46, height: 46)
                Text(meta.emoji)
                    .font(.system(size: 24))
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
                                .font(.system(size: 10, weight: .medium, design: .rounded))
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
                .foregroundStyle(Color.dianeTextPlaceholder)
        }
        .padding(Spacing.md)
        .background(
            RoundedRectangle(cornerRadius: Radius.lg)
                .fill(Color.dianeSurface)
                .overlay(RoundedRectangle(cornerRadius: Radius.lg)
                    .strokeBorder(Color.dianeBorder, lineWidth: 1))
        )
        .dianeElevation(Elevation.low)
    }
}

// MARK: - Log Mood Sheet

struct LogMoodSheet: View {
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
                                .font(.system(size: 64))
                                .contentTransition(.symbolEffect(.replace))
                                .animation(Motion.bounce, value: score)

                            Text(meta.label)
                                .font(.dianeHeadline)
                                .foregroundStyle(meta.color)
                                .contentTransition(.numericText())
                                .animation(Motion.smooth, value: score)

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
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundStyle(score > 1 ? Color.dianeTextPrimary : Color.dianeTextDisabled)
                                    .frame(width: 44, height: 44)
                                    .background(Color.dianeSurface, in: RoundedRectangle(cornerRadius: Radius.sm))
                                    .overlay(RoundedRectangle(cornerRadius: Radius.sm)
                                        .strokeBorder(Color.dianeBorder, lineWidth: 1))
                            }
                            .buttonStyle(.plain)
                            .disabled(score <= 1)

                            // Score dots
                            HStack(spacing: 6) {
                                ForEach(1...10, id: \.self) { i in
                                    Circle()
                                        .fill(i <= score ? meta.color : Color.dianeBorder)
                                        .frame(width: i == score ? 10 : 7, height: i == score ? 10 : 7)
                                        .animation(Motion.smooth, value: score)
                                }
                            }

                            Button {
                                withAnimation(Motion.bounce) { if score < 10 { score += 1 } }
                            } label: {
                                Image(systemName: "plus")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundStyle(score < 10 ? Color.dianeTextPrimary : Color.dianeTextDisabled)
                                    .frame(width: 44, height: 44)
                                    .background(Color.dianeSurface, in: RoundedRectangle(cornerRadius: Radius.sm))
                                    .overlay(RoundedRectangle(cornerRadius: Radius.sm)
                                        .strokeBorder(Color.dianeBorder, lineWidth: 1))
                            }
                            .buttonStyle(.plain)
                            .disabled(score >= 10)
                        }
                        .padding(.horizontal, Spacing.lg)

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
                                        HStack(spacing: 5) {
                                            Text(emoji)
                                                .font(.system(size: 14))
                                            Text(tag)
                                                .font(.dianeCaption)
                                                .lineLimit(1)
                                        }
                                        .foregroundStyle(selected ? .white : Color.dianeTextSecondary)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, Spacing.sm)
                                        .background(
                                            selected
                                                ? AnyShapeStyle(meta.color)
                                                : AnyShapeStyle(Color.dianeSurface),
                                            in: RoundedRectangle(cornerRadius: Radius.sm)
                                        )
                                        .overlay(
                                            RoundedRectangle(cornerRadius: Radius.sm)
                                                .strokeBorder(
                                                    selected ? Color.clear : Color.dianeBorder,
                                                    lineWidth: 1
                                                )
                                        )
                                    }
                                    .buttonStyle(.plain)
                                    .animation(Motion.smooth, value: selected)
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
                                        .foregroundStyle(Color.dianeTextPlaceholder)
                                        .padding(.horizontal, 5)
                                        .padding(.vertical, 8)
                                        .allowsHitTesting(false)
                                }
                                TextEditor(text: $note)
                                    .font(.dianeBody)
                                    .foregroundStyle(Color.dianeTextPrimary)
                                    .scrollContentBackground(.hidden)
                                    .frame(minHeight: 80, maxHeight: 140)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .padding(Spacing.md)
                            .background(
                                RoundedRectangle(cornerRadius: Radius.md)
                                    .fill(Color.dianeSurface)
                                    .overlay(RoundedRectangle(cornerRadius: Radius.md)
                                        .strokeBorder(Color.dianeBorder, lineWidth: 1))
                            )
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
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(Color.dianeTextSecondary)
                }
            }
        }
    }
}
