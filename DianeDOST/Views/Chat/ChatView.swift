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

    private var isActive: Bool { session.status == .active && !vm.sessionEnded }

    @ViewBuilder
    private func chatErrorState(message: String) -> some View {
        VStack(spacing: Spacing.lg) {
            ZStack {
                Circle().fill(Color.dianeError.opacity(0.10)).frame(width: 64, height: 64)
                Image(systemName: "wifi.exclamationmark")
                    .font(.system(size: 26, weight: .medium))
                    .foregroundStyle(Color.dianeError)
            }
            VStack(spacing: Spacing.xs) {
                Text("Couldn't connect to Diane")
                    .font(.dianeSubhead)
                    .foregroundStyle(Color.dianeTextPrimary)
                Text(message)
                    .font(.dianeCaption)
                    .foregroundStyle(Color.dianeTextSecondary)
                    .multilineTextAlignment(.center)
            }
            Button {
                vm.errorMessage = nil
                vm.refresh()
            } label: {
                HStack(spacing: Spacing.xs) {
                    Image(systemName: "arrow.clockwise")
                        .font(.system(size: 12, weight: .semibold))
                    Text("Try Again")
                        .font(.dianeLabel)
                }
                .foregroundStyle(.white)
                .padding(.horizontal, Spacing.xl)
                .padding(.vertical, Spacing.sm)
                .background(LinearGradient.dianePrimary, in: Capsule())
                .shadow(color: Color.dianePrimary.opacity(0.30), radius: 8, y: 3)
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity)
    }

    var body: some View {
        ZStack {
            LinearGradient.dianeBackground.ignoresSafeArea()

            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: Spacing.sm) {
                        ForEach(vm.messages) { msg in
                            ChatBubble(message: msg, onStreamDone: { vm.finishStreaming(id: msg.id) })
                                .id(msg.id)
                                .padding(.horizontal, Spacing.md)
                        }
                        if vm.isTyping {
                            TypingIndicator()
                                .padding(.horizontal, Spacing.md)
                                .id("typing")
                                .transition(.asymmetric(
                                    insertion: .scale(scale: 0.88, anchor: .bottomLeading).combined(with: .opacity),
                                    removal: .opacity
                                ))
                        }
                        if vm.messages.isEmpty && !vm.isTyping && !vm.isLoadingHistory,
                           let error = vm.errorMessage {
                            chatErrorState(message: error)
                                .padding(.horizontal, Spacing.lg)
                                .padding(.top, Spacing.xxl)
                                .id("error")
                        }
                    }
                    .padding(.vertical, Spacing.md)
                    .animation(.spring(response: 0.4, dampingFraction: 0.72), value: vm.messages.count)
                    .animation(.spring(response: 0.35, dampingFraction: 0.8), value: vm.isTyping)
                }
                .scrollDismissesKeyboard(.interactively)
                .onChange(of: vm.messages.count) {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.72)) {
                        proxy.scrollTo(vm.messages.last?.id, anchor: .bottom)
                    }
                }
                .onChange(of: vm.isTyping) {
                    if vm.isTyping {
                        withAnimation(Motion.smooth) { proxy.scrollTo("typing", anchor: .bottom) }
                    }
                }
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if isActive {
                VStack(spacing: 0) {
                    Rectangle().fill(Color.dianeBorderSubtle).frame(height: 1)
                    if !vm.quickReplies.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: Spacing.xs) {
                                ForEach(vm.quickReplies, id: \.self) { reply in
                                    Button {
                                        inputText = reply
                                        let content = reply
                                        inputText = ""
                                        Task { await vm.send(content: content) }
                                    } label: {
                                        Text(reply)
                                            .font(.dianeCaption)
                                            .foregroundStyle(Color.dianePrimary)
                                            .padding(.horizontal, Spacing.md)
                                            .padding(.vertical, Spacing.sm)
                                            .background(
                                                Capsule()
                                                    .fill(Color.dianePrimary.opacity(0.08))
                                                    .overlay(Capsule().strokeBorder(Color.dianePrimary.opacity(0.25), lineWidth: 1))
                                            )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal, Spacing.md)
                            .padding(.vertical, Spacing.sm)
                        }
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                    InputBar(text: $inputText, isFocused: $inputFocused) {
                        let content = inputText.trimmingCharacters(in: .whitespaces)
                        guard !content.isEmpty else { return }
                        inputText = ""
                        Task { await vm.send(content: content) }
                    }
                    .padding(.horizontal, Spacing.md)
                    .padding(.vertical, Spacing.sm)
                    .background(Color.dianeChrome)
                }
                .animation(Motion.smooth, value: vm.quickReplies.isEmpty)
            }
        }
        .navigationBarBackButtonHidden(true)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Menu {
                    Button(action: { dismiss() }) {
                        Label("Back", systemImage: "chevron.left")
                    }
                    if isActive {
                        Divider()
                        Button(role: .destructive, action: { showEndConfirm = true }) {
                            Label("End Session", systemImage: "stop.circle")
                        }
                    }
                } label: {
                    HStack(spacing: Spacing.sm) {
                        ZStack(alignment: .bottomTrailing) {
                            DianeAvatar(size: 32)
                            if isActive {
                                Circle()
                                    .fill(Color.dianeSuccess)
                                    .frame(width: 9, height: 9)
                                    .overlay(Circle().strokeBorder(Color.dianeChrome, lineWidth: 1.5))
                            }
                        }
                        VStack(alignment: .leading, spacing: 1) {
                            Text("Diane")
                                .font(.dianeSubhead)
                                .foregroundStyle(Color.dianeTextPrimary)
                            Text(isActive ? "Active now" : (session.title ?? "Session"))
                                .font(.dianeCaption)
                                .foregroundStyle(isActive ? Color.dianeSuccess : Color.dianeTextSecondary)
                                .lineLimit(1)
                        }
                    }
                }
                .menuStyle(.button)
                .buttonStyle(.plain)
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { vm.refresh() }) {
                    Image(systemName: "arrow.clockwise")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Color.dianeTextSecondary)
                        .frame(width: 32, height: 32)
                        .overlay(Circle().strokeBorder(Color.dianeBorder, lineWidth: 1))
                }
                .buttonStyle(.plain)
            }
        }
        .toolbarBackground(Color.dianeChrome, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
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
        .alert("Error", isPresented: Binding(
            get: { vm.errorMessage != nil && !vm.messages.isEmpty },
            set: { if !$0 { vm.errorMessage = nil } }
        )) {
            Button("OK") { vm.errorMessage = nil }
        } message: {
            Text(vm.errorMessage ?? "")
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
                            .font(.dianeSubhead)
                            .foregroundStyle(Color.dianeTextPrimary)
                        Text("How are you feeling now?")
                            .font(.dianeBodySmall)
                            .foregroundStyle(Color.dianeTextSecondary)
                    }

                    VStack(spacing: Spacing.sm) {
                        Text("\(Int(moodAfter))")
                            .font(.system(size: 48, weight: .bold, design: .rounded))
                            .foregroundStyle(moodColor(for: Int(moodAfter)))
                        Slider(value: $moodAfter, in: 1...10, step: 1)
                            .tint(moodColor(for: Int(moodAfter)))
                            .padding(.horizontal, Spacing.lg)
                    }

                    ZStack(alignment: .topLeading) {
                        if summary.isEmpty {
                            Text("Any final thoughts? (optional)")
                                .font(.dianeBody)
                                .foregroundStyle(Color.dianeTextPlaceholder)
                                .padding(.horizontal, 5)
                                .padding(.vertical, 8)
                                .allowsHitTesting(false)
                        }
                        TextEditor(text: $summary)
                            .font(.dianeBody)
                            .foregroundStyle(Color.dianeTextPrimary)
                            .scrollContentBackground(.hidden)
                            .frame(minHeight: 72, maxHeight: 140)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(Spacing.md)
                    .background(
                        RoundedRectangle(cornerRadius: Radius.md)
                            .fill(Color.dianeSurface)
                            .overlay(RoundedRectangle(cornerRadius: Radius.md)
                                .strokeBorder(Color.dianeBorder, lineWidth: 1))
                    )
                    .padding(.horizontal, Spacing.lg)

                    Button {
                        Task {
                            await sessionVM.closeSession(
                                id: sessionId,
                                moodAfter: Int(moodAfter),
                                summary: summary.isEmpty ? nil : summary
                            )
                            dismiss()
                            onDone()
                        }
                    } label: {
                        ZStack {
                            if sessionVM.isLoading {
                                ProgressView().tint(.white)
                            } else {
                                Text("Save & Close")
                                    .font(.dianeLabel)
                                    .foregroundStyle(.white)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, Spacing.sm)
                        .background(LinearGradient.dianePrimary, in: RoundedRectangle(cornerRadius: Radius.md))
                        .shadow(color: Color.dianePrimary.opacity(0.28), radius: 8, y: 3)
                    }
                    .buttonStyle(.plain)
                    .disabled(sessionVM.isLoading)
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
