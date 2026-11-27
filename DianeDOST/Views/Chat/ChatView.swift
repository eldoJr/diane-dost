import SwiftUI

struct ChatView: View {
    let session: Session
    @StateObject private var vm: ChatViewModel
    @State private var inputText = ""
    @State private var showEndConfirm = false
    @State private var showCloseSheet = false
    @State private var showGuideSheet = false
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
            Image(systemName: "wifi.exclamationmark")
                .font(.dianeHeadline)
                .foregroundStyle(Color.dianeError)
                .frame(width: 64, height: 64)
                .background(Color.dianeError.opacity(0.12), in: Circle())
                .accessibilityHidden(true)
            VStack(spacing: Spacing.xs) {
                Text("Couldn't connect to Diane")
                    .font(.dianeSubhead)
                    .foregroundStyle(Color.dianeTextPrimary)
                Text(message)
                    .font(.dianeBodySmall)
                    .foregroundStyle(Color.dianeTextSecondary)
                    .multilineTextAlignment(.center)
            }
            Button {
                vm.errorMessage = nil
                vm.refresh()
            } label: {
                Label("Try Again", systemImage: "arrow.clockwise")
                    .font(.dianeLabel)
                    .foregroundStyle(Color.dianeOnPrimary)
                    .padding(.horizontal, Spacing.xl)
                    .frame(minHeight: Layout.minTapTarget)
                    .background(LinearGradient.dianePrimary, in: Capsule())
                    .contentShape(Capsule())
            }
            .buttonStyle(DianePressStyle())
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
                        if vm.isCrisis {
                            CrisisBanner()
                                .padding(.horizontal, Spacing.md)
                                .id("crisis")
                                .transition(.move(edge: .bottom).combined(with: .opacity))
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
                    .dianeAnimation(.spring(response: 0.4, dampingFraction: 0.72), value: vm.messages.count)
                    .dianeAnimation(.spring(response: 0.35, dampingFraction: 0.8), value: vm.isTyping)
                }
                .scrollDismissesKeyboard(.interactively)
                .onChange(of: vm.messages.count) {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.72)) {
                        proxy.scrollTo(vm.messages.last?.id, anchor: .bottom)
                    }
                }
                .onChange(of: vm.isTyping) {
                    if vm.isTyping {
                        withAnimation(.spring(response: 0.45, dampingFraction: 0.75)) {
                            proxy.scrollTo("typing", anchor: .bottom)
                        }
                    }
                }
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if isActive {
                VStack(spacing: 0) {
                    Rectangle().fill(Color.dianeBorderSubtle).frame(height: 1)
                    if let guide = vm.latestGuide {
                        GuideCard(guide: guide) { showGuideSheet = true }
                            .padding(.horizontal, Spacing.md)
                            .padding(.top, Spacing.sm)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                    if !vm.quickReplies.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: Spacing.xs) {
                                ForEach(vm.quickReplies, id: \.self) { reply in
                                    Button {
                                        inputText = ""
                                        Task { await vm.send(content: reply) }
                                    } label: {
                                        Text(reply)
                                            .font(.dianeLabel)
                                            .foregroundStyle(Color.dianePrimary)
                                            .padding(.horizontal, Spacing.md)
                                            .frame(minHeight: 36)
                                            .background(
                                                Capsule()
                                                    .fill(Color.dianePrimary.opacity(0.10))
                                                    .overlay(Capsule().strokeBorder(Color.dianePrimary.opacity(0.30), lineWidth: 1))
                                            )
                                            .frame(minHeight: Layout.minTapTarget)
                                            .contentShape(Rectangle())
                                    }
                                    .buttonStyle(DianePressStyle())
                                }
                            }
                            .padding(.horizontal, Spacing.md)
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
                    .background(DianeMaterial.bar)
                }
                .dianeAnimation(Motion.smooth, value: vm.quickReplies.isEmpty)
            } else if session.status == .closed || session.status == .archived || vm.sessionEnded {
                Label("This session has ended", systemImage: "checkmark.circle")
                    .font(.dianeBodySmall)
                    .foregroundStyle(Color.dianeTextSecondary)
                    .frame(maxWidth: .infinity, minHeight: Layout.minTapTarget + Spacing.sm)
                    .background(DianeMaterial.bar)
                    .overlay(alignment: .top) {
                        Rectangle().fill(Color.dianeBorderSubtle).frame(height: 1)
                    }
            }
        }
        .navigationBarBackButtonHidden(true)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: { dismiss() }) {
                    Image(systemName: "chevron.left")
                        .font(.dianeSubhead)
                        .foregroundStyle(Color.dianeTextPrimary)
                        .frame(width: Layout.minTapTarget, height: Layout.minTapTarget, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(DianePressStyle(pressedScale: 1))
                .accessibilityLabel("Back")
            }
            ToolbarItem(placement: .principal) {
                ZStack(alignment: .bottomTrailing) {
                    DianeAvatar(size: 36)
                        .clipShape(Circle())
                    if isActive {
                        Circle()
                            .fill(Color.dianeSuccess)
                            .frame(width: 10, height: 10)
                            .overlay(Circle().strokeBorder(Color.dianeChrome, lineWidth: 1.5))
                    }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(isActive ? "Wayfinder, online" : "Wayfinder")
            }
            ToolbarItemGroup(placement: .navigationBarTrailing) {
                Button(action: { vm.refresh() }) {
                    Image(systemName: "arrow.clockwise")
                        .font(.dianeBody.weight(.semibold))
                        .foregroundStyle(Color.dianeTextSecondary)
                        .frame(width: Layout.minTapTarget, height: Layout.minTapTarget)
                        .contentShape(Rectangle())
                }
                .buttonStyle(DianePressStyle(pressedScale: 1))
                .accessibilityLabel("Refresh messages")
                if isActive {
                    Button(action: { showEndConfirm = true }) {
                        Image(systemName: "square.and.arrow.down")
                            .font(.dianeBody.weight(.semibold))
                            .foregroundStyle(Color.dianeTextSecondary)
                            .frame(width: Layout.minTapTarget, height: Layout.minTapTarget)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(DianePressStyle(pressedScale: 1))
                    .accessibilityLabel("End session")
                }
            }
        }
        .toolbarBackground(DianeMaterial.bar, for: .navigationBar)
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
        .sheet(isPresented: $showGuideSheet) {
            if let guide = vm.latestGuide {
                GuideDetailSheet(guide: guide)
            }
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
    @ScaledMetric(relativeTo: .largeTitle) private var scoreSize: CGFloat = 56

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
                            .font(.system(size: scoreSize, weight: .bold, design: .rounded))
                            .foregroundStyle(moodColor(for: Int(moodAfter)))
                            .contentTransition(.numericText())
                            .accessibilityHidden(true)
                        Slider(value: $moodAfter, in: 1...10, step: 1)
                            .tint(moodColor(for: Int(moodAfter)))
                            .padding(.horizontal, Spacing.lg)
                            .accessibilityLabel("Mood after session")
                            .accessibilityValue("\(Int(moodAfter)) out of 10")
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
                    .dianeCardStyle(radius: Radius.md, elevation: Elevation.low)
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
        .presentationDetents([.large])
        .presentationCornerRadius(Radius.xl)
    }
}
