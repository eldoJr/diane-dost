import SwiftUI

// MARK: - Tool Metadata

struct AgentToolMeta: Identifiable {
    let id: String
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
    let category: ToolCategory
}

enum ToolCategory: String, CaseIterable {
    case thinking   = "Thinking & Clarity"
    case action     = "Action & Goals"
    case emotional  = "Emotional Wellness"
    case relational = "Relationships"
    case lifestyle  = "Lifestyle & Crisis"

    var icon: String {
        switch self {
        case .thinking:   return "brain.head.profile"
        case .action:     return "bolt.fill"
        case .emotional:  return "heart.fill"
        case .relational: return "person.2.fill"
        case .lifestyle:  return "leaf.fill"
        }
    }

    var color: Color {
        switch self {
        case .thinking:   return Color(hex: "7B6CF0")
        case .action:     return Color(hex: "3A7FC1")
        case .emotional:  return Color(hex: "C0396B")
        case .relational: return Color(hex: "3DAD78")
        case .lifestyle:  return Color(hex: "C98A1A")
        }
    }
}

private let allTools: [AgentToolMeta] = [
    // Thinking & Clarity
    .init(id: "problem_solver",       icon: "puzzlepiece.fill",                title: "Problem Solver",          subtitle: "Turn any challenge into a structured action plan",          color: Color(hex: "7B6CF0"), category: .thinking),
    .init(id: "cognitive_reframer",   icon: "arrow.triangle.2.circlepath",     title: "Cognitive Reframer",      subtitle: "Shift unhelpful thoughts into balanced perspectives",        color: Color(hex: "7B6CF0"), category: .thinking),
    .init(id: "distortion_detector",  icon: "exclamationmark.magnifyingglass", title: "Distortion Detector",     subtitle: "Identify cognitive distortions in your thinking",            color: Color(hex: "7B6CF0"), category: .thinking),
    .init(id: "thought_challenger",   icon: "scale.3d",                        title: "Thought Challenger",      subtitle: "Weigh evidence for and against a difficult thought",         color: Color(hex: "7B6CF0"), category: .thinking),
    .init(id: "decision_matrix",      icon: "tablecells.fill",                 title: "Decision Matrix",         subtitle: "Compare options clearly to make confident decisions",        color: Color(hex: "7B6CF0"), category: .thinking),
    .init(id: "pattern_analyzer",     icon: "waveform.path.ecg",               title: "Pattern Analyzer",        subtitle: "Detect recurring emotional and behavioural patterns",        color: Color(hex: "7B6CF0"), category: .thinking),

    // Action & Goals
    .init(id: "goal_breakdown",       icon: "list.bullet.clipboard.fill",      title: "Goal Breakdown",          subtitle: "Decompose any goal into clear, achievable milestones",       color: Color(hex: "3A7FC1"), category: .action),
    .init(id: "micro_step_launcher",  icon: "figure.walk",                     title: "Micro Step Launcher",     subtitle: "Start moving with the smallest possible first action",        color: Color(hex: "3A7FC1"), category: .action),
    .init(id: "habit_architect",      icon: "checkmark.seal.fill",             title: "Habit Architect",         subtitle: "Design lasting habits using cue-routine-reward loops",       color: Color(hex: "3A7FC1"), category: .action),
    .init(id: "values_clarifier",     icon: "star.fill",                       title: "Values Clarifier",        subtitle: "Uncover what matters most and align your daily choices",     color: Color(hex: "3A7FC1"), category: .action),

    // Emotional Wellness
    .init(id: "emotion_wheel_mapper", icon: "circle.hexagongrid.fill",         title: "Emotion Wheel",           subtitle: "Map and name your emotions with precision and depth",        color: Color(hex: "C0396B"), category: .emotional),
    .init(id: "mood_logger",          icon: "chart.line.uptrend.xyaxis",       title: "Mood Logger",             subtitle: "Analyse your emotional state and mood score in real time",   color: Color(hex: "C0396B"), category: .emotional),
    .init(id: "trigger_tracker",      icon: "bolt.heart.fill",                 title: "Trigger Tracker",         subtitle: "Identify what triggers your reactions and how to cope",      color: Color(hex: "C0396B"), category: .emotional),
    .init(id: "grounding_guide",      icon: "leaf.fill",                       title: "Grounding Guide",         subtitle: "Anchor yourself in the present with guided techniques",      color: Color(hex: "C0396B"), category: .emotional),
    .init(id: "breathing_pacer",      icon: "wind",                            title: "Breathing Pacer",         subtitle: "Regulate your nervous system with timed breathing patterns", color: Color(hex: "C0396B"), category: .emotional),

    // Relationships
    .init(id: "boundary_script",      icon: "shield.fill",                     title: "Boundary Script Builder", subtitle: "Craft assertive, respectful scripts for difficult conversations", color: Color(hex: "3DAD78"), category: .relational),
    .init(id: "conflict_mediator",    icon: "arrow.triangle.2.circlepath",     title: "Conflict Mediator",       subtitle: "Find common ground and resolution steps in any conflict",   color: Color(hex: "3DAD78"), category: .relational),

    // Lifestyle & Crisis
    .init(id: "guided_journaler",     icon: "pencil.and.list.clipboard",       title: "Guided Journaler",        subtitle: "Explore your inner world with structured journal prompts",   color: Color(hex: "C98A1A"), category: .lifestyle),
    .init(id: "sleep_hygiene",        icon: "moon.zzz.fill",                   title: "Sleep Hygiene Planner",   subtitle: "Build a personalised wind-down routine for better sleep",    color: Color(hex: "C98A1A"), category: .lifestyle),
    .init(id: "crisis_escalator",     icon: "cross.case.fill",                 title: "Crisis Support",          subtitle: "Immediate steps, resources and safety guidance in a crisis", color: Color(hex: "E5534B"), category: .lifestyle),
]

// MARK: - AgentView

struct AgentView: View {
    @StateObject private var vm = AgentViewModel()
    @State private var selectedCategory: ToolCategory? = nil
    @State private var activeTool: AgentToolMeta? = nil

    private var displayedTools: [AgentToolMeta] {
        guard let cat = selectedCategory else { return allTools }
        return allTools.filter { $0.category == cat }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient.dianeBackground.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: Spacing.xl) {

                        // ── Hero ───────────────────────────────────────
                        toolsHero
                            .padding(.horizontal, Spacing.lg)
                            .padding(.top, Spacing.md)

                        // ── Category filter ────────────────────────────
                        categoryFilterRow

                        // ── Tool grid ──────────────────────────────────
                        toolGrid
                            .padding(.horizontal, Spacing.lg)

                        Spacer().frame(height: Spacing.xxl)
                    }
                }
                .scrollBounceBehavior(.basedOnSize)
            }
            .navigationBarHidden(true)
            .safeAreaInset(edge: .top, spacing: 0) { DianeTopBar(title: "AI Tools") }
            .sheet(item: $activeTool) { tool in
                AgentToolSheet(tool: tool, vm: vm)
            }
        }
    }

    // MARK: Hero

    private var toolsHero: some View {
        HStack(spacing: Spacing.md) {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                HStack(spacing: Spacing.xs) {
                    Image(systemName: "wand.and.stars")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Color.dianePrimary)
                    Text("AI-POWERED")
                        .font(.system(size: 9, weight: .bold, design: .rounded))
                        .tracking(1.4)
                        .foregroundStyle(Color.dianePrimary)
                }
                Text("Mental Wellness\nToolkit")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.dianeTextPrimary)
                    .lineSpacing(2)
                Text("\(allTools.count) evidence-based tools\ndesigned to support your growth.")
                    .font(.dianeCaption)
                    .foregroundStyle(Color.dianeTextSecondary)
                    .lineSpacing(3)
            }
            Spacer()
            ZStack {
                Circle()
                    .fill(LinearGradient.dianePrimary)
                    .frame(width: 72, height: 72)
                    .opacity(0.15)
                Circle()
                    .fill(LinearGradient.dianePrimary)
                    .frame(width: 52, height: 52)
                    .opacity(0.25)
                Image(systemName: "wand.and.stars")
                    .font(.system(size: 26, weight: .semibold))
                    .foregroundStyle(Color.dianePrimary)
            }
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

    // MARK: Category filter

    private var categoryFilterRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Spacing.xs) {
                categoryChip(label: "All", icon: "square.grid.2x2", category: nil)
                ForEach(ToolCategory.allCases, id: \.self) { cat in
                    categoryChip(label: cat.rawValue, icon: cat.icon, category: cat)
                }
            }
            .padding(.horizontal, Spacing.lg)
            .padding(.vertical, Spacing.xs)
        }
    }

    @ViewBuilder
    private func categoryChip(label: String, icon: String, category: ToolCategory?) -> some View {
        let isActive = selectedCategory == category
        let color = category?.color ?? Color.dianePrimary
        Button {
            withAnimation(Motion.smooth) { selectedCategory = category }
        } label: {
            HStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 11, weight: .semibold))
                Text(label)
                    .font(.dianeLabel)
            }
            .foregroundStyle(isActive ? .white : Color.dianeTextSecondary)
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.sm)
            .background(
                Capsule()
                    .fill(isActive ? AnyShapeStyle(color) : AnyShapeStyle(Color.dianeSurface))
                    .overlay(Capsule().strokeBorder(isActive ? Color.clear : Color.dianeBorder, lineWidth: 1))
            )
        }
        .buttonStyle(.plain)
        .animation(Motion.default, value: isActive)
    }

    // MARK: Tool grid

    private var toolGrid: some View {
        let columns = [GridItem(.flexible(), spacing: Spacing.sm), GridItem(.flexible(), spacing: Spacing.sm)]
        return LazyVGrid(columns: columns, spacing: Spacing.sm) {
            ForEach(displayedTools) { tool in
                ToolGridCard(tool: tool) { activeTool = tool }
            }
        }
    }
}

