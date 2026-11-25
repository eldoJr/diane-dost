import SwiftUI

// MARK: - Crisis Banner

struct CrisisBanner: View {
    var body: some View {
        HStack(spacing: Spacing.sm) {
            Image(systemName: "cross.case.fill")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.white)
            VStack(alignment: .leading, spacing: 2) {
                Text("Crisis Support Active")
                    .font(.dianeLabel)
                    .foregroundStyle(.white)
                Text("If you're in immediate danger, call emergency services now.")
                    .font(.dianeCaption)
                    .foregroundStyle(.white.opacity(0.85))
            }
            Spacer()
            Link(destination: URL(string: "tel://988")!) {
                Text("Call 988")
                    .font(.dianeLabel)
                    .foregroundStyle(Color(hex: "E5534B"))
                    .padding(.horizontal, Spacing.sm)
                    .padding(.vertical, Spacing.xs)
                    .background(.white, in: Capsule())
            }
        }
        .padding(Spacing.md)
        .background(Color(hex: "E5534B"), in: RoundedRectangle(cornerRadius: Radius.md))
        .shadow(color: Color(hex: "E5534B").opacity(0.35), radius: 10, y: 3)
    }
}

// MARK: - Guide Card (inline in chat input area)

struct GuideCard: View {
    let guide: GuideResponse
    let onExpand: () -> Void

    var body: some View {
        Button(action: onExpand) {
            HStack(spacing: Spacing.sm) {
                ZStack {
                    RoundedRectangle(cornerRadius: Radius.xs)
                        .fill(Color(hex: "3DAD78").opacity(0.12))
                        .frame(width: 36, height: 36)
                    Image(systemName: "leaf.fill")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Color(hex: "3DAD78"))
                }
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: Spacing.xs) {
                        Text("TECHNIQUE")
                            .font(.system(size: 8, weight: .bold, design: .rounded))
                            .tracking(1)
                            .foregroundStyle(Color(hex: "3DAD78"))
                        if let duration = guide.duration {
                            Text("· \(duration)")
                                .font(.system(size: 8, weight: .medium, design: .rounded))
                                .foregroundStyle(Color.dianeTextSecondary)
                        }
                    }
                    Text(guide.title)
                        .font(.dianeLabel)
                        .foregroundStyle(Color.dianeTextPrimary)
                        .lineLimit(1)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Color.dianeTextPlaceholder)
            }
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.sm)
            .background(
                RoundedRectangle(cornerRadius: Radius.md)
                    .fill(Color.dianeSurface)
                    .overlay(RoundedRectangle(cornerRadius: Radius.md)
                        .strokeBorder(Color(hex: "3DAD78").opacity(0.35), lineWidth: 1))
            )
        }
        .buttonStyle(.plain)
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
                            ZStack {
                                RoundedRectangle(cornerRadius: Radius.md)
                                    .fill(Color(hex: "3DAD78").opacity(0.12))
                                    .frame(width: 52, height: 52)
                                Image(systemName: "leaf.fill")
                                    .font(.system(size: 22, weight: .semibold))
                                    .foregroundStyle(Color(hex: "3DAD78"))
                            }
                            VStack(alignment: .leading, spacing: Spacing.xs) {
                                Text(guide.technique.uppercased())
                                    .font(.system(size: 9, weight: .bold, design: .rounded))
                                    .tracking(1.2)
                                    .foregroundStyle(Color(hex: "3DAD78"))
                                Text(guide.title)
                                    .font(.dianeSubhead)
                                    .foregroundStyle(Color.dianeTextPrimary)
                                if let duration = guide.duration {
                                    HStack(spacing: 4) {
                                        Image(systemName: "clock")
                                            .font(.system(size: 10))
                                        Text(duration)
                                            .font(.dianeCaption)
                                    }
                                    .foregroundStyle(Color.dianeTextSecondary)
                                }
                            }
                        }
                        .padding(.top, Spacing.md)

                        // Steps
                        VStack(alignment: .leading, spacing: Spacing.sm) {
                            Text("STEPS")
                                .font(.system(size: 9, weight: .bold, design: .rounded))
                                .tracking(1.2)
                                .foregroundStyle(Color.dianeTextSecondary)

                            ForEach(Array(guide.steps.enumerated()), id: \.offset) { i, step in
                                HStack(alignment: .top, spacing: Spacing.md) {
                                    Text("\(i + 1)")
                                        .font(.dianeCaption)
                                        .foregroundStyle(.white)
                                        .frame(width: 24, height: 24)
                                        .background(Color(hex: "3DAD78"), in: Circle())
                                    Text(step)
                                        .font(.dianeBody)
                                        .foregroundStyle(Color.dianeTextPrimary)
                                        .fixedSize(horizontal: false, vertical: true)
                                        .lineSpacing(3)
                                }
                                .padding(Spacing.md)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(
                                    RoundedRectangle(cornerRadius: Radius.md)
                                        .fill(Color.dianeSurface)
                                        .overlay(RoundedRectangle(cornerRadius: Radius.md)
                                            .strokeBorder(Color.dianeBorder, lineWidth: 1))
                                )
                            }
                        }

                        // Source
                        if let source = guide.source {
                            HStack(spacing: Spacing.xs) {
                                Image(systemName: "book.closed.fill")
                                    .font(.system(size: 11))
                                    .foregroundStyle(Color.dianeTextSecondary)
                                Text("Based on \(source)")
                                    .font(.dianeCaption)
                                    .foregroundStyle(Color.dianeTextSecondary)
                            }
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
    }
}
