import SwiftUI

// MARK: - Crisis Banner

struct CrisisBanner: View {
    var body: some View {
        HStack(spacing: Spacing.md) {
            Image(systemName: "cross.case.fill")
                .font(.dianeBody.weight(.semibold))
                .foregroundStyle(.white)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text("Crisis Support Active")
                    .font(.dianeLabel)
                    .foregroundStyle(.white)
                Text("If you're in immediate danger, call emergency services now.")
                    .font(.dianeCaption)
                    .foregroundStyle(.white.opacity(0.92))
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: Spacing.sm)
            Link(destination: URL(string: "tel://988")!) {
                Text("Call 988")
                    .font(.dianeLabel)
                    .foregroundStyle(Color.dianeCrisis)
                    .padding(.horizontal, Spacing.md)
                    .frame(minHeight: Layout.minTapTarget)
                    .background(.white, in: Capsule())
                    .contentShape(Capsule())
            }
            .accessibilityLabel("Call 988 crisis line")
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.sm)
        .background(Color.dianeCrisis, in: RoundedRectangle.diane(Radius.md))
        .shadow(color: Color.dianeCrisis.opacity(0.35), radius: 10, y: 3)
        .accessibilityElement(children: .contain)
    }
}

// MARK: - Guide Card (inline in chat input area)

struct GuideCard: View {
    let guide: GuideResponse
    let onExpand: () -> Void

    var body: some View {
        Button(action: onExpand) {
            HStack(spacing: Spacing.md) {
                Image(systemName: "leaf.fill")
                    .font(.dianeBody.weight(.semibold))
                    .foregroundStyle(Color.dianeSuccess)
                    .frame(width: 36, height: 36)
                    .background(Color.dianeSuccess.opacity(0.12), in: RoundedRectangle.diane(Radius.sm))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: Spacing.xs / 2) {
                    HStack(spacing: Spacing.xs) {
                        Text("TECHNIQUE")
                            .font(.dianeCaption.weight(.bold))
                            .tracking(1)
                            .foregroundStyle(Color.dianeSuccess)
                        if let duration = guide.duration {
                            Text("· \(duration)")
                                .font(.dianeCaption)
                                .foregroundStyle(Color.dianeTextSecondary)
                        }
                    }
                    Text(guide.title)
                        .font(.dianeLabel)
                        .foregroundStyle(Color.dianeTextPrimary)
                        .lineLimit(2)
                }
                Spacer(minLength: Spacing.sm)
                Image(systemName: "chevron.right")
                    .font(.dianeCaption.weight(.semibold))
                    .foregroundStyle(Color.dianeTextSecondary)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.sm)
            .frame(minHeight: Layout.minTapTarget)
            .background(
                RoundedRectangle.diane(Radius.md)
                    .fill(Color.dianeSurface)
                    .overlay(RoundedRectangle.diane(Radius.md)
                        .strokeBorder(Color.dianeSuccess.opacity(0.35), lineWidth: 1))
            )
            .contentShape(RoundedRectangle.diane(Radius.md))
        }
        .buttonStyle(DianePressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityHint("Opens the technique guide")
    }
}

// MARK: - Guide Detail Sheet

struct GuideDetailSheet: View {
    let guide: GuideResponse
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient.dianeBackground.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: Spacing.xl) {

                        // Header
                        HStack(spacing: Spacing.md) {
                            Image(systemName: "leaf.fill")
                                .font(.dianeHeadline)
                                .foregroundStyle(Color.dianeSuccess)
                                .frame(width: 52, height: 52)
                                .background(Color.dianeSuccess.opacity(0.12), in: RoundedRectangle.diane(Radius.md))
                                .accessibilityHidden(true)
                            VStack(alignment: .leading, spacing: Spacing.xs) {
                                Text(guide.technique.uppercased())
                                    .font(.dianeCaption.weight(.bold))
                                    .tracking(1.2)
                                    .foregroundStyle(Color.dianeSuccess)
                                Text(guide.title)
                                    .font(.dianeSubhead)
                                    .foregroundStyle(Color.dianeTextPrimary)
                                    .accessibilityAddTraits(.isHeader)
                                if let duration = guide.duration {
                                    Label(duration, systemImage: "clock")
                                        .font(.dianeCaption)
                                        .foregroundStyle(Color.dianeTextSecondary)
                                }
                            }
                        }
                        .padding(.top, Spacing.md)

                        // Steps
                        VStack(alignment: .leading, spacing: Spacing.sm) {
                            Text("STEPS")
                                .font(.dianeCaption.weight(.bold))
                                .tracking(1.2)
                                .foregroundStyle(Color.dianeTextSecondary)
                                .accessibilityAddTraits(.isHeader)

                            ForEach(Array(guide.steps.enumerated()), id: \.offset) { i, step in
                                HStack(alignment: .top, spacing: Spacing.md) {
                                    Text("\(i + 1)")
                                        .font(.dianeCaption.weight(.bold))
                                        .foregroundStyle(.white)
                                        .frame(width: 24, height: 24)
                                        .background(Color.dianeSuccess, in: Circle())
                                        .accessibilityHidden(true)
                                    Text(step)
                                        .font(.dianeBody)
                                        .foregroundStyle(Color.dianeTextPrimary)
                                        .fixedSize(horizontal: false, vertical: true)
                                        .lineSpacing(3)
                                }
                                .padding(Spacing.md)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(
                                    RoundedRectangle.diane(Radius.md)
                                        .fill(Color.dianeSurface)
                                        .overlay(RoundedRectangle.diane(Radius.md)
                                            .strokeBorder(Color.dianeBorderSubtle, lineWidth: 1))
                                )
                                .accessibilityElement(children: .combine)
                                .accessibilityLabel("Step \(i + 1): \(step)")
                            }
                        }

                        // Source
                        if let source = guide.source {
                            Label("Based on \(source)", systemImage: "book.closed.fill")
                                .font(.dianeCaption)
                                .foregroundStyle(Color.dianeTextSecondary)
                        }

                        Spacer().frame(height: Spacing.xxl)
                    }
                    .padding(.horizontal, Spacing.lg)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
            .navigationTitle("Technique Guide")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(Color.dianePrimary)
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationCornerRadius(Radius.xl)
    }
}
