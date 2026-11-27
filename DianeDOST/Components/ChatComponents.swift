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
            .scaledToFit()
            .frame(width: size, height: size)
            .clipShape(Circle())
            .accessibilityHidden(true)
    }
}

// ─────────────────────────────────────────────
// MARK: - Markdown renderer
// Parses **bold**, *italic*, - bullets, paragraphs
// ─────────────────────────────────────────────

private enum MDBlock {
    case paragraph(AttributedString)
    case bullet(AttributedString)
    case spacer
}

private func parseMarkdown(_ raw: String, baseColor: Color) -> [MDBlock] {
    let lines = raw.components(separatedBy: "\n")
    var blocks: [MDBlock] = []
    var pendingParagraph: [String] = []

    func flushParagraph() {
        guard !pendingParagraph.isEmpty else { return }
        let joined = pendingParagraph.joined(separator: " ")
        pendingParagraph.removeAll()
        blocks.append(.paragraph(styledString(joined, baseColor: baseColor)))
    }

    for line in lines {
        let trimmed = line.trimmingCharacters(in: .whitespaces)
        if trimmed.isEmpty {
            flushParagraph()
            if blocks.last.map({ if case .spacer = $0 { return true }; return false }) != true {
                blocks.append(.spacer)
            }
        } else if trimmed.hasPrefix("- ") || trimmed.hasPrefix("• ") {
            flushParagraph()
            let content = String(trimmed.dropFirst(2))
            blocks.append(.bullet(styledString(content, baseColor: baseColor)))
        } else if trimmed.hasPrefix("* ") {
            flushParagraph()
            let content = String(trimmed.dropFirst(2))
            blocks.append(.bullet(styledString(content, baseColor: baseColor)))
        } else {
            pendingParagraph.append(trimmed)
        }
    }
    flushParagraph()
    // trim leading/trailing spacers
    return blocks.drop(while: { if case .spacer = $0 { return true }; return false })
                 .reversed()
                 .drop(while: { if case .spacer = $0 { return true }; return false })
                 .reversed()
}

private func styledString(_ raw: String, baseColor: Color) -> AttributedString {
    var result = AttributedString()
    var remaining = raw[raw.startIndex...]

    while !remaining.isEmpty {
        // bold: **text**
        if let boldStart = remaining.range(of: "**"),
           let boldEnd = remaining[boldStart.upperBound...].range(of: "**") {
            // text before
            let before = String(remaining[remaining.startIndex..<boldStart.lowerBound])
            if !before.isEmpty { result += AttributedString(before) }
            // bold segment
            let boldContent = String(remaining[boldStart.upperBound..<boldEnd.lowerBound])
            var boldAttr = AttributedString(boldContent)
            boldAttr.font = .dianeBody.weight(.semibold)
            result += boldAttr
            remaining = remaining[boldEnd.upperBound...]
        }
        // italic: *text* (single)
        else if let iStart = remaining.range(of: "*"),
                let iEnd = remaining[iStart.upperBound...].range(of: "*") {
            let before = String(remaining[remaining.startIndex..<iStart.lowerBound])
            if !before.isEmpty { result += AttributedString(before) }
            let iContent = String(remaining[iStart.upperBound..<iEnd.lowerBound])
            var iAttr = AttributedString(iContent)
            iAttr.font = .dianeBody.italic()
            result += iAttr
            remaining = remaining[iEnd.upperBound...]
        } else {
            result += AttributedString(String(remaining))
            break
        }
    }
    return result
}

struct MarkdownMessage: View {
    let raw: String
    let baseColor: Color

