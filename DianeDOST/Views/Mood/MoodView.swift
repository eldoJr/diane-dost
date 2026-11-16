import SwiftUI
import Charts

struct MoodView: View {
    @StateObject private var vm = MoodViewModel()
    @State private var showLogSheet = false

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient.dianeBackground.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: Spacing.lg) {

                        // Trend Card
                        if let trend = vm.trend, let average = trend.average {
                            DianeCard {
                                HStack {
                                    VStack(alignment: .leading, spacing: Spacing.xs) {
                                        Text("Average Mood")
                                            .font(.dianeCaption)
                                            .foregroundStyle(Color.dianeTextSecondary)
                                        Text(String(format: "%.1f / 10", average))
                                            .font(.dianeHeadline)
                                            .foregroundStyle(moodColor(for: Int(average.rounded())))
                                        Text("Last \(trend.days) days")
                                            .font(.dianeCaption)
                                            .foregroundStyle(Color.dianeTextSecondary)
                                    }
                                    Spacer()
                                    MoodArcView(score: average)
                                }
                            }
                            .padding(.horizontal, Spacing.lg)
                        }

                        // Chart
                        if vm.history.count > 1 {
                            DianeCard {
                                VStack(alignment: .leading, spacing: Spacing.sm) {
                                    Text("Mood History")
                                        .font(.dianeSubhead)
                                        .foregroundStyle(Color.dianeTextPrimary)

                                    Chart(vm.history.prefix(14).reversed(), id: \.id) { log in
                                        LineMark(
                                            x: .value("Date", log.loggedAt),
                                            y: .value("Mood", log.score)
                                        )
                                        .foregroundStyle(LinearGradient.dianePrimary)
                                        .interpolationMethod(.catmullRom)

                                        AreaMark(
                                            x: .value("Date", log.loggedAt),
                                            y: .value("Mood", log.score)
                                        )
                                        .foregroundStyle(
                                            LinearGradient(
                                                colors: [Color.dianePrimary.opacity(0.3), .clear],
                                                startPoint: .top, endPoint: .bottom
                                            )
                                        )
                                        .interpolationMethod(.catmullRom)
                                    }
                                    .chartYScale(domain: 1...10)
                                    .chartXAxis(.hidden)
                                    .frame(height: 120)
                                }
                            }
                            .padding(.horizontal, Spacing.lg)
                        }

                        // Log Button
                        DianePrimaryButton("Log Today's Mood") {
                            showLogSheet = true
                        }
                        .padding(.horizontal, Spacing.lg)

                        // History List
                        if !vm.history.isEmpty {
                            VStack(alignment: .leading, spacing: Spacing.sm) {
                                Text("Recent Logs")
                                    .font(.dianeSubhead)
                                    .foregroundStyle(Color.dianeTextPrimary)
                                    .padding(.horizontal, Spacing.lg)

                                ForEach(vm.history.prefix(10)) { log in
                                    MoodLogRow(log: log)
                                        .padding(.horizontal, Spacing.lg)
                                }
                            }
                        }

                        Spacer().frame(height: Spacing.xxl)
                    }
                    .padding(.top, Spacing.md)
                }
                .scrollBounceBehavior(.basedOnSize)

                if vm.isLoading && vm.history.isEmpty {
                    ProgressView().tint(Color.dianeSecondary)
                }
            }
            .navigationTitle("Mood")
            .navigationBarTitleDisplayMode(.large)
            .navigationBarHidden(true)
            .safeAreaInset(edge: .top, spacing: 0) { DianeTopBar(title: "Mood") }
            .sheet(isPresented: $showLogSheet) {
                LogMoodSheet(vm: vm)
            }
        }
        .task { await vm.fetchHistory() }
    }
}

// MARK: - Mood Arc

struct MoodArcView: View {
    let score: Double

    private var trimValue: CGFloat {
        guard score > 0 else { return 0 }
        return min(max(score / 10.0, 0), 1)
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.08), lineWidth: 6)
                .frame(width: 60, height: 60)

            Circle()
                .trim(from: 0, to: trimValue)
                .stroke(moodColor(for: Int(score.rounded())), style: StrokeStyle(lineWidth: 6, lineCap: .round))
                .frame(width: 60, height: 60)
                .rotationEffect(.degrees(-90))

            Text("\(Int(score.rounded()))")
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundStyle(moodColor(for: Int(score.rounded())))
        }
    }
}

// MARK: - Mood Log Row

