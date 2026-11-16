import SwiftUI

struct AgentView: View {
    @StateObject private var vm = AgentViewModel()
    @State private var selectedTool: AgentTool = .solve

    enum AgentTool: String, CaseIterable {
        case solve = "Problem Solver"
        case breakdown = "Goal Breakdown"
        case emotion = "Emotion Analyzer"

        var icon: String {
            switch self {
            case .solve:     return "puzzlepiece.fill"
            case .breakdown: return "list.bullet.clipboard.fill"
            case .emotion:   return "brain.head.profile"
            }
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient.dianeBackground.ignoresSafeArea()

                VStack(spacing: 0) {
                    // Tool Picker
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: Spacing.sm) {
                            ForEach(AgentTool.allCases, id: \.self) { tool in
                                DianePill(
                                    label: tool.rawValue,
                                    isSelected: selectedTool == tool
                                ) { selectedTool = tool }
                            }
                        }
                        .padding(.horizontal, Spacing.lg)
                        .padding(.vertical, Spacing.sm)
                    }

                    ScrollView {
                        VStack(spacing: Spacing.lg) {
                            switch selectedTool {
                            case .solve:     SolveToolView(vm: vm)
                            case .breakdown: BreakdownToolView(vm: vm)
                            case .emotion:   EmotionToolView(vm: vm)
                            }
                        }
                        .padding(.horizontal, Spacing.lg)
                        .padding(.top, Spacing.md)
                        .padding(.bottom, Spacing.xxl)
                    }
                    .scrollBounceBehavior(.basedOnSize)
                }
            }
            .navigationTitle("AI Tools")
            .navigationBarTitleDisplayMode(.large)
            .navigationBarHidden(true)
            .safeAreaInset(edge: .top, spacing: 0) { DianeTopBar(title: "AI Tools") }
        }
    }
}

// MARK: - Solve Tool

struct SolveToolView: View {
    @ObservedObject var vm: AgentViewModel
    @State private var problem = ""

    var body: some View {
        VStack(spacing: Spacing.md) {
            AgentToolHeader(
                icon: "puzzlepiece.fill",
                title: "Problem Solver",
                subtitle: "Describe a challenge and DIANE will create an action plan."
            )

            TextField("What problem are you facing?", text: $problem, axis: .vertical)
                .agentInputStyle()

            DianePrimaryButton("Solve", isLoading: vm.isLoading) {
                Task { await vm.solveProblem(problem) }
            }

            if let result = vm.solveResult {
                AgentResultCard(title: "Action Plan") {
                    Text(result.plan)
                        .font(.dianeBody)
                        .foregroundStyle(Color.dianeTextPrimary)
                }
            }
        }
    }
}

// MARK: - Breakdown Tool

struct BreakdownToolView: View {
    @ObservedObject var vm: AgentViewModel
    @State private var goal = ""

    var body: some View {
        VStack(spacing: Spacing.md) {
            AgentToolHeader(
                icon: "list.bullet.clipboard.fill",
                title: "Goal Breakdown",
                subtitle: "Turn any goal into clear, actionable steps."
            )

            TextField("What goal do you want to achieve?", text: $goal, axis: .vertical)
                .agentInputStyle()

            DianePrimaryButton("Break It Down", isLoading: vm.isLoading) {
                Task { await vm.breakdownGoal(goal) }
            }

            if let result = vm.breakdownResult {
                AgentResultCard(title: "Your Steps") {
                    VStack(alignment: .leading, spacing: Spacing.sm) {
                        ForEach(Array(result.steps.enumerated()), id: \.offset) { i, step in
                            HStack(alignment: .top, spacing: Spacing.sm) {
                                Text("\(i + 1)")
                                    .font(.dianeCaption)
                                    .foregroundStyle(.white)
                                    .frame(width: 22, height: 22)
                                    .background(LinearGradient.dianePrimary, in: Circle())

                                Text(step)
                                    .font(.dianeBody)
                                    .foregroundStyle(Color.dianeTextPrimary)
                            }
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Emotion Tool

struct EmotionToolView: View {
    @ObservedObject var vm: AgentViewModel
    @State private var text = ""

    var body: some View {
        VStack(spacing: Spacing.md) {
            AgentToolHeader(
                icon: "brain.head.profile",
                title: "Emotion Analyzer",
                subtitle: "Express how you feel and DIANE will analyze your emotional state."
            )

            TextField("Describe how you're feeling...", text: $text, axis: .vertical)
                .agentInputStyle()

            DianePrimaryButton("Analyze", isLoading: vm.isLoading) {
                Task { await vm.analyzeEmotion(text) }
            }

            if let result = vm.emotionResult {
                AgentResultCard(title: "Emotional Analysis") {
                    VStack(spacing: Spacing.md) {
                        HStack {
                            EmotionMetric(label: "Emotion", value: result.emotion.capitalized, color: .dianeSecondary)
                            Spacer()
                            EmotionMetric(label: "Mood Score", value: "\(result.moodScore)/10", color: moodColor(for: result.moodScore))
                        }
                        HStack {
                            EmotionMetric(label: "Valence", value: String(format: "%.2f", result.valence), color: result.valence >= 0 ? .dianeMoodHigh : .dianeMoodLow)
                            Spacer()
                            EmotionMetric(label: "Arousal", value: String(format: "%.2f", result.arousal), color: .dianeMoodMid)
                        }
                    }
                }
            }
        }
    }
}

struct EmotionMetric: View {
    let label: String
    let value: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text(label)
                .font(.dianeCaption)
                .foregroundStyle(Color.dianeTextSecondary)
            Text(value)
                .font(.dianeSubhead)
                .foregroundStyle(color)
        }
    }
}

// MARK: - Shared Components

struct AgentToolHeader: View {
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        HStack(spacing: Spacing.md) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundStyle(Color.dianeSecondary)
                .frame(width: 48, height: 48)
                .background(Color.dianePrimary.opacity(0.12), in: RoundedRectangle(cornerRadius: Radius.sm))

            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(title)
                    .font(.dianeHeadline)
                    .foregroundStyle(Color.dianeTextPrimary)
                Text(subtitle)
                    .font(.dianeCaption)
                    .foregroundStyle(Color.dianeTextSecondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct AgentResultCard<Content: View>: View {
    let title: String
    let content: Content

    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        DianeCard {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                Label(title, systemImage: "checkmark.circle.fill")
                    .font(.dianeSubhead)
                    .foregroundStyle(Color.dianeMoodHigh)
                content
            }
        }
        .transition(.move(edge: .bottom).combined(with: .opacity))
        .animation(Motion.smooth, value: true)
    }
}

// MARK: - View Modifier

extension View {
    func agentInputStyle() -> some View {
        self
            .font(.dianeBody)
            .foregroundStyle(Color.dianeTextPrimary)
            .lineLimit(3...8)
            .padding(Spacing.lg)
            .background(
                RoundedRectangle(cornerRadius: Radius.sm)
                    .fill(Color.dianeSurface)
                    .overlay(
                        RoundedRectangle(cornerRadius: Radius.sm)
                            .strokeBorder(Color.dianeBorder.opacity(0.5), lineWidth: 1)
                    )
            )
    }
}
