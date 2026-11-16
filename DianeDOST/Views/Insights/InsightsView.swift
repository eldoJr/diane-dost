import SwiftUI

struct InsightsView: View {
    @StateObject private var vm = InsightsViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient.dianeBackground.ignoresSafeArea()

                Group {
                    if vm.isLoading && vm.insights.isEmpty {
                        ProgressView().tint(Color.dianeSecondary)
                    } else if vm.insights.isEmpty {
                        VStack(spacing: Spacing.sm) {
                            Image(systemName: "sparkles")
                                .font(.system(size: 48))
                                .foregroundStyle(Color.dianeTextSecondary)
                            Text("No insights yet")
                                .font(.dianeSubhead)
                                .foregroundStyle(Color.dianeTextSecondary)
                            Text("Keep using DIANE to unlock patterns")
                                .font(.dianeBody)
                                .foregroundStyle(Color.dianeTextSecondary.opacity(0.7))
                        }
                    } else {
                        ScrollView {
                            LazyVStack(spacing: Spacing.sm) {
                                ForEach(vm.insights) { insight in
                                    InsightCard(insight: insight) {
                                        Task { await vm.markRead(id: insight.id) }
                                    }
                                    .padding(.horizontal, Spacing.lg)
                                }
                            }
                            .padding(.vertical, Spacing.md)
                        }
                        .scrollBounceBehavior(.basedOnSize)
                    }
                }
            }
            .navigationTitle("Insights")
            .navigationBarTitleDisplayMode(.large)
            .navigationBarHidden(true)
            .safeAreaInset(edge: .top, spacing: 0) { DianeTopBar(title: "Insights") }
        }
        .task { await vm.fetchInsights() }
    }
}

// MARK: - Insight Card

struct InsightCard: View {
    let insight: Insight
    let onRead: () -> Void

    var typeConfig: (icon: String, color: Color) {
        switch insight.type {
        case .pattern:        return ("waveform.path.ecg", .dianeSecondary)
        case .recommendation: return ("lightbulb.fill", .dianeMoodHigh)
        case .warning:        return ("exclamationmark.triangle.fill", .dianeMoodLow)
        case .milestone:      return ("star.fill", .dianeMoodMid)
        }
    }

    var body: some View {
        Button(action: { if !insight.isRead { onRead() } }) {
            DianeCard {
                HStack(alignment: .top, spacing: Spacing.md) {
                    // Icon
                    Image(systemName: typeConfig.icon)
                        .font(.system(size: 20))
                        .foregroundStyle(typeConfig.color)
                        .frame(width: 36, height: 36)
                        .background(typeConfig.color.opacity(0.12), in: RoundedRectangle(cornerRadius: Radius.sm))

                    VStack(alignment: .leading, spacing: Spacing.xs) {
                        HStack {
                            Text(insight.type.rawValue.capitalized)
                                .font(.dianeCaption)
                                .foregroundStyle(typeConfig.color)
                            Spacer()
                            if !insight.isRead {
                                Circle()
                                    .fill(Color.dianePrimary)
                                    .frame(width: 8, height: 8)
                            }
                        }

                        Text(insight.content)
                            .font(.dianeBody)
                            .foregroundStyle(Color.dianeTextPrimary)
                            .multilineTextAlignment(.leading)

                        HStack {
                            Text(insight.createdAt, style: .relative)
                                .font(.dianeCaption)
                                .foregroundStyle(Color.dianeTextSecondary)
                            Spacer()
                            ConfidenceBadge(confidence: insight.confidence)
                        }
                    }
                }
            }
            .opacity(insight.isRead ? 0.6 : 1.0)
        }
        .buttonStyle(.plain)
    }
}

struct ConfidenceBadge: View {
    let confidence: Double

    var body: some View {
        Text("\(Int(confidence * 100))% confidence")
            .font(.dianeCaption)
            .foregroundStyle(Color.dianeTextSecondary)
            .padding(.horizontal, Spacing.sm)
            .padding(.vertical, 2)
            .background(Color.white.opacity(0.06), in: Capsule())
    }
}
