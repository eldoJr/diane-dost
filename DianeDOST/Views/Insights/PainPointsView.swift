import SwiftUI

struct PainPointsView: View {
    @StateObject private var vm = PainPointsViewModel()

    private var active: [PainPoint] { vm.painPoints.filter { !$0.isResolved } }
    private var resolved: [PainPoint] { vm.painPoints.filter { $0.isResolved } }

    var body: some View {
        ZStack {
            LinearGradient.dianeBackground.ignoresSafeArea()

            ScrollView {
                VStack(spacing: Spacing.xl) {

                    heroCard
                        .padding(.horizontal, Spacing.lg)
                        .padding(.top, Spacing.md)

                    if vm.isLoading && vm.painPoints.isEmpty {
                        loadingState
                    } else if vm.painPoints.isEmpty {
                        emptyState
                    } else {
                        if !active.isEmpty {
                            sectionHeader("Recurring Themes", count: active.count)
                            LazyVStack(spacing: Spacing.sm) {
                                ForEach(active) { point in
                                    PainPointCard(point: point) {
                                        Task { await vm.resolve(id: point.id) }
                                    }
                                    .padding(.horizontal, Spacing.lg)
                                }
                            }
                        }
                        if !resolved.isEmpty {
                            sectionHeader("Resolved", count: resolved.count)
                            LazyVStack(spacing: Spacing.sm) {
                                ForEach(resolved) { point in
                                    PainPointCard(point: point, onResolve: nil)
                                        .padding(.horizontal, Spacing.lg)
                                        .opacity(0.55)
                                }
                            }
                        }
                    }

                    if let error = vm.errorMessage {
                        DianeErrorBanner(message: error)
                            .padding(.horizontal, Spacing.lg)
                    }

                    Spacer().frame(height: Spacing.xxl)
                }
            }
            .scrollBounceBehavior(.basedOnSize)
            .refreshable { await vm.fetch() }
        }
        .task { await vm.fetch() }
    }

    // MARK: - Hero

