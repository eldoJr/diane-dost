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
                        .padding(.horizontal, Layout.screenMargin)
                        .padding(.top, Spacing.md)

                    if (vm.isLoading || !vm.hasLoaded) && vm.painPoints.isEmpty {
                        loadingState
                    } else if vm.fetchFailed && vm.painPoints.isEmpty {
                        DianeStateView(
                            icon: "wifi.exclamationmark",
                            tint: Color.dianeWarning,
                            title: "Can't load pain points",
                            message: "We couldn't reach the server. Check your connection and try again.",
                            actionTitle: "Try again",
                            actionIcon: "arrow.clockwise"
                        ) { Task { await vm.fetch() } }
                        .padding(.top, Spacing.xl)
                    } else if vm.painPoints.isEmpty {
                        DianeStateView(
                            icon: "waveform.path.ecg",
                            tint: Color.dianePurple,
                            title: "No pain points detected yet",
                            message: "Diane analyses your closed sessions to surface recurring themes over time."
                        )
                        .padding(.vertical, Spacing.xl)
                    } else {
                        if !active.isEmpty {
                            sectionHeader("Recurring Themes", count: active.count)
                            LazyVStack(spacing: Spacing.sm) {
                                ForEach(active) { point in
                                    PainPointCard(point: point) {
                                        Task { await vm.resolve(id: point.id) }
                                    }
                                    .padding(.horizontal, Layout.screenMargin)
                                }
                            }
                        }

                        if !resolved.isEmpty {
                            sectionHeader("Resolved", count: resolved.count)
                            LazyVStack(spacing: Spacing.sm) {
                                ForEach(resolved) { point in
                                    PainPointCard(point: point, onResolve: nil)
                                        .padding(.horizontal, Layout.screenMargin)
                                }
                            }
                        }
                    }

                    // Errors from refresh / resolve while data is on screen
                    if let error = vm.errorMessage, !vm.painPoints.isEmpty {
                        DianeErrorBanner(message: error)
                            .padding(.horizontal, Layout.screenMargin)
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
                Label("Pain point radar", systemImage: "waveform.path.ecg")
                    .font(.dianeCaption.weight(.bold))
                    .tracking(1.2)
                    .textCase(.uppercase)
                    .foregroundStyle(Color.dianePurple)
                Text("Themes Diane detected across your sessions.")
                    .font(.dianeBodySmall)
                    .foregroundStyle(Color.dianeTextSecondary)
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: Spacing.sm)

            if !active.isEmpty {
                VStack(spacing: Spacing.xs / 2) {
                    Text("\(active.count)")
                        .font(.dianeHeadline.weight(.bold))
                        .foregroundStyle(Color.dianePurple)
                    Text("active")
                        .font(.dianeCaption)
                        .foregroundStyle(Color.dianeTextSecondary)
                }
                .accessibilityElement(children: .combine)
            }
        }
    }

    // MARK: - Section header

    private func sectionHeader(_ title: String, count: Int) -> some View {
        HStack(spacing: Spacing.sm) {
            Text(title)
                .font(.dianeSubhead)
                .foregroundStyle(Color.dianeTextPrimary)
                .accessibilityAddTraits(.isHeader)
            Text("\(count)")
                .font(.dianeCaption.weight(.bold))
                .foregroundStyle(Color.dianeTextSecondary)
                .padding(.horizontal, Spacing.xs + 2)
                .padding(.vertical, 2)
                .background(Color.dianeBorderSubtle, in: Capsule())
            Spacer()
        }
        .padding(.horizontal, Layout.screenMargin)
    }

    // MARK: - Loading

    private var loadingState: some View {
        VStack(spacing: Spacing.sm) {
            ForEach(0..<4, id: \.self) { _ in
                RoundedRectangle.diane(Radius.lg)
                    .fill(Color.dianeSurface)
                    .frame(height: 88)
                    .overlay(RoundedRectangle.diane(Radius.lg)
                        .strokeBorder(Color.dianeBorderSubtle, lineWidth: 1))
                    .shimmer()
                    .clipShape(RoundedRectangle.diane(Radius.lg))
                    .padding(.horizontal, Layout.screenMargin)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Loading pain points")
    }
}

// MARK: - Pain Point Card

private struct PainPointCard: View {
    let point: PainPoint
    let onResolve: (() -> Void)?

    private var severityColor: Color {
        switch point.severity?.lowercased() {
        case "high":   return .dianeError
        case "medium": return .dianeWarning
        default:       return .dianeInfo
        }
    }

    private var frequencyLabel: String {
        switch point.frequency {
        case 1:  return "Mentioned once"
        case 2:  return "Mentioned twice"
        default: return "Mentioned \(point.frequency)× across sessions"
        }
    }

    private var statusLabel: String {
        point.isResolved ? "Resolved" : (point.severity?.capitalized ?? "Active")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            HStack(alignment: .top, spacing: Spacing.md) {
                Circle()
                    .fill(point.isResolved ? Color.dianeSuccess : severityColor)
                    .frame(width: 10, height: 10)
                    .padding(.top, Spacing.xs + 2)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: Spacing.xs) {
                    HStack(alignment: .firstTextBaseline, spacing: Spacing.sm) {
                        Text(point.theme)
                            .font(.dianeSubhead)
                            .foregroundStyle(Color.dianeTextPrimary)
                            .multilineTextAlignment(.leading)
                            .lineLimit(3)
                        Spacer(minLength: Spacing.xs)
                        if point.isResolved {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.dianeSubhead)
                                .foregroundStyle(Color.dianeSuccess)
                                .accessibilityHidden(true)
                        } else if let severity = point.severity {
                            Text(severity.capitalized)
                                .font(.dianeCaption.weight(.bold))
                                .foregroundStyle(severityColor)
                                .padding(.horizontal, Spacing.sm)
                                .padding(.vertical, Spacing.xs / 2 + 1)
                                .background(severityColor.opacity(0.14), in: Capsule())
                        }
                    }

                    Text(frequencyLabel)
                        .font(.dianeBodySmall)
                        .foregroundStyle(Color.dianeTextSecondary)

                    Label {
                        Text("First seen \(point.firstSeen, style: .relative) ago")
                    } icon: {
                        Image(systemName: "clock")
                    }
                    .font(.dianeCaption)
                    .foregroundStyle(Color.dianeTextSecondary)
                }
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("\(point.theme). \(statusLabel). \(frequencyLabel).")

            if let onResolve {
                Button(action: onResolve) {
                    Label("Mark resolved", systemImage: "checkmark")
                        .font(.dianeLabel)
                        .foregroundStyle(Color.dianeSuccess)
                        .padding(.horizontal, Spacing.md)
                        .frame(minHeight: 36)
                        .background(Capsule().strokeBorder(Color.dianeSuccess.opacity(0.5), lineWidth: 1))
                        .frame(minHeight: Layout.minTapTarget)
                        .contentShape(Rectangle())
                }
                .buttonStyle(DianePressStyle())
                .padding(.leading, 10 + Spacing.md)
                .accessibilityLabel("Mark \(point.theme) as resolved")
            }
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle.diane(Radius.lg)
                .fill(Color.dianeSurface)
                .overlay(RoundedRectangle.diane(Radius.lg)
                    .strokeBorder(
                        point.isResolved ? Color.dianeSuccess.opacity(0.35) : Color.dianeBorderSubtle,
                        lineWidth: 1
                    ))
        )
        .dianeElevation(Elevation.low)
    }
}
