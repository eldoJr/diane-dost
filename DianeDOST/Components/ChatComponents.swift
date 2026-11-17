import SwiftUI

// ─────────────────────────────────────────────
// MARK: - DianeAvatar
// Uses logo-b (dark mode) / logo-w (light mode)
// ─────────────────────────────────────────────
struct DianeAvatar: View {
    var size: CGFloat = 32
    @AppStorage("dianeColorScheme") private var scheme: String = "dark"

    var body: some View {
        Image(scheme == "dark" ? "logo-b" : "logo-w")
            .resizable()
            .scaledToFill()
            .frame(width: size, height: size)
            .clipShape(Circle())
            .overlay(Circle().strokeBorder(Color.dianeBorder, lineWidth: 1))
    }
}

// ─────────────────────────────────────────────
// MARK: - StreamingText
// Character-by-character reveal, cursor via TimelineView
// ─────────────────────────────────────────────
struct StreamingText: View {
    let full: String
    let color: Color
    let onDone: () -> Void

    @State private var displayed = ""
    @State private var done = false

    var body: some View {
        TimelineView(.periodic(from: .now, by: 0.5)) { tl in
            let showCursor = !done && Int(tl.date.timeIntervalSinceReferenceDate * 2) % 2 == 0
            (Text(displayed) + Text(showCursor ? "▌" : "").foregroundStyle(Color.dianePrimary.opacity(0.85)))
                .font(.dianeBody)
                .foregroundStyle(color)
        }
        .onAppear {
            Task {
                for char in full {
                    guard !Task.isCancelled else { break }
                    displayed.append(char)
                    let ns: UInt64
                    switch char {
                    case ".", "!", "?": ns = 60_000_000
                    case ",", ";", ":":  ns = 35_000_000
                    case "\n":           ns = 90_000_000
                    default:             ns = 14_000_000
                    }
                    try? await Task.sleep(nanoseconds: ns)
                }
                done = true
                onDone()
            }
        }
    }
}

// ─────────────────────────────────────────────
// MARK: - ChatBubble
// User: pill, right-aligned, primary gradient
// DIANE: flat leading corner, surface bg
// ─────────────────────────────────────────────
struct ChatBubble: View {
    let message: ChatMessage
    let onStreamDone: () -> Void
    var isUser: Bool { message.role == .user }

    private var dianeShape: UnevenRoundedRectangle {
        UnevenRoundedRectangle(topLeadingRadius: Radius.xs, bottomLeadingRadius: Radius.lg,
                               bottomTrailingRadius: Radius.lg, topTrailingRadius: Radius.lg)
    }
    private var userShape: UnevenRoundedRectangle {
        UnevenRoundedRectangle(topLeadingRadius: Radius.lg, bottomLeadingRadius: Radius.lg,
                               bottomTrailingRadius: Radius.xs, topTrailingRadius: Radius.lg)
    }

    var body: some View {
        HStack(alignment: .bottom, spacing: Spacing.sm) {
            if isUser {
                Spacer(minLength: 64)
            } else {
                DianeAvatar(size: 28)
            }

            Group {
                if !isUser && message.isStreaming {
                    StreamingText(
                        full: message.content,
                        color: Color.dianeTextPrimary,
                        onDone: onStreamDone
                    )
                } else {
                    Text(message.content)
                        .font(.dianeBody)
                        .foregroundStyle(isUser ? Color.white : Color.dianeTextPrimary)
                }
            }
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.sm)
            .background(
                isUser
                    ? AnyShapeStyle(LinearGradient.dianePrimary)
                    : AnyShapeStyle(Color.dianeSurface)
            )
            .clipShape(isUser ? AnyShape(userShape) : AnyShape(dianeShape))
            .overlay(
                Group {
                    if !isUser {
                        dianeShape.strokeBorder(Color.dianeBorder.opacity(0.5), lineWidth: 1)
                    }
                }
            )
            .shadow(color: isUser ? Color.dianePrimary.opacity(0.20) : Color.black.opacity(0.04),
                    radius: 6, y: 2)

            if !isUser {
                Spacer(minLength: 64)
            }
        }
        .transition(
            .asymmetric(
                insertion: .scale(
                    scale: 0.88,
                    anchor: isUser ? .bottomTrailing : .bottomLeading
                ).combined(with: .opacity),
                removal: .opacity
            )
        )
    }
}

// ─────────────────────────────────────────────
// MARK: - TypingIndicator
// ─────────────────────────────────────────────
struct TypingIndicator: View {
    @State private var animating = false

    var body: some View {
        HStack(spacing: Spacing.sm) {
            DianeAvatar(size: 28)
            HStack(spacing: 5) {
                ForEach(0..<3, id: \.self) { i in
                    Circle()
                        .fill(Color.dianeTextPlaceholder)
                        .frame(width: 6, height: 6)
                        .scaleEffect(animating ? 1.0 : 0.5)
                        .opacity(animating ? 1.0 : 0.3)
                        .animation(
                            Motion.default
                                .repeatForever(autoreverses: true)
                                .delay(Double(i) * 0.16),
                            value: animating
                        )
                }
            }
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.sm)
            .background(Color.dianeSurface, in: UnevenRoundedRectangle(topLeadingRadius: Radius.xs, bottomLeadingRadius: Radius.lg, bottomTrailingRadius: Radius.lg, topTrailingRadius: Radius.lg))
            .overlay(
                UnevenRoundedRectangle(topLeadingRadius: Radius.xs, bottomLeadingRadius: Radius.lg, bottomTrailingRadius: Radius.lg, topTrailingRadius: Radius.lg)
                    .strokeBorder(Color.dianeBorder.opacity(0.5), lineWidth: 1)
            )
            Spacer(minLength: 64)
        }
        .onAppear { animating = true }
    }
}

// ─────────────────────────────────────────────
// MARK: - InputBar
// ─────────────────────────────────────────────
struct InputBar: View {
    @Binding var text: String
    var isFocused: FocusState<Bool>.Binding
    let onSend: () -> Void

    private var canSend: Bool { !text.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        HStack(alignment: .bottom, spacing: Spacing.sm) {
            // Text field — starts single-line, grows up to ~5 lines
            TextField("Message Diane…", text: $text, axis: .vertical)
                .font(.dianeBody)
                .foregroundStyle(Color.dianeTextPrimary)
                .lineLimit(1...5)
                .focused(isFocused)
                .padding(.horizontal, Spacing.sm)
                .padding(.vertical, 11)
                .background(
                    RoundedRectangle(cornerRadius: Radius.xl)
                        .fill(Color.dianeSurface)
                        .overlay(
                            RoundedRectangle(cornerRadius: Radius.xl)
                                .strokeBorder(
                                    isFocused.wrappedValue ? Color.dianePrimary.opacity(0.5) : Color.dianeBorder,
                                    lineWidth: 1
                                )
                        )
                )
                .animation(Motion.default, value: isFocused.wrappedValue)

            // Send button — 40pt circle, bottom-aligned with field
            Button(action: onSend) {
                Image(systemName: "arrow.up")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 40, height: 40)
                    .background(
                        canSend
                            ? AnyShapeStyle(LinearGradient.dianePrimary)
                            : AnyShapeStyle(Color.dianeBorder)
                    )
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
            .disabled(!canSend)
            .animation(Motion.default, value: canSend)
        }
    }
}