    private var heroCard: some View {
        HStack(alignment: .center, spacing: Spacing.md) {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                HStack(spacing: Spacing.xs) {
                    Image(systemName: "waveform.path.ecg")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Color(hex: "C0396B"))
                    Text("PAIN POINT RADAR")
                        .font(.system(size: 9, weight: .bold, design: .rounded))
                        .tracking(1.2)
                        .foregroundStyle(Color(hex: "C0396B"))
                }
                Text("Themes Diane detected\nacross your sessions.")
                    .font(.dianeBodySmall)
                    .foregroundStyle(Color.dianeTextSecondary)
                    .lineSpacing(2)
            }
            Spacer()
            if !active.isEmpty {
                VStack(spacing: 2) {
                    Text("\(active.count)")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundStyle(Color(hex: "C0396B"))
                    Text("active")
                        .font(.system(size: 9, weight: .medium, design: .rounded))
                        .foregroundStyle(Color.dianeTextSecondary)
                }
                .frame(width: 52, height: 52)
                .background(Color(hex: "C0396B").opacity(0.08), in: RoundedRectangle(cornerRadius: Radius.md))
                .overlay(RoundedRectangle(cornerRadius: Radius.md)
                    .strokeBorder(Color(hex: "C0396B").opacity(0.20), lineWidth: 1))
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

    // MARK: - Section header

    private func sectionHeader(_ title: String, count: Int) -> some View {
        HStack {
            Text(title)
                .font(.dianeSubhead)
                .foregroundStyle(Color.dianeTextPrimary)
            Text("\(count)")
                .font(.system(size: 10, weight: .bold, design: .rounded))
                .foregroundStyle(Color.dianeTextSecondary)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(Color.dianeBorder, in: Capsule())
            Spacer()
        }
        .padding(.horizontal, Spacing.lg)
    }

    // MARK: - Loading

    private var loadingState: some View {
        VStack(spacing: Spacing.sm) {
            ForEach(0..<4, id: \.self) { _ in
                RoundedRectangle(cornerRadius: Radius.lg)
                    .fill(Color.dianeSurface)
                    .frame(height: 80)
                    .overlay(RoundedRectangle(cornerRadius: Radius.lg)
                        .strokeBorder(Color.dianeBorder, lineWidth: 1))
                    .shimmer()
                    .padding(.horizontal, Spacing.lg)
            }
        }
    }

    // MARK: - Empty

    private var emptyState: some View {
        VStack(spacing: Spacing.lg) {
            ZStack {
                Circle().fill(Color(hex: "FCE4EC")).frame(width: 88, height: 88)
                Image(systemName: "waveform.path.ecg")
                    .font(.system(size: 34, weight: .medium))
                    .foregroundStyle(Color(hex: "C0396B"))
            }
            VStack(spacing: Spacing.xs) {
                Text("No pain points detected yet")
                    .font(.dianeSubhead)
                    .foregroundStyle(Color.dianeTextPrimary)
                Text("Diane analyses your closed sessions\nto surface recurring themes over time.")
                    .font(.dianeCaption)
                    .foregroundStyle(Color.dianeTextSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(3)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Spacing.xxl)
        .padding(.horizontal, Spacing.lg)
    }
}

// MARK: - Pain Point Card

private struct PainPointCard: View {
    let point: PainPoint
    let onResolve: (() -> Void)?

    private var severityColor: Color {
        switch point.severity?.lowercased() {
        case "high":   return Color(hex: "E5534B")
        case "medium": return Color(hex: "C98A1A")
        default:       return Color(hex: "3A7FC1")
        }
    }

    private var frequencyLabel: String {
        switch point.frequency {
        case 1:  return "Mentioned once"
        case 2:  return "Mentioned twice"
        default: return "Mentioned \(point.frequency)× across sessions"
        }
    }

    var body: some View {
        HStack(alignment: .top, spacing: Spacing.md) {
            Circle()
                .fill(point.isResolved ? Color.dianeSuccess : severityColor)
                .frame(width: 10, height: 10)
                .padding(.top, 5)

            VStack(alignment: .leading, spacing: Spacing.xs) {
                HStack(alignment: .center) {
                    Text(point.theme)
                        .font(.dianeSubhead)
                        .foregroundStyle(Color.dianeTextPrimary)
                        .lineLimit(2)
                    Spacer()
                    if point.isResolved {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 16))
                            .foregroundStyle(Color.dianeSuccess)
                    } else if let severity = point.severity {
                        Text(severity.capitalized)
                            .font(.system(size: 9, weight: .bold, design: .rounded))
                            .foregroundStyle(severityColor)
                            .padding(.horizontal, Spacing.sm)
                            .padding(.vertical, 3)
                            .background(severityColor.opacity(0.12), in: Capsule())
                    }
                }

                Text(frequencyLabel)
                    .font(.dianeCaption)
                    .foregroundStyle(Color.dianeTextSecondary)

                HStack(spacing: Spacing.xs) {
                    Image(systemName: "clock")
                        .font(.system(size: 10))
                    Text("First seen \(point.firstSeen, style: .relative) ago")
                        .font(.dianeCaption)
                    Spacer()
                    if let onResolve {
                        Button(action: onResolve) {
                            Text("Mark Resolved")
                                .font(.dianeCaption)
                                .foregroundStyle(Color.dianeSuccess)
                                .padding(.horizontal, Spacing.sm)
                                .padding(.vertical, 3)
                                .background(
                                    Capsule().strokeBorder(Color.dianeSuccess.opacity(0.4), lineWidth: 1)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .foregroundStyle(Color.dianeTextSecondary)
            }
        }
        .padding(Spacing.md)
        .background(
            RoundedRectangle(cornerRadius: Radius.lg)
                .fill(Color.dianeSurface)
                .overlay(RoundedRectangle(cornerRadius: Radius.lg)
                    .strokeBorder(
                        point.isResolved ? Color.dianeSuccess.opacity(0.25) : Color.dianeBorder,
                        lineWidth: 1
                    ))
        )
        .dianeElevation(Elevation.low)
    }
}