    private var blocks: [MDBlock] { parseMarkdown(raw, baseColor: baseColor) }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            ForEach(Array(blocks.enumerated()), id: \.offset) { _, block in
                switch block {
                case .paragraph(let attr):
                    Text(attr)
                        .font(.dianeBody)
                        .foregroundStyle(baseColor)
                        .fixedSize(horizontal: false, vertical: true)
                case .bullet(let attr):
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Text("•")
                            .font(.dianeBody)
                            .foregroundStyle(Color.dianePrimary)
                        Text(attr)
                            .font(.dianeBody)
                            .foregroundStyle(baseColor)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                case .spacer:
                    Spacer().frame(height: 4)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// ─────────────────────────────────────────────
// MARK: - StreamingText
// Streams raw chars, switches to MarkdownMessage when done
// ─────────────────────────────────────────────
struct StreamingText: View {
    let full: String
    let color: Color
    let onDone: () -> Void

    @State private var displayed = ""
    @State private var done = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Group {
            if done {
                MarkdownMessage(raw: full, baseColor: color)
            } else {
                TimelineView(.periodic(from: .now, by: 0.5)) { tl in
                    let showCursor = Int(tl.date.timeIntervalSinceReferenceDate * 2) % 2 == 0
                    (Text(displayed) + Text(showCursor ? "▌" : "").foregroundStyle(Color.dianePrimary.opacity(0.85)))
                        .font(.dianeBody)
                        .foregroundStyle(color)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
        .onAppear {
            if reduceMotion {
                displayed = full
                done = true
                onDone()
                return
            }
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
// Diane: flat leading corner, surface bg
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

    private var timeLabel: String {
        let time = message.timestamp.formatted(date: .omitted, time: .shortened)
        if Calendar.current.isDateInToday(message.timestamp) { return time }
        return message.timestamp.formatted(.dateTime.month(.abbreviated).day()) + ", " + time
    }

    var body: some View {
        HStack(alignment: .bottom, spacing: Spacing.sm) {
            if isUser {
                Spacer(minLength: 64)
            } else {
                DianeAvatar(size: 28)
            }

            VStack(alignment: isUser ? .trailing : .leading, spacing: Spacing.xs) {
                Group {
                    if !isUser && message.isStreaming {
                        StreamingText(
                            full: message.content,
                            color: Color.dianeTextPrimary,
                            onDone: onStreamDone
                        )
                    } else if !isUser {
                        MarkdownMessage(raw: message.content, baseColor: Color.dianeTextPrimary)
                    } else {
                        Text(message.content)
                            .font(.dianeBody)
                            .foregroundStyle(Color.dianeOnPrimary)
                            .fixedSize(horizontal: false, vertical: true)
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
                            dianeShape.strokeBorder(Color.dianeBorderSubtle, lineWidth: 1)
                        }
                    }
                )
                .shadow(color: isUser ? Color.dianePrimary.opacity(0.20) : Color.black.opacity(0.04),
                        radius: 6, y: 2)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(isUser ? "You" : "Wayfinder"): \(message.content)")

                Text(timeLabel)
                    .font(.dianeCaption)
                    .foregroundStyle(Color.dianeTextSecondary)
                    .padding(.horizontal, Spacing.xs)
                    .accessibilityHidden(true)
            }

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
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: Spacing.sm) {
            DianeAvatar(size: 28)
            HStack(spacing: 5) {
                ForEach(0..<3, id: \.self) { i in
                    Circle()
                        .fill(Color.dianeTextPlaceholder)
                        .frame(width: 6, height: 6)
                        .scaleEffect(animating && !reduceMotion ? 1.0 : 0.75)
                        .opacity(animating && !reduceMotion ? 1.0 : 0.6)
                        .animation(
                            reduceMotion ? nil :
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
                    .strokeBorder(Color.dianeBorderSubtle, lineWidth: 1)
            )
            Spacer(minLength: 64)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Wayfinder is typing")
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
            TextField("", text: $text, prompt: Text("Message Wayfinder…").foregroundColor(Color.dianeTextPlaceholder), axis: .vertical)
                .font(.dianeBody)
                .foregroundStyle(Color.dianeTextPrimary)
                .lineLimit(1...5)
                .focused(isFocused)
                .tint(Color.dianePrimary)
                .padding(.horizontal, Spacing.lg)
                .padding(.vertical, Spacing.md)
                .frame(minHeight: Layout.minTapTarget)
                .background(
                    RoundedRectangle.diane(Radius.xl)
                        .fill(Color.dianeSurface)
                        .overlay(
                            RoundedRectangle.diane(Radius.xl)
                                .strokeBorder(
                                    isFocused.wrappedValue ? Color.dianePrimary : Color.dianeBorder,
                                    lineWidth: isFocused.wrappedValue ? 2 : 1
                                )
                        )
                )
                .contentShape(RoundedRectangle.diane(Radius.xl))
                .onTapGesture { isFocused.wrappedValue = true }
                .dianeAnimation(Motion.default, value: isFocused.wrappedValue)

            // Send button — 40pt circle, bottom-aligned with field
            Button(action: onSend) {
                Image(systemName: "arrow.up")
                    .font(.dianeBody.weight(.bold))
                    .foregroundStyle(Color.dianeOnPrimary)
                    .frame(width: Layout.minTapTarget, height: Layout.minTapTarget)
                    .background(
                        canSend
                            ? AnyShapeStyle(LinearGradient.dianePrimary)
                            : AnyShapeStyle(Color.dianeBorder)
                    )
                    .clipShape(Circle())
            }
            .buttonStyle(DianePressStyle(pressedScale: 0.92))
            .disabled(!canSend)
            .dianeAnimation(Motion.default, value: canSend)
            .accessibilityLabel("Send")
        }
    }
}