// MARK: - Tool Grid Card

private struct ToolGridCard: View {
    let tool: AgentToolMeta
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                HStack(alignment: .top) {
                    ZStack {
                        RoundedRectangle(cornerRadius: Radius.sm)
                            .fill(tool.color.opacity(0.12))
                            .frame(width: 40, height: 40)
                        Image(systemName: tool.icon)
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(tool.color)
                    }
                    Spacer()
                    Image(systemName: "arrow.up.right")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(Color.dianeTextPlaceholder)
                }

                Text(tool.title)
                    .font(.dianeLabel)
                    .foregroundStyle(Color.dianeTextPrimary)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)

                Text(tool.subtitle)
                    .font(.system(size: 10, weight: .regular, design: .rounded))
                    .foregroundStyle(Color.dianeTextSecondary)
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer()

                Text(tool.category.rawValue.uppercased())
                    .font(.system(size: 8, weight: .bold, design: .rounded))
                    .tracking(0.8)
                    .foregroundStyle(tool.color.opacity(0.8))
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(tool.color.opacity(0.10), in: Capsule())
            }
            .padding(Spacing.md)
            .frame(maxWidth: .infinity, minHeight: 160, alignment: .topLeading)
            .background(
                RoundedRectangle(cornerRadius: Radius.lg)
                    .fill(Color.dianeSurface)
                    .overlay(RoundedRectangle(cornerRadius: Radius.lg)
                        .strokeBorder(Color.dianeBorder, lineWidth: 1))
            )
            .dianeElevation(Elevation.low)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Agent Tool Sheet

struct AgentToolSheet: View {
    let tool: AgentToolMeta
    @ObservedObject var vm: AgentViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient.dianeBackground.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: Spacing.lg) {
                        AgentToolHeader(icon: tool.icon, title: tool.title, subtitle: tool.subtitle, color: tool.color)
                            .padding(.top, Spacing.md)

                        if let err = vm.errorMessage {
                            DianeErrorBanner(message: err)
                        }

                        toolBody

                        Spacer().frame(height: Spacing.xxl)
                    }
                    .padding(.horizontal, Spacing.lg)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                        .foregroundStyle(Color.dianeTextSecondary)
                }
                ToolbarItem(placement: .principal) {
                    Text(tool.title)
                        .font(.dianeLabel)
                        .foregroundStyle(Color.dianeTextSecondary)
                }
            }
        }
        .onDisappear { vm.clearResults() }
    }

    @ViewBuilder
    private var toolBody: some View {
        switch tool.id {
        case "problem_solver":       ProblemSolverTool(vm: vm)
        case "goal_breakdown":       GoalBreakdownTool(vm: vm)
        case "cognitive_reframer":   CognitiveReframerTool(vm: vm)
        case "distortion_detector":  DistortionDetectorTool(vm: vm)
        case "thought_challenger":   ThoughtChallengerTool(vm: vm)
        case "decision_matrix":      DecisionMatrixTool(vm: vm)
        case "micro_step_launcher":  MicroStepTool(vm: vm)
        case "habit_architect":      HabitArchitectTool(vm: vm)
        case "grounding_guide":      GroundingGuideTool(vm: vm)
        case "breathing_pacer":      BreathingPacerTool(vm: vm)
        case "emotion_wheel_mapper": EmotionWheelTool(vm: vm)
        case "mood_logger":          MoodLoggerTool(vm: vm)
        case "trigger_tracker":      TriggerTrackerTool(vm: vm)
        case "pattern_analyzer":     PatternAnalyzerTool(vm: vm)
        case "boundary_script":      BoundaryScriptTool(vm: vm)
        case "conflict_mediator":    ConflictMediatorTool(vm: vm)
        case "guided_journaler":     GuidedJournalerTool(vm: vm)
        case "values_clarifier":     ValuesClarifierTool(vm: vm)
        case "sleep_hygiene":        SleepHygieneTool(vm: vm)
        case "crisis_escalator":     CrisisEscalatorTool(vm: vm)
        default:                     EmptyView()
        }
    }
}

// MARK: - Shared Components

struct AgentToolHeader: View {
    let icon: String
    let title: String
    let subtitle: String
    var color: Color = Color.dianePrimary

    var body: some View {
        HStack(spacing: Spacing.md) {
            ZStack {
                RoundedRectangle(cornerRadius: Radius.md)
                    .fill(color.opacity(0.12))
                    .frame(width: 52, height: 52)
                Image(systemName: icon)
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(color)
            }
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(title)
                    .font(.dianeSubhead)
                    .foregroundStyle(Color.dianeTextPrimary)
                Text(subtitle)
                    .font(.dianeCaption)
                    .foregroundStyle(Color.dianeTextSecondary)
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct AgentResultCard<Content: View>: View {
    let title: String
    var icon: String = "checkmark.circle.fill"
    var color: Color = Color.dianeSuccess
    let content: Content

    init(title: String, icon: String = "checkmark.circle.fill", color: Color = Color.dianeSuccess, @ViewBuilder content: () -> Content) {
        self.title = title; self.icon = icon; self.color = color; self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            HStack(spacing: Spacing.xs) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(color)
                Text(title)
                    .font(.dianeLabel)
                    .foregroundStyle(color)
            }
            content
        }
        .padding(Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: Radius.lg)
                .fill(Color.dianeSurface)
                .overlay(RoundedRectangle(cornerRadius: Radius.lg)
                    .strokeBorder(color.opacity(0.25), lineWidth: 1.5))
        )
        .dianeElevation(Elevation.low)
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }
}

