import SwiftUI

// ─────────────────────────────────────────────
// MARK: - TypingIndicator
// ─────────────────────────────────────────────
struct TypingIndicator: View {
    @State private var animating = false

    var body: some View {
        HStack(spacing: Spacing.xs + 2) {
            ForEach(0..<3, id: \.self) { i in
                Circle()
                    .fill(Color.dianeSecondary)
                    .frame(width: 7, height: 7)
                    .scaleEffect(animating ? 1.0 : 0.6)
                    .opacity(animating ? 1.0 : 0.4)
                    .animation(
                        Motion.default
                            .repeatForever(autoreverses: true)
                            .delay(Double(i) * 0.18),
                        value: animating
                    )
            }
        }
        .padding(.horizontal, Spacing.lg)
        .padding(.vertical, Spacing.md)
        .background(
            RoundedRectangle(cornerRadius: Radius.lg)
                .fill(Color.dianeSurface)
                .overlay(
                    RoundedRectangle(cornerRadius: Radius.lg)
                        .strokeBorder(Color.dianeBorder.opacity(0.4), lineWidth: 1)
                )
        )
        .onAppear { animating = true }
    }
}

// ─────────────────────────────────────────────
// MARK: - ChatBubble
// ─────────────────────────────────────────────
struct ChatBubble: View {
    let message: ChatMessage

    var isUser: Bool { message.role == .user }

    var body: some View {
        HStack(alignment: .bottom, spacing: Spacing.sm) {
            if isUser { Spacer(minLength: 56) }

            if !isUser {
                DianeAvatar(size: 28)
            }

            Text(message.content)
                .font(.dianeBody)
                .foregroundStyle(isUser ? .white : Color.dianeTextPrimary)
                .padding(.horizontal, Spacing.lg)
                .padding(.vertical, Spacing.md)
                .background(
                    RoundedRectangle(cornerRadius: Radius.lg)
                        .fill(isUser
                              ? AnyShapeStyle(LinearGradient.dianePrimary)
                              : AnyShapeStyle(Color.dianeSurface))
                        .overlay(
                            RoundedRectangle(cornerRadius: Radius.lg)
                                .strokeBorder(
                                    isUser ? Color.clear : Color.dianeBorder.opacity(0.4),
                                    lineWidth: 1
                                )
                        )
                )
                .dianeElevation(isUser ? Elevation.action : Elevation.low)

            if !isUser { Spacer(minLength: 56) }
        }
    }
}

// ─────────────────────────────────────────────
// MARK: - DianeAvatar
// ─────────────────────────────────────────────
struct DianeAvatar: View {
    var size: CGFloat = 40

    var body: some View {
        ZStack {
            Circle()
                .fill(LinearGradient.dianePrimary)
                .frame(width: size, height: size)
            Text("D")
                .font(.system(size: size * 0.45, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
        }
        .dianeElevation(Elevation.action)
    }
}