struct MoodLogRow: View {
    let log: MoodLog

    var body: some View {
        DianeCard {
            HStack(spacing: Spacing.md) {
                Text("\(log.score)")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundStyle(moodColor(for: log.score))
                    .frame(width: 36)

                VStack(alignment: .leading, spacing: Spacing.xs) {
                    if let note = log.note, !note.isEmpty {
                        Text(note)
                            .font(.dianeBody)
                            .foregroundStyle(Color.dianeTextPrimary)
                            .lineLimit(2)
                    }
                    if !log.tags.isEmpty {
                        HStack(spacing: Spacing.xs) {
                            ForEach(log.tags, id: \.self) { tag in
                                Text(tag)
                                    .font(.dianeCaption)
                                    .foregroundStyle(Color.dianeSecondary)
                                    .padding(.horizontal, Spacing.sm)
                                    .padding(.vertical, 2)
                                    .background(Color.dianeSecondary.opacity(0.12), in: Capsule())
                            }
                        }
                    }
                    Text(log.loggedAt, style: .relative)
                        .font(.dianeCaption)
                        .foregroundStyle(Color.dianeTextSecondary)
                }

                Spacer()
            }
        }
    }
}

// MARK: - Log Mood Sheet

struct LogMoodSheet: View {
    @ObservedObject var vm: MoodViewModel
    @Environment(\.dismiss) var dismiss

    @State private var score: Double = 5
    @State private var note = ""
    @State private var tagInput = ""
    @State private var tags: [String] = []

    private let suggestedTags = ["calm", "anxious", "productive", "tired", "happy", "sad", "focused", "overwhelmed"]

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient.dianeBackground.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: Spacing.xl) {

                        // Score
                        VStack(spacing: Spacing.sm) {
                            Text("\(Int(score))")
                                .font(.system(size: 72, weight: .bold, design: .rounded))
                                .foregroundStyle(moodColor(for: Int(score)))
                                .contentTransition(.numericText())
                                .animation(.spring, value: score)

                            Slider(value: $score, in: 1...10, step: 1)
                                .tint(moodColor(for: Int(score)))
                                .padding(.horizontal, Spacing.lg)
                        }

                        // Note
                        ZStack(alignment: .topLeading) {
                            if note.isEmpty {
                                Text("How are you feeling? (optional)")
                                    .font(.dianeBody)
                                    .foregroundStyle(Color.dianeTextSecondary)
                                    .padding(.horizontal, 5)
                                    .padding(.vertical, 8)
                                    .allowsHitTesting(false)
                            }
                            TextEditor(text: $note)
                                .font(.dianeBody)
                                .foregroundStyle(Color.dianeTextPrimary)
                                .scrollContentBackground(.hidden)
                                .frame(minHeight: 80, maxHeight: 160)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(Spacing.md)
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: Radius.sm))
                        .padding(.horizontal, Spacing.lg)

                        // Tags
                        VStack(alignment: .leading, spacing: Spacing.sm) {
                            Text("Tags")
                                .font(.dianeSubhead)
                                .foregroundStyle(Color.dianeTextPrimary)
                                .padding(.horizontal, Spacing.lg)

                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: Spacing.sm) {
                                    ForEach(suggestedTags, id: \.self) { tag in
                                        let selected = tags.contains(tag)
                                        Button {
                                            if selected { tags.removeAll { $0 == tag } }
                                            else { tags.append(tag) }
                                        } label: {
                                            Text(tag)
                                                .font(.dianeCaption)
                                                .foregroundStyle(selected ? .white : Color.dianeTextSecondary)
                                                .padding(.horizontal, Spacing.md)
                                                .padding(.vertical, Spacing.sm)
                                                .background(
                                                    selected
                                                        ? AnyShapeStyle(LinearGradient.dianePrimary)
                                                        : AnyShapeStyle(Color.white.opacity(0.07)),
                                                    in: Capsule()
                                                )
                                        }
                                    }
                                }
                                .padding(.horizontal, Spacing.lg)
                            }
                        }

                        DianePrimaryButton("Save Mood", isLoading: vm.isLoading) {
                            Task {
                                await vm.logMood(score: Int(score), note: note.isEmpty ? nil : note, tags: tags)
                                if vm.logSuccess { dismiss() }
                            }
                        }
                        .padding(.horizontal, Spacing.lg)

                        Spacer()
                    }
                    .padding(.top, Spacing.lg)
                }
            }
            .navigationTitle("Log Mood")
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