struct AgentBulletList: View {
    let items: [String]
    var color: Color = Color.dianePrimary

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                HStack(alignment: .top, spacing: Spacing.sm) {
                    Circle()
                        .fill(color)
                        .frame(width: 6, height: 6)
                        .padding(.top, 5)
                    Text(item)
                        .font(.dianeBody)
                        .foregroundStyle(Color.dianeTextPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }
}

struct AgentNumberedList: View {
    let items: [String]
    var color: Color = Color.dianePrimary

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            ForEach(Array(items.enumerated()), id: \.offset) { i, item in
                HStack(alignment: .top, spacing: Spacing.sm) {
                    Text("\(i + 1)")
                        .font(.dianeCaption)
                        .foregroundStyle(.white)
                        .frame(width: 22, height: 22)
                        .background(color, in: Circle())
                    Text(item)
                        .font(.dianeBody)
                        .foregroundStyle(Color.dianeTextPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }
}

struct AgentSectionLabel: View {
    let text: String
    var body: some View {
        Text(text.uppercased())
            .font(.system(size: 9, weight: .bold, design: .rounded))
            .tracking(1)
            .foregroundStyle(Color.dianeTextSecondary)
    }
}

extension View {
    func agentInputStyle() -> some View {
        self
            .font(.dianeBody)
            .foregroundStyle(Color.dianeTextPrimary)
            .lineLimit(3...8)
            .padding(Spacing.md)
            .background(
                RoundedRectangle(cornerRadius: Radius.sm)
                    .fill(Color.dianeSurface)
                    .overlay(RoundedRectangle(cornerRadius: Radius.sm)
                        .strokeBorder(Color.dianeBorder, lineWidth: 1))
            )
    }
}

// MARK: - Problem Solver

private struct ProblemSolverTool: View {
    @ObservedObject var vm: AgentViewModel
    @State private var problem = ""

    var body: some View {
        VStack(spacing: Spacing.md) {
            AgentSectionLabel(text: "Describe your challenge")
            TextField("e.g. I keep procrastinating on important tasks and it's affecting my work…", text: $problem, axis: .vertical)
                .agentInputStyle()
            DianePrimaryButton("Generate Action Plan", isLoading: vm.isLoading) {
                Task { await vm.solveProblem(problem) }
            }
            .disabled(problem.trimmingCharacters(in: .whitespaces).isEmpty)
            if let r = vm.solveResult {
                AgentResultCard(title: "Your Action Plan", icon: "puzzlepiece.fill", color: Color(hex: "7B6CF0")) {
                    Text(r.plan)
                        .font(.dianeBody)
                        .foregroundStyle(Color.dianeTextPrimary)
                        .lineSpacing(4)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }
}

// MARK: - Goal Breakdown

private struct GoalBreakdownTool: View {
    @ObservedObject var vm: AgentViewModel
    @State private var goal = ""

    var body: some View {
        VStack(spacing: Spacing.md) {
            AgentSectionLabel(text: "What goal do you want to achieve?")
            TextField("e.g. Build a consistent morning routine that supports my mental health…", text: $goal, axis: .vertical)
                .agentInputStyle()
            DianePrimaryButton("Break It Down", isLoading: vm.isLoading) {
                Task { await vm.breakdownGoal(goal) }
            }
            .disabled(goal.trimmingCharacters(in: .whitespaces).isEmpty)
            if let r = vm.breakdownResult {
                AgentResultCard(title: "Actionable Steps", icon: "list.bullet.clipboard.fill", color: Color(hex: "3A7FC1")) {
                    AgentNumberedList(items: r.steps, color: Color(hex: "3A7FC1"))
                }
            }
        }
    }
}

// MARK: - Cognitive Reframer

private struct CognitiveReframerTool: View {
    @ObservedObject var vm: AgentViewModel
    @State private var thought = ""

    var body: some View {
        VStack(spacing: Spacing.md) {
            AgentSectionLabel(text: "Enter an unhelpful or distressing thought")
            TextField("e.g. I always mess things up. Nothing I do ever works out…", text: $thought, axis: .vertical)
                .agentInputStyle()
            DianePrimaryButton("Reframe This Thought", isLoading: vm.isLoading) {
                Task { await vm.reframeCognition(thought) }
            }
            .disabled(thought.trimmingCharacters(in: .whitespaces).isEmpty)
            if let r = vm.reframerResult {
                AgentResultCard(title: "Reframed Perspective", icon: "arrow.triangle.2.circlepath", color: Color(hex: "7B6CF0")) {
                    VStack(alignment: .leading, spacing: Spacing.md) {
                        VStack(alignment: .leading, spacing: Spacing.xs) {
                            AgentSectionLabel(text: "Original thought")
                            Text(r.original)
                                .font(.dianeBody)
                                .foregroundStyle(Color.dianeTextSecondary)
                                .italic()
                        }
                        Rectangle().fill(Color.dianeBorderSubtle).frame(height: 1)
                        VStack(alignment: .leading, spacing: Spacing.xs) {
                            AgentSectionLabel(text: "Balanced reframe")
                            Text(r.reframed)
                                .font(.dianeBody)
                                .foregroundStyle(Color.dianeTextPrimary)
                                .lineSpacing(3)
                        }
                        Rectangle().fill(Color.dianeBorderSubtle).frame(height: 1)
                        VStack(alignment: .leading, spacing: Spacing.xs) {
                            AgentSectionLabel(text: "Why this works")
                            Text(r.explanation)
                                .font(.dianeBodySmall)
                                .foregroundStyle(Color.dianeTextSecondary)
                                .lineSpacing(3)
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Distortion Detector

private struct DistortionDetectorTool: View {
    @ObservedObject var vm: AgentViewModel
    @State private var thought = ""

    var body: some View {
        VStack(spacing: Spacing.md) {
            AgentSectionLabel(text: "Share a thought you'd like to examine")
            TextField("e.g. Everyone at work thinks I'm incompetent. I should just quit before they fire me…", text: $thought, axis: .vertical)
                .agentInputStyle()
            DianePrimaryButton("Detect Distortions", isLoading: vm.isLoading) {
                Task { await vm.detectDistortions(thought) }
            }
            .disabled(thought.trimmingCharacters(in: .whitespaces).isEmpty)
            if let r = vm.distortionResult {
                AgentResultCard(title: "Detected Distortions", icon: "exclamationmark.magnifyingglass", color: Color(hex: "E5534B")) {
                    VStack(alignment: .leading, spacing: Spacing.md) {
                        ForEach(r.distortions) { d in
                            VStack(alignment: .leading, spacing: Spacing.xs) {
                                HStack(spacing: Spacing.xs) {
                                    Image(systemName: "exclamationmark.circle.fill")
                                        .font(.system(size: 12))
                                        .foregroundStyle(Color(hex: "E5534B"))
                                    Text(d.name)
                                        .font(.dianeLabel)
                                        .foregroundStyle(Color.dianeTextPrimary)
                                }
                                Text("\"\(d.excerpt)\"")
                                    .font(.dianeBodySmall)
                                    .foregroundStyle(Color.dianeTextSecondary)
                                    .italic()
                                Text(d.description)
                                    .font(.dianeBodySmall)
                                    .foregroundStyle(Color.dianeTextSecondary)
                                    .lineSpacing(2)
                            }
                            .padding(Spacing.sm)
                            .background(Color(hex: "E5534B").opacity(0.06), in: RoundedRectangle(cornerRadius: Radius.sm))
                        }
                        if !r.summary.isEmpty {
                            Rectangle().fill(Color.dianeBorderSubtle).frame(height: 1)
                            Text(r.summary)
                                .font(.dianeBodySmall)
                                .foregroundStyle(Color.dianeTextSecondary)
                                .lineSpacing(3)
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Thought Challenger

private struct ThoughtChallengerTool: View {
    @ObservedObject var vm: AgentViewModel
    @State private var thought = ""

    var body: some View {
        VStack(spacing: Spacing.md) {
            AgentSectionLabel(text: "Enter a thought you want to challenge")
            TextField("e.g. I'm a burden to everyone around me and they'd be better off without me…", text: $thought, axis: .vertical)
                .agentInputStyle()
            DianePrimaryButton("Challenge This Thought", isLoading: vm.isLoading) {
                Task { await vm.challengeThought(thought) }
            }
            .disabled(thought.trimmingCharacters(in: .whitespaces).isEmpty)
            if let r = vm.challengerResult {
                AgentResultCard(title: "Evidence Review", icon: "scale.3d", color: Color(hex: "7B6CF0")) {
                    VStack(alignment: .leading, spacing: Spacing.md) {
                        VStack(alignment: .leading, spacing: Spacing.xs) {
                            AgentSectionLabel(text: "Evidence supporting this thought")
                            AgentBulletList(items: r.evidence_for, color: Color(hex: "E5534B"))
                        }
                        Rectangle().fill(Color.dianeBorderSubtle).frame(height: 1)
                        VStack(alignment: .leading, spacing: Spacing.xs) {
                            AgentSectionLabel(text: "Evidence against this thought")
                            AgentBulletList(items: r.evidence_against, color: Color(hex: "3DAD78"))
                        }
                        Rectangle().fill(Color.dianeBorderSubtle).frame(height: 1)
                        VStack(alignment: .leading, spacing: Spacing.xs) {
                            AgentSectionLabel(text: "Balanced conclusion")
                            Text(r.balanced_thought)
                                .font(.dianeBody)
                                .foregroundStyle(Color.dianeTextPrimary)
                                .lineSpacing(3)
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Decision Matrix

private struct DecisionMatrixTool: View {
    @ObservedObject var vm: AgentViewModel
    @State private var decision = ""
    @State private var optionText = ""
    @State private var options: [String] = []

    var body: some View {
        VStack(spacing: Spacing.md) {
            AgentSectionLabel(text: "What decision are you facing?")
            TextField("e.g. Should I change careers or stay in my current role?", text: $decision, axis: .vertical)
                .agentInputStyle()

            AgentSectionLabel(text: "Add your options (at least 2)")
            HStack(spacing: Spacing.sm) {
                TextField("e.g. Stay in current role", text: $optionText)
                    .agentInputStyle()
                Button {
                    let trimmed = optionText.trimmingCharacters(in: .whitespaces)
                    if !trimmed.isEmpty { options.append(trimmed); optionText = "" }
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 28))
                        .foregroundStyle(Color.dianePrimary)
                }
                .buttonStyle(.plain)
                .disabled(optionText.trimmingCharacters(in: .whitespaces).isEmpty)
            }

            if !options.isEmpty {
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    ForEach(Array(options.enumerated()), id: \.offset) { i, opt in
                        HStack {
                            Text("• \(opt)")
                                .font(.dianeBody)
                                .foregroundStyle(Color.dianeTextPrimary)
                            Spacer()
                            Button { options.remove(at: i) } label: {
                                Image(systemName: "xmark.circle")
                                    .font(.system(size: 14))
                                    .foregroundStyle(Color.dianeTextSecondary)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(Spacing.sm)
                .background(Color.dianeSurface, in: RoundedRectangle(cornerRadius: Radius.sm))
            }

            DianePrimaryButton("Build Matrix", isLoading: vm.isLoading) {
                Task { await vm.buildDecisionMatrix(decision: decision, options: options) }
            }
            .disabled(decision.trimmingCharacters(in: .whitespaces).isEmpty || options.count < 2)

            if let r = vm.decisionResult {
                AgentResultCard(title: "Decision Analysis", icon: "tablecells.fill", color: Color(hex: "7B6CF0")) {
                    VStack(alignment: .leading, spacing: Spacing.md) {
                        ForEach(r.matrix) { opt in
                            VStack(alignment: .leading, spacing: Spacing.xs) {
                                HStack {
                                    Text(opt.option)
                                        .font(.dianeLabel)
                                        .foregroundStyle(Color.dianeTextPrimary)
                                    Spacer()
                                    Text("Score: \(String(format: "%.1f", opt.score))")
                                        .font(.dianeCaption)
                                        .foregroundStyle(Color(hex: "7B6CF0"))
                                        .padding(.horizontal, Spacing.sm)
                                        .padding(.vertical, 2)
                                        .background(Color(hex: "7B6CF0").opacity(0.10), in: Capsule())
                                }
                                HStack(alignment: .top, spacing: Spacing.md) {
                                    VStack(alignment: .leading, spacing: 4) {
                                        AgentSectionLabel(text: "Pros")
                                        AgentBulletList(items: opt.pros, color: Color(hex: "3DAD78"))
                                    }
                                    VStack(alignment: .leading, spacing: 4) {
                                        AgentSectionLabel(text: "Cons")
                                        AgentBulletList(items: opt.cons, color: Color(hex: "E5534B"))
                                    }
                                }
                            }
                            .padding(Spacing.sm)
                            .background(Color.dianeSurfaceRaised, in: RoundedRectangle(cornerRadius: Radius.sm))
                        }
                        Rectangle().fill(Color.dianeBorderSubtle).frame(height: 1)
                        HStack(spacing: Spacing.xs) {
                            Image(systemName: "lightbulb.fill")
                                .font(.system(size: 13))
                                .foregroundStyle(Color(hex: "C98A1A"))
                            Text(r.recommendation)
                                .font(.dianeBodySmall)
                                .foregroundStyle(Color.dianeTextPrimary)
                                .lineSpacing(3)
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Pattern Analyzer

private struct PatternAnalyzerTool: View {
    @ObservedObject var vm: AgentViewModel
    @State private var entryText = ""
    @State private var entries: [String] = []

    var body: some View {
        VStack(spacing: Spacing.md) {
            AgentSectionLabel(text: "Add journal entries or mood notes to analyse (at least 3)")
            HStack(alignment: .top, spacing: Spacing.sm) {
                TextField("e.g. Felt anxious before the team meeting again…", text: $entryText, axis: .vertical)
                    .agentInputStyle()
                Button {
                    let t = entryText.trimmingCharacters(in: .whitespaces)
                    if !t.isEmpty { entries.append(t); entryText = "" }
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 28))
                        .foregroundStyle(Color.dianePrimary)
                }
                .buttonStyle(.plain)
                .disabled(entryText.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            if !entries.isEmpty {
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    ForEach(Array(entries.enumerated()), id: \.offset) { i, e in
                        HStack(alignment: .top) {
                            Text("\(i+1). \(e)")
                                .font(.dianeBodySmall)
                                .foregroundStyle(Color.dianeTextSecondary)
                                .lineLimit(2)
                            Spacer()
                            Button { entries.remove(at: i) } label: {
                                Image(systemName: "xmark.circle")
                                    .font(.system(size: 13))
                                    .foregroundStyle(Color.dianeTextSecondary)
                            }.buttonStyle(.plain)
                        }
                    }
                }
                .padding(Spacing.sm)
                .background(Color.dianeSurface, in: RoundedRectangle(cornerRadius: Radius.sm))
            }
            DianePrimaryButton("Analyse Patterns", isLoading: vm.isLoading) {
                Task { await vm.analyzePatterns(entries) }
            }
            .disabled(entries.count < 3)
            if let r = vm.patternResult {
                AgentResultCard(title: "Patterns Detected", icon: "waveform.path.ecg", color: Color(hex: "7B6CF0")) {
                    VStack(alignment: .leading, spacing: Spacing.md) {
                        VStack(alignment: .leading, spacing: Spacing.xs) {
                            AgentSectionLabel(text: "Recurring patterns")
                            AgentBulletList(items: r.patterns, color: Color(hex: "7B6CF0"))
                        }
                        Rectangle().fill(Color.dianeBorderSubtle).frame(height: 1)
                        VStack(alignment: .leading, spacing: Spacing.xs) {
                            AgentSectionLabel(text: "Key insights")
                            AgentBulletList(items: r.insights, color: Color(hex: "3A7FC1"))
                        }
                        Rectangle().fill(Color.dianeBorderSubtle).frame(height: 1)
                        HStack(spacing: Spacing.xs) {
                            Image(systemName: "lightbulb.fill").font(.system(size: 13)).foregroundStyle(Color(hex: "C98A1A"))
                            Text(r.recommendation).font(.dianeBodySmall).foregroundStyle(Color.dianeTextPrimary).lineSpacing(3)
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Micro Step Launcher

private struct MicroStepTool: View {
    @ObservedObject var vm: AgentViewModel
    @State private var goal = ""

    var body: some View {
        VStack(spacing: Spacing.md) {
            AgentSectionLabel(text: "What goal feels overwhelming right now?")
            TextField("e.g. I want to start exercising but I can never seem to begin…", text: $goal, axis: .vertical)
                .agentInputStyle()
            DianePrimaryButton("Find My First Step", isLoading: vm.isLoading) {
                Task { await vm.launchMicroSteps(goal) }
            }
            .disabled(goal.trimmingCharacters(in: .whitespaces).isEmpty)
            if let r = vm.microStepResult {
                AgentResultCard(title: "Your Micro Steps", icon: "figure.walk", color: Color(hex: "3A7FC1")) {
                    VStack(alignment: .leading, spacing: Spacing.md) {
                        VStack(alignment: .leading, spacing: Spacing.xs) {
                            AgentSectionLabel(text: "Start here — right now")
                            HStack(spacing: Spacing.sm) {
                                Image(systemName: "bolt.fill")
                                    .font(.system(size: 14))
                                    .foregroundStyle(Color(hex: "3A7FC1"))
                                Text(r.first_action)
                                    .font(.dianeSubhead)
                                    .foregroundStyle(Color.dianeTextPrimary)
                            }
                            .padding(Spacing.sm)
                            .background(Color(hex: "3A7FC1").opacity(0.08), in: RoundedRectangle(cornerRadius: Radius.sm))
                        }
                        Rectangle().fill(Color.dianeBorderSubtle).frame(height: 1)
                        VStack(alignment: .leading, spacing: Spacing.xs) {
                            AgentSectionLabel(text: "Build from here")
                            AgentNumberedList(items: r.micro_steps, color: Color(hex: "3A7FC1"))
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Habit Architect

private struct HabitArchitectTool: View {
    @ObservedObject var vm: AgentViewModel
    @State private var habit = ""
    @State private var frequency = "Daily"
    private let frequencies = ["Daily", "Weekdays", "3x per week", "Weekly"]

    var body: some View {
        VStack(spacing: Spacing.md) {
            AgentSectionLabel(text: "What habit do you want to build?")
            TextField("e.g. Meditate for 10 minutes to reduce morning anxiety…", text: $habit, axis: .vertical)
                .agentInputStyle()
            AgentSectionLabel(text: "How often?")
            HStack(spacing: Spacing.xs) {
                ForEach(frequencies, id: \.self) { f in
                    Button { withAnimation(Motion.smooth) { frequency = f } } label: {
                        Text(f)
                            .font(.dianeCaption)
                            .foregroundStyle(frequency == f ? .white : Color.dianeTextSecondary)
                            .padding(.horizontal, Spacing.sm)
                            .padding(.vertical, Spacing.xs)
                            .background(
                                Capsule().fill(frequency == f ? AnyShapeStyle(LinearGradient.dianePrimary) : AnyShapeStyle(Color.dianeSurface))
                                    .overlay(Capsule().strokeBorder(frequency == f ? Color.clear : Color.dianeBorder, lineWidth: 1))
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
            DianePrimaryButton("Design My Habit", isLoading: vm.isLoading) {
                Task { await vm.architectHabit(habit: habit, frequency: frequency) }
            }
            .disabled(habit.trimmingCharacters(in: .whitespaces).isEmpty)
            if let r = vm.habitResult {
                AgentResultCard(title: "Habit Blueprint", icon: "checkmark.seal.fill", color: Color(hex: "3A7FC1")) {
                    VStack(alignment: .leading, spacing: Spacing.sm) {
                        habitRow(label: "Cue", value: r.cue, icon: "bell.fill", color: Color(hex: "C98A1A"))
                        habitRow(label: "Routine", value: r.routine, icon: "arrow.clockwise", color: Color(hex: "3A7FC1"))
                        habitRow(label: "Reward", value: r.reward, icon: "star.fill", color: Color(hex: "3DAD78"))
                        Rectangle().fill(Color.dianeBorderSubtle).frame(height: 1)
                        AgentSectionLabel(text: "Weekly schedule")
                        AgentBulletList(items: r.schedule, color: Color(hex: "3A7FC1"))
                    }
                }
            }
        }
    }

    private func habitRow(label: String, value: String, icon: String, color: Color) -> some View {
        HStack(alignment: .top, spacing: Spacing.sm) {
            Image(systemName: icon).font(.system(size: 13)).foregroundStyle(color).frame(width: 20)
            VStack(alignment: .leading, spacing: 2) {
                Text(label).font(.dianeCaption).foregroundStyle(Color.dianeTextSecondary)
                Text(value).font(.dianeBody).foregroundStyle(Color.dianeTextPrimary).lineSpacing(2)
            }
        }
    }
}

// MARK: - Values Clarifier

private struct ValuesClarifierTool: View {
    @ObservedObject var vm: AgentViewModel
    @State private var lifeArea = ""
    private let areas = ["Career", "Relationships", "Health", "Personal Growth", "Family", "Finances", "Spirituality"]

    var body: some View {
        VStack(spacing: Spacing.md) {
            AgentSectionLabel(text: "Choose a life area or describe your own")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Spacing.xs) {
                    ForEach(areas, id: \.self) { area in
                        Button { lifeArea = area } label: {
                            Text(area)
                                .font(.dianeCaption)
                                .foregroundStyle(lifeArea == area ? .white : Color.dianeTextSecondary)
                                .padding(.horizontal, Spacing.sm)
                                .padding(.vertical, Spacing.xs)
                                .background(
                                    Capsule().fill(lifeArea == area ? AnyShapeStyle(LinearGradient.dianePrimary) : AnyShapeStyle(Color.dianeSurface))
                                        .overlay(Capsule().strokeBorder(lifeArea == area ? Color.clear : Color.dianeBorder, lineWidth: 1))
                                )
                        }.buttonStyle(.plain)
                    }
                }
                .padding(.vertical, Spacing.xs)
            }
            TextField("Or describe a specific area…", text: $lifeArea, axis: .vertical)
                .agentInputStyle()
            DianePrimaryButton("Clarify My Values", isLoading: vm.isLoading) {
                Task { await vm.clarifyValues(lifeArea) }
            }
            .disabled(lifeArea.trimmingCharacters(in: .whitespaces).isEmpty)
            if let r = vm.valuesResult {
                AgentResultCard(title: "Your Core Values", icon: "star.fill", color: Color(hex: "3A7FC1")) {
                    VStack(alignment: .leading, spacing: Spacing.md) {
                        VStack(alignment: .leading, spacing: Spacing.xs) {
                            AgentSectionLabel(text: "Core values identified")
                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: Spacing.xs) {
                                ForEach(r.core_values, id: \.self) { v in
                                    Text(v)
                                        .font(.dianeCaption)
                                        .foregroundStyle(Color(hex: "3A7FC1"))
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, Spacing.xs)
                                        .background(Color(hex: "3A7FC1").opacity(0.10), in: RoundedRectangle(cornerRadius: Radius.xs))
                                }
                            }
                        }
                        Rectangle().fill(Color.dianeBorderSubtle).frame(height: 1)
                        VStack(alignment: .leading, spacing: Spacing.xs) {
                            AgentSectionLabel(text: "Reflection questions")
                            AgentNumberedList(items: r.reflection_questions, color: Color(hex: "3A7FC1"))
                        }
                        Rectangle().fill(Color.dianeBorderSubtle).frame(height: 1)
                        HStack(spacing: Spacing.xs) {
                            Image(systemName: "lightbulb.fill").font(.system(size: 13)).foregroundStyle(Color(hex: "C98A1A"))
                            Text(r.alignment_tip).font(.dianeBodySmall).foregroundStyle(Color.dianeTextPrimary).lineSpacing(3)
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Grounding Guide

private struct GroundingGuideTool: View {
    @ObservedObject var vm: AgentViewModel
    @State private var technique = "5-4-3-2-1 Senses"
    private let techniques = ["5-4-3-2-1 Senses", "Body Scan", "Safe Place Visualisation", "Cold Water Grounding", "Feet on Floor"]

    var body: some View {
        VStack(spacing: Spacing.md) {
            AgentSectionLabel(text: "Choose a grounding technique")
            VStack(spacing: Spacing.xs) {
                ForEach(techniques, id: \.self) { t in
                    Button { withAnimation(Motion.smooth) { technique = t } } label: {
                        HStack {
                            Text(t).font(.dianeBody).foregroundStyle(Color.dianeTextPrimary)
                            Spacer()
                            Image(systemName: technique == t ? "checkmark.circle.fill" : "circle")
                                .font(.system(size: 18))
                                .foregroundStyle(technique == t ? Color(hex: "C0396B") : Color.dianeBorder)
                        }
                        .padding(.horizontal, Spacing.md)
                        .frame(height: 48)
                        .background(
                            RoundedRectangle(cornerRadius: Radius.sm)
                                .fill(technique == t ? Color(hex: "C0396B").opacity(0.06) : Color.dianeSurface)
                                .overlay(RoundedRectangle(cornerRadius: Radius.sm)
                                    .strokeBorder(technique == t ? Color(hex: "C0396B").opacity(0.4) : Color.dianeBorder, lineWidth: technique == t ? 1.5 : 1))
                        )
                    }.buttonStyle(.plain)
                }
            }
            DianePrimaryButton("Guide Me Through It", isLoading: vm.isLoading) {
                Task { await vm.getGroundingGuide(technique) }
            }
            if let r = vm.groundingResult {
                AgentResultCard(title: r.technique, icon: "leaf.fill", color: Color(hex: "C0396B")) {
                    VStack(alignment: .leading, spacing: Spacing.md) {
                        HStack(spacing: Spacing.xs) {
                            Image(systemName: "clock").font(.system(size: 11)).foregroundStyle(Color.dianeTextSecondary)
                            Text(r.duration).font(.dianeCaption).foregroundStyle(Color.dianeTextSecondary)
                        }
                        AgentNumberedList(items: r.steps, color: Color(hex: "C0396B"))
                    }
                }
            }
        }
    }
}

// MARK: - Breathing Pacer

private struct BreathingPacerTool: View {
    @ObservedObject var vm: AgentViewModel
    @State private var pattern = "Box Breathing"
    @State private var isAnimating = false
    @State private var phase = "Inhale"
    @State private var timer: Timer? = nil
    private let patterns = ["Box Breathing", "4-7-8 Relaxation", "Coherent Breathing", "Physiological Sigh", "Diaphragmatic Breathing"]

    var body: some View {
        VStack(spacing: Spacing.md) {
            AgentSectionLabel(text: "Select a breathing pattern")
            VStack(spacing: Spacing.xs) {
                ForEach(patterns, id: \.self) { p in
                    Button { withAnimation(Motion.smooth) { pattern = p; stopBreathing() } } label: {
                        HStack {
                            Text(p).font(.dianeBody).foregroundStyle(Color.dianeTextPrimary)
                            Spacer()
                            Image(systemName: pattern == p ? "checkmark.circle.fill" : "circle")
                                .font(.system(size: 18))
                                .foregroundStyle(pattern == p ? Color(hex: "C0396B") : Color.dianeBorder)
                        }
                        .padding(.horizontal, Spacing.md).frame(height: 48)
                        .background(
                            RoundedRectangle(cornerRadius: Radius.sm)
                                .fill(pattern == p ? Color(hex: "C0396B").opacity(0.06) : Color.dianeSurface)
                                .overlay(RoundedRectangle(cornerRadius: Radius.sm)
                                    .strokeBorder(pattern == p ? Color(hex: "C0396B").opacity(0.4) : Color.dianeBorder, lineWidth: pattern == p ? 1.5 : 1))
                        )
                    }.buttonStyle(.plain)
                }
            }
            DianePrimaryButton("Load Pattern", isLoading: vm.isLoading) {
                Task { await vm.getBreathingPattern(pattern) }
            }
            if let r = vm.breathingResult {
                AgentResultCard(title: r.pattern, icon: "wind", color: Color(hex: "C0396B")) {
                    VStack(spacing: Spacing.md) {
                        HStack(spacing: 0) {
                            breathStat(label: "Inhale", value: "\(r.inhale)s", color: Color(hex: "3A7FC1"))
                            if r.hold > 0 { breathStat(label: "Hold", value: "\(r.hold)s", color: Color(hex: "C98A1A")) }
                            breathStat(label: "Exhale", value: "\(r.exhale)s", color: Color(hex: "3DAD78"))
                            breathStat(label: "Cycles", value: "\(r.cycles)", color: Color(hex: "C0396B"))
                        }
                        Text(r.benefit)
                            .font(.dianeBodySmall)
                            .foregroundStyle(Color.dianeTextSecondary)
                            .lineSpacing(3)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
        }
    }

    private func stopBreathing() { timer?.invalidate(); timer = nil; isAnimating = false }

    private func breathStat(label: String, value: String, color: Color) -> some View {
        VStack(spacing: 2) {
            Text(value).font(.system(size: 18, weight: .bold, design: .rounded)).foregroundStyle(color)
            Text(label).font(.dianeCaption).foregroundStyle(Color.dianeTextSecondary)
        }.frame(maxWidth: .infinity)
    }
}

// MARK: - Emotion Wheel Mapper

private struct EmotionWheelTool: View {
    @ObservedObject var vm: AgentViewModel
    @State private var feeling = ""

    var body: some View {
        VStack(spacing: Spacing.md) {
            AgentSectionLabel(text: "Describe how you're feeling right now")
            TextField("e.g. I feel uneasy and restless but I'm not sure exactly why…", text: $feeling, axis: .vertical)
                .agentInputStyle()
            DianePrimaryButton("Map My Emotions", isLoading: vm.isLoading) {
                Task { await vm.mapEmotionWheel(feeling) }
            }
            .disabled(feeling.trimmingCharacters(in: .whitespaces).isEmpty)
            if let r = vm.emotionWheelResult {
                AgentResultCard(title: "Emotion Map", icon: "circle.hexagongrid.fill", color: Color(hex: "C0396B")) {
                    VStack(alignment: .leading, spacing: Spacing.md) {
                        HStack(spacing: Spacing.sm) {
                            Image(systemName: "circle.fill").font(.system(size: 10)).foregroundStyle(Color(hex: "C0396B"))
                            Text("Core emotion: \(r.core_emotion)").font(.dianeSubhead).foregroundStyle(Color.dianeTextPrimary)
                        }
                        VStack(alignment: .leading, spacing: Spacing.xs) {
                            AgentSectionLabel(text: "Secondary emotions")
                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: Spacing.xs) {
                                ForEach(r.secondary_emotions, id: \.self) { e in
                                    Text(e).font(.dianeCaption).foregroundStyle(Color(hex: "C0396B"))
                                        .frame(maxWidth: .infinity).padding(.vertical, Spacing.xs)
                                        .background(Color(hex: "C0396B").opacity(0.08), in: RoundedRectangle(cornerRadius: Radius.xs))
                                }
                            }
                        }
                        Rectangle().fill(Color.dianeBorderSubtle).frame(height: 1)
                        VStack(alignment: .leading, spacing: Spacing.xs) {
                            AgentSectionLabel(text: "Body sensations")
                            AgentBulletList(items: r.body_sensations, color: Color(hex: "C0396B"))
                        }
                        Rectangle().fill(Color.dianeBorderSubtle).frame(height: 1)
                        VStack(alignment: .leading, spacing: Spacing.xs) {
                            AgentSectionLabel(text: "Suggested actions")
                            AgentBulletList(items: r.suggested_actions, color: Color(hex: "3DAD78"))
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Mood Logger

private struct MoodLoggerTool: View {
    @ObservedObject var vm: AgentViewModel
    @State private var text = ""

    var body: some View {
        VStack(spacing: Spacing.md) {
            AgentSectionLabel(text: "Express how you're feeling in your own words")
            TextField("e.g. I woke up feeling heavy and unmotivated. Even small tasks feel exhausting today…", text: $text, axis: .vertical)
                .agentInputStyle()
            DianePrimaryButton("Analyse My Mood", isLoading: vm.isLoading) {
                Task { await vm.analyzeEmotion(text) }
            }
            .disabled(text.trimmingCharacters(in: .whitespaces).isEmpty)
            if let r = vm.emotionResult {
                AgentResultCard(title: "Mood Analysis", icon: "chart.line.uptrend.xyaxis", color: Color(hex: "C0396B")) {
                    VStack(spacing: Spacing.md) {
                        HStack(spacing: 0) {
                            moodMetric(label: "Emotion", value: r.emotion.capitalized, color: Color(hex: "C0396B"))
                            moodMetric(label: "Mood Score", value: "\(r.moodScore)/10", color: moodColor(for: r.moodScore))
                        }
                        HStack(spacing: 0) {
                            moodMetric(label: "Valence", value: String(format: "%.2f", r.valence), color: r.valence >= 0 ? .dianeMoodHigh : .dianeMoodLow)
                            moodMetric(label: "Arousal", value: String(format: "%.2f", r.arousal), color: .dianeMoodMid)
                        }
                    }
                }
            }
        }
    }

    private func moodMetric(label: String, value: String, color: Color) -> some View {
        VStack(spacing: 2) {
            Text(value).font(.system(size: 20, weight: .bold, design: .rounded)).foregroundStyle(color)
            Text(label).font(.dianeCaption).foregroundStyle(Color.dianeTextSecondary)
        }.frame(maxWidth: .infinity)
    }
}

// MARK: - Trigger Tracker

private struct TriggerTrackerTool: View {
    @ObservedObject var vm: AgentViewModel
    @State private var situation = ""
    @State private var reaction = ""

    var body: some View {
        VStack(spacing: Spacing.md) {
            AgentSectionLabel(text: "Describe the situation that triggered you")
            TextField("e.g. My manager criticised my work in front of the whole team…", text: $situation, axis: .vertical)
                .agentInputStyle()
            AgentSectionLabel(text: "How did you react?")
            TextField("e.g. I shut down completely, couldn't speak and felt my heart racing…", text: $reaction, axis: .vertical)
                .agentInputStyle()
            DianePrimaryButton("Identify My Trigger", isLoading: vm.isLoading) {
                Task { await vm.trackTrigger(situation: situation, reaction: reaction) }
            }
            .disabled(situation.trimmingCharacters(in: .whitespaces).isEmpty || reaction.trimmingCharacters(in: .whitespaces).isEmpty)
            if let r = vm.triggerResult {
                AgentResultCard(title: "Trigger Analysis", icon: "bolt.heart.fill", color: Color(hex: "C0396B")) {
                    VStack(alignment: .leading, spacing: Spacing.md) {
                        VStack(alignment: .leading, spacing: Spacing.xs) {
                            AgentSectionLabel(text: "Core trigger identified")
                            Text(r.trigger).font(.dianeBody).foregroundStyle(Color.dianeTextPrimary).lineSpacing(3)
                        }
                        Rectangle().fill(Color.dianeBorderSubtle).frame(height: 1)
                        VStack(alignment: .leading, spacing: Spacing.xs) {
                            AgentSectionLabel(text: "Underlying pattern")
                            Text(r.pattern).font(.dianeBodySmall).foregroundStyle(Color.dianeTextSecondary).lineSpacing(3)
                        }
                        Rectangle().fill(Color.dianeBorderSubtle).frame(height: 1)
                        VStack(alignment: .leading, spacing: Spacing.xs) {
                            AgentSectionLabel(text: "Coping strategies")
                            AgentNumberedList(items: r.coping_strategies, color: Color(hex: "3DAD78"))
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Boundary Script Builder

private struct BoundaryScriptTool: View {
    @ObservedObject var vm: AgentViewModel
    @State private var situation = ""
    @State private var relationship = "Partner"
    private let relationships = ["Partner", "Parent", "Friend", "Colleague", "Manager", "Sibling", "Other"]

    var body: some View {
        VStack(spacing: Spacing.md) {
            AgentSectionLabel(text: "Describe the boundary you need to set")
            TextField("e.g. My friend keeps calling me late at night and I need to set limits around my availability…", text: $situation, axis: .vertical)
                .agentInputStyle()
            AgentSectionLabel(text: "Relationship type")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Spacing.xs) {
                    ForEach(relationships, id: \.self) { r in
                        Button { withAnimation(Motion.smooth) { relationship = r } } label: {
                            Text(r).font(.dianeCaption)
                                .foregroundStyle(relationship == r ? .white : Color.dianeTextSecondary)
                                .padding(.horizontal, Spacing.sm).padding(.vertical, Spacing.xs)
                                .background(
                                    Capsule().fill(relationship == r ? AnyShapeStyle(LinearGradient.dianePrimary) : AnyShapeStyle(Color.dianeSurface))
                                        .overlay(Capsule().strokeBorder(relationship == r ? Color.clear : Color.dianeBorder, lineWidth: 1))
                                )
                        }.buttonStyle(.plain)
                    }
                }.padding(.vertical, Spacing.xs)
            }
            DianePrimaryButton("Build My Script", isLoading: vm.isLoading) {
                Task { await vm.buildBoundaryScript(situation: situation, relationship: relationship) }
            }
            .disabled(situation.trimmingCharacters(in: .whitespaces).isEmpty)
            if let r = vm.boundaryResult {
                AgentResultCard(title: "Boundary Scripts", icon: "shield.fill", color: Color(hex: "3DAD78")) {
                    VStack(alignment: .leading, spacing: Spacing.md) {
                        ForEach(r.scripts) { script in
                            VStack(alignment: .leading, spacing: Spacing.xs) {
                                Text(script.tone.uppercased())
                                    .font(.system(size: 9, weight: .bold, design: .rounded)).tracking(1)
                                    .foregroundStyle(Color(hex: "3DAD78"))
                                Text("\"\(script.script)\"")
                                    .font(.dianeBody).foregroundStyle(Color.dianeTextPrimary)
                                    .italic().lineSpacing(3)
                            }
                            .padding(Spacing.sm)
                            .background(Color(hex: "3DAD78").opacity(0.06), in: RoundedRectangle(cornerRadius: Radius.sm))
                        }
                        Rectangle().fill(Color.dianeBorderSubtle).frame(height: 1)
                        HStack(spacing: Spacing.xs) {
                            Image(systemName: "lightbulb.fill").font(.system(size: 13)).foregroundStyle(Color(hex: "C98A1A"))
                            Text(r.tip).font(.dianeBodySmall).foregroundStyle(Color.dianeTextPrimary).lineSpacing(3)
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Conflict Mediator

private struct ConflictMediatorTool: View {
    @ObservedObject var vm: AgentViewModel
    @State private var yourPerspective = ""
    @State private var theirPerspective = ""

    var body: some View {
        VStack(spacing: Spacing.md) {
            AgentSectionLabel(text: "Your perspective on the conflict")
            TextField("e.g. I feel dismissed whenever I try to share my feelings. My needs are never considered…", text: $yourPerspective, axis: .vertical)
                .agentInputStyle()
            AgentSectionLabel(text: "Their perspective (as best you understand it)")
            TextField("e.g. They seem to think I'm overreacting and that I'm too sensitive about everything…", text: $theirPerspective, axis: .vertical)
                .agentInputStyle()
            DianePrimaryButton("Find Common Ground", isLoading: vm.isLoading) {
                Task { await vm.mediateConflict(yourPerspective: yourPerspective, theirPerspective: theirPerspective) }
            }
            .disabled(yourPerspective.trimmingCharacters(in: .whitespaces).isEmpty || theirPerspective.trimmingCharacters(in: .whitespaces).isEmpty)
            if let r = vm.conflictResult {
                AgentResultCard(title: "Mediation Insights", icon: "arrow.triangle.2.circlepath", color: Color(hex: "3DAD78")) {
                    VStack(alignment: .leading, spacing: Spacing.md) {
                        VStack(alignment: .leading, spacing: Spacing.xs) {
                            AgentSectionLabel(text: "Common ground")
                            Text(r.common_ground).font(.dianeBody).foregroundStyle(Color.dianeTextPrimary).lineSpacing(3)
                        }
                        Rectangle().fill(Color.dianeBorderSubtle).frame(height: 1)
                        HStack(alignment: .top, spacing: Spacing.md) {
                            VStack(alignment: .leading, spacing: Spacing.xs) {
                                AgentSectionLabel(text: "Your needs")
                                AgentBulletList(items: r.your_needs, color: Color(hex: "3A7FC1"))
                            }
                            VStack(alignment: .leading, spacing: Spacing.xs) {
                                AgentSectionLabel(text: "Their needs")
                                AgentBulletList(items: r.their_needs, color: Color(hex: "C0396B"))
                            }
                        }
                        Rectangle().fill(Color.dianeBorderSubtle).frame(height: 1)
                        VStack(alignment: .leading, spacing: Spacing.xs) {
                            AgentSectionLabel(text: "Resolution steps")
                            AgentNumberedList(items: r.resolution_steps, color: Color(hex: "3DAD78"))
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Guided Journaler

private struct GuidedJournalerTool: View {
    @ObservedObject var vm: AgentViewModel
    @State private var theme = ""
    private let themes = ["Gratitude", "Self-Compassion", "Anxiety", "Relationships", "Goals", "Identity", "Grief", "Growth"]

    var body: some View {
        VStack(spacing: Spacing.md) {
            AgentSectionLabel(text: "Choose a journaling theme or describe your own")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Spacing.xs) {
                    ForEach(themes, id: \.self) { t in
                        Button { theme = t } label: {
                            Text(t).font(.dianeCaption)
                                .foregroundStyle(theme == t ? .white : Color.dianeTextSecondary)
                                .padding(.horizontal, Spacing.sm).padding(.vertical, Spacing.xs)
                                .background(
                                    Capsule().fill(theme == t ? AnyShapeStyle(LinearGradient.dianePrimary) : AnyShapeStyle(Color.dianeSurface))
                                        .overlay(Capsule().strokeBorder(theme == t ? Color.clear : Color.dianeBorder, lineWidth: 1))
                                )
                        }.buttonStyle(.plain)
                    }
                }.padding(.vertical, Spacing.xs)
            }
            TextField("Or describe what's on your mind…", text: $theme, axis: .vertical)
                .agentInputStyle()
            DianePrimaryButton("Generate Prompts", isLoading: vm.isLoading) {
                Task { await vm.getJournalPrompts(theme) }
            }
            .disabled(theme.trimmingCharacters(in: .whitespaces).isEmpty)
            if let r = vm.journalResult {
                AgentResultCard(title: "Journal Prompts", icon: "pencil.and.list.clipboard", color: Color(hex: "C98A1A")) {
                    VStack(alignment: .leading, spacing: Spacing.md) {
                        AgentNumberedList(items: r.prompts, color: Color(hex: "C98A1A"))
                        Rectangle().fill(Color.dianeBorderSubtle).frame(height: 1)
                        HStack(spacing: Spacing.xs) {
                            Image(systemName: "lightbulb.fill").font(.system(size: 13)).foregroundStyle(Color(hex: "C98A1A"))
                            Text(r.reflection_tip).font(.dianeBodySmall).foregroundStyle(Color.dianeTextPrimary).lineSpacing(3)
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Sleep Hygiene Planner

private struct SleepHygieneTool: View {
    @ObservedObject var vm: AgentViewModel
    @State private var issues = ""
    @State private var bedtime = "10:30 PM"
    private let bedtimes = ["9:00 PM", "9:30 PM", "10:00 PM", "10:30 PM", "11:00 PM", "11:30 PM", "12:00 AM"]

    var body: some View {
        VStack(spacing: Spacing.md) {
            AgentSectionLabel(text: "Describe your sleep challenges")
            TextField("e.g. I struggle to fall asleep due to racing thoughts and wake up multiple times during the night…", text: $issues, axis: .vertical)
                .agentInputStyle()
            AgentSectionLabel(text: "Target bedtime")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Spacing.xs) {
                    ForEach(bedtimes, id: \.self) { t in
                        Button { withAnimation(Motion.smooth) { bedtime = t } } label: {
                            Text(t).font(.dianeCaption)
                                .foregroundStyle(bedtime == t ? .white : Color.dianeTextSecondary)
                                .padding(.horizontal, Spacing.sm).padding(.vertical, Spacing.xs)
                                .background(
                                    Capsule().fill(bedtime == t ? AnyShapeStyle(LinearGradient.dianePrimary) : AnyShapeStyle(Color.dianeSurface))
                                        .overlay(Capsule().strokeBorder(bedtime == t ? Color.clear : Color.dianeBorder, lineWidth: 1))
                                )
                        }.buttonStyle(.plain)
                    }
                }.padding(.vertical, Spacing.xs)
            }
            DianePrimaryButton("Build My Sleep Plan", isLoading: vm.isLoading) {
                Task { await vm.planSleepHygiene(issues: issues, bedtime: bedtime) }
            }
            .disabled(issues.trimmingCharacters(in: .whitespaces).isEmpty)
            if let r = vm.sleepResult {
                AgentResultCard(title: "Sleep Hygiene Plan", icon: "moon.zzz.fill", color: Color(hex: "C98A1A")) {
                    VStack(alignment: .leading, spacing: Spacing.md) {
                        sleepSection(title: "Wind-Down Routine", items: r.wind_down_routine, icon: "moon.fill", color: Color(hex: "7B6CF0"))
                        Rectangle().fill(Color.dianeBorderSubtle).frame(height: 1)
                        sleepSection(title: "Sleep Environment", items: r.environment_tips, icon: "bed.double.fill", color: Color(hex: "3A7FC1"))
                        Rectangle().fill(Color.dianeBorderSubtle).frame(height: 1)
                        sleepSection(title: "Morning Anchors", items: r.morning_anchors, icon: "sunrise.fill", color: Color(hex: "C98A1A"))
                        Rectangle().fill(Color.dianeBorderSubtle).frame(height: 1)
                        HStack(spacing: Spacing.xs) {
                            Image(systemName: "clock.fill").font(.system(size: 13)).foregroundStyle(Color(hex: "3DAD78"))
                            Text(r.schedule).font(.dianeBodySmall).foregroundStyle(Color.dianeTextPrimary).lineSpacing(3)
                        }
                    }
                }
            }
        }
    }

    private func sleepSection(title: String, items: [String], icon: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            HStack(spacing: Spacing.xs) {
                Image(systemName: icon).font(.system(size: 12)).foregroundStyle(color)
                AgentSectionLabel(text: title)
            }
            AgentBulletList(items: items, color: color)
        }
    }
}

// MARK: - Crisis Escalator

private struct CrisisEscalatorTool: View {
    @ObservedObject var vm: AgentViewModel
    @State private var situation = ""

    var body: some View {
        VStack(spacing: Spacing.md) {
            // Safety notice
            HStack(spacing: Spacing.sm) {
                Image(systemName: "cross.case.fill")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Color(hex: "E5534B"))
                VStack(alignment: .leading, spacing: 2) {
                    Text("If you are in immediate danger, call emergency services (911 / 999) now.")
                        .font(.dianeLabel)
                        .foregroundStyle(Color(hex: "E5534B"))
                    Text("This tool provides guidance — it is not a substitute for emergency services.")
                        .font(.dianeCaption)
                        .foregroundStyle(Color.dianeTextSecondary)
                }
            }
            .padding(Spacing.md)
            .background(Color(hex: "E5534B").opacity(0.08), in: RoundedRectangle(cornerRadius: Radius.sm))
            .overlay(RoundedRectangle(cornerRadius: Radius.sm).strokeBorder(Color(hex: "E5534B").opacity(0.30), lineWidth: 1))

            AgentSectionLabel(text: "Describe what you're experiencing right now")
            TextField("e.g. I'm feeling overwhelmed and having thoughts of harming myself. I don't know what to do…", text: $situation, axis: .vertical)
                .agentInputStyle()
            DianePrimaryButton("Get Immediate Support", isLoading: vm.isLoading) {
                Task { await vm.escalateCrisis(situation) }
            }
            .disabled(situation.trimmingCharacters(in: .whitespaces).isEmpty)
            if let r = vm.crisisResult {
                AgentResultCard(title: "Crisis Support Plan", icon: "cross.case.fill", color: Color(hex: "E5534B")) {
                    VStack(alignment: .leading, spacing: Spacing.md) {
                        HStack(spacing: Spacing.xs) {
                            Text("Risk Level:").font(.dianeLabel).foregroundStyle(Color.dianeTextSecondary)
                            Text(r.risk_level.capitalized)
                                .font(.dianeLabel)
                                .foregroundStyle(Color(hex: "E5534B"))
                                .padding(.horizontal, Spacing.sm).padding(.vertical, 2)
                                .background(Color(hex: "E5534B").opacity(0.10), in: Capsule())
                        }
                        Rectangle().fill(Color.dianeBorderSubtle).frame(height: 1)
                        VStack(alignment: .leading, spacing: Spacing.xs) {
                            AgentSectionLabel(text: "Immediate steps")
                            AgentNumberedList(items: r.immediate_steps, color: Color(hex: "E5534B"))
                        }
                        Rectangle().fill(Color.dianeBorderSubtle).frame(height: 1)
                        VStack(alignment: .leading, spacing: Spacing.xs) {
                            AgentSectionLabel(text: "Crisis resources")
                            ForEach(r.resources) { res in
                                HStack(alignment: .top, spacing: Spacing.sm) {
                                    Image(systemName: "phone.fill").font(.system(size: 12)).foregroundStyle(Color(hex: "3DAD78")).frame(width: 18)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(res.name).font(.dianeLabel).foregroundStyle(Color.dianeTextPrimary)
                                        Text(res.contact).font(.dianeBody).foregroundStyle(Color(hex: "3DAD78"))
                                        Text(res.available).font(.dianeCaption).foregroundStyle(Color.dianeTextSecondary)
                                    }
                                }
                                .padding(Spacing.sm)
                                .background(Color(hex: "3DAD78").opacity(0.06), in: RoundedRectangle(cornerRadius: Radius.sm))
                            }
                        }
                        Rectangle().fill(Color.dianeBorderSubtle).frame(height: 1)
                        Text(r.safety_message)
                            .font(.dianeBodySmall).foregroundStyle(Color.dianeTextSecondary)
                            .lineSpacing(3).italic()
                    }
                }
            }
        }
    }
}
