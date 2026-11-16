import SwiftUI

struct ChatView: View {
    let session: Session
    @StateObject private var vm: ChatViewModel
    @State private var inputText = ""
    @State private var showEndConfirm = false
    @State private var showCloseSheet = false
    @FocusState private var inputFocused: Bool
    @Environment(\.dismiss) var dismiss

    init(session: Session) {
        self.session = session
        _vm = StateObject(wrappedValue: ChatViewModel(session: session))
    }

    var body: some View {
        ZStack {
            LinearGradient.dianeBackground.ignoresSafeArea()

            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: Spacing.sm) {
                        if vm.messages.isEmpty {
                            WelcomePrompt()
                                .padding(.top, Spacing.xl)
                        }
                        ForEach(vm.messages) { msg in
                            ChatBubble(message: msg)
                                .id(msg.id)
                                .padding(.horizontal, Spacing.md)
                        }
                        if vm.isTyping {
                            HStack {
                                TypingIndicator()
                                    .padding(.horizontal, Spacing.md)
                                Spacer()
                            }
                            .id("typing")
                        }
                    }
                    .padding(.vertical, Spacing.md)
                }
                .onChange(of: vm.messages.count) {
                    withAnimation { proxy.scrollTo(vm.messages.last?.id, anchor: .bottom) }
                }
                .onChange(of: vm.isTyping) {
                    if vm.isTyping { withAnimation { proxy.scrollTo("typing", anchor: .bottom) } }
                }
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if session.status == .active && !vm.sessionEnded {
                InputBar(text: $inputText, isFocused: $inputFocused) {
                    let content = inputText.trimmingCharacters(in: .whitespaces)
                    guard !content.isEmpty else { return }
                    inputText = ""
                    Task { await vm.send(content: content) }
                }
                .padding(.horizontal, Spacing.md)
                .padding(.vertical, Spacing.sm)
                .background(.ultraThinMaterial)
            }
        }
        .navigationTitle(session.title ?? "Session")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(session.status == .active && !vm.sessionEnded)
        .toolbar {
            if session.status == .active && !vm.sessionEnded {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("End") { showEndConfirm = true }
                        .foregroundStyle(Color.dianeSecondary)
                        .font(.dianeSubhead)
                }
            }
        }
        .confirmationDialog("End this session?", isPresented: $showEndConfirm, titleVisibility: .visible) {
            Button("End Session", role: .destructive) {
                Task {
                    await vm.endSession()
                    showCloseSheet = true
                }
            }
            Button("Cancel", role: .cancel) {}
        }
        .sheet(isPresented: $showCloseSheet) {
            CloseSessionSheet(sessionId: session.id, onDone: { dismiss() })
        }
        .alert("Error", isPresented: .constant(vm.errorMessage != nil)) {
            Button("OK") { vm.errorMessage = nil }
        } message: {
            Text(vm.errorMessage ?? "")
        }
    }
}

// MARK: - Welcome Prompt

struct WelcomePrompt: View {
    var body: some View {
        VStack(spacing: Spacing.sm) {
            Circle()
                .fill(LinearGradient.dianePrimary)
                .frame(width: 56, height: 56)
                .overlay(
                    Text("D")
                        .font(.system(size: 26, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                )
                .shadow(color: Color.dianePrimary.opacity(0.5), radius: 16)

            Text("Hi, I'm DIANE")
                .font(.dianeHeadline)
                .foregroundStyle(Color.dianeTextPrimary)

            Text("I'm here to listen. What's on your mind?")
                .font(.dianeBody)
                .foregroundStyle(Color.dianeTextSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(Spacing.xl)
    }
}

// MARK: - Input Bar

struct InputBar: View {
    @Binding var text: String
    var isFocused: FocusState<Bool>.Binding
    let onSend: () -> Void

    var body: some View {
        HStack(alignment: .bottom, spacing: Spacing.sm) {
            ZStack(alignment: .leading) {
                if text.isEmpty {
                    Text("Message DIANE...")
                        .font(.dianeBody)
                        .foregroundStyle(Color.dianeTextSecondary)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 8)
                        .allowsHitTesting(false)
                }
                TextEditor(text: $text)
                    .font(.dianeBody)
                    .foregroundStyle(Color.dianeTextPrimary)
                    .scrollContentBackground(.hidden)
                    .frame(minHeight: 36, maxHeight: 120)
                    .fixedSize(horizontal: false, vertical: true)
                    .focused(isFocused)
            }
            .padding(.horizontal, Spacing.sm)
            .padding(.vertical, Spacing.xs)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: Radius.xl))
            .overlay(
                RoundedRectangle(cornerRadius: Radius.xl)
                    .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
            )

            Button(action: onSend) {
                Image(systemName: "arrow.up.circle.fill")
                    .font(.system(size: 34))
                    .foregroundStyle(
                        text.trimmingCharacters(in: .whitespaces).isEmpty
                            ? Color.dianeTextSecondary
                            : Color.dianeSecondary
                    )
            }
            .disabled(text.trimmingCharacters(in: .whitespaces).isEmpty)
        }
    }
}

// MARK: - Close Session Sheet

struct CloseSessionSheet: View {
    let sessionId: String
    let onDone: () -> Void

    @StateObject private var sessionVM = SessionViewModel()
    @State private var moodAfter: Double = 5
    @State private var summary = ""
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient.dianeBackground.ignoresSafeArea()

                VStack(spacing: Spacing.xl) {
                    VStack(spacing: Spacing.xs) {
                        Text("Session Complete")
                            .font(.dianeHeadline)
                            .foregroundStyle(Color.dianeTextPrimary)
                        Text("How are you feeling now?")
                            .font(.dianeBody)
                            .foregroundStyle(Color.dianeTextSecondary)
                    }

                    VStack(spacing: Spacing.sm) {
                        Text("\(Int(moodAfter))")
                            .font(.system(size: 56, weight: .bold, design: .rounded))
                            .foregroundStyle(moodColor(for: Int(moodAfter)))

                        Slider(value: $moodAfter, in: 1...10, step: 1)
                            .tint(moodColor(for: Int(moodAfter)))
                            .padding(.horizontal, Spacing.lg)
                    }

                    ZStack(alignment: .topLeading) {
                        if summary.isEmpty {
                            Text("Any final thoughts? (optional)")
                                .font(.dianeBody)
                                .foregroundStyle(Color.dianeTextSecondary)
                                .padding(.horizontal, 5)
                                .padding(.vertical, 8)
                                .allowsHitTesting(false)
                        }
                        TextEditor(text: $summary)
                            .font(.dianeBody)
                            .foregroundStyle(Color.dianeTextPrimary)
                            .scrollContentBackground(.hidden)
                            .frame(minHeight: 80, maxHeight: 160)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(Spacing.md)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: Radius.sm))
                    .padding(.horizontal, Spacing.lg)

                    DianePrimaryButton("Save & Close", isLoading: sessionVM.isLoading) {
                        Task {
                            await sessionVM.closeSession(
                                id: sessionId,
                                moodAfter: Int(moodAfter),
                                summary: summary.isEmpty ? nil : summary
                            )
                            dismiss()
                            onDone()
                        }
                    }
                    .padding(.horizontal, Spacing.lg)

                    Spacer()
                }
                .padding(.top, Spacing.xl)
            }
            .navigationTitle("Close Session")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
