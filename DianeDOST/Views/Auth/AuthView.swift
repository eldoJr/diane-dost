import SwiftUI

struct AuthView: View {
    @State private var showRegister = false

    var body: some View {
        ZStack {
            Color.dianeBackground.ignoresSafeArea()
            if showRegister {
                RegisterView(showRegister: $showRegister)
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing).combined(with: .opacity),
                        removal:   .move(edge: .leading).combined(with: .opacity)
                    ))
            } else {
                LoginView(showRegister: $showRegister)
                    .transition(.asymmetric(
                        insertion: .move(edge: .leading).combined(with: .opacity),
                        removal:   .move(edge: .trailing).combined(with: .opacity)
                    ))
            }
        }
        .dianeAnimation(Motion.smooth, value: showRegister)
    }
}

// MARK: - App Icon Logo
// Apple app icon corner radius = size × 0.2237 (continuous squircle)

private struct AppIconLogo: View {
    @AppStorage("dianeColorScheme") private var scheme: String = "dark"
    private let size: CGFloat = 88

    var body: some View {
        Image(scheme == "dark" ? "logo-b" : "logo-w")
            .resizable()
            .scaledToFill()
            .frame(width: size, height: size)
            .clipShape(RoundedRectangle(cornerRadius: size * 0.2237, style: .continuous))
            .dianeElevation(Elevation.mid)
            .accessibilityHidden(true)
    }
}

// MARK: - Auth Field
// Filled (no border) like iOS Settings fields. Violet ring while focused.

private struct AuthField: View {
    let placeholder: String
    @Binding var text: String
    var isSecure: Bool = false
    var keyboard: UIKeyboardType = .default
    var contentType: UITextContentType? = nil
    var capitalization: TextInputAutocapitalization = .never
    var submitLabel: SubmitLabel = .next
    var isFocused: Bool = false

    var body: some View {
        Group {
            if isSecure {
                SecureField("", text: $text, prompt: prompt)
            } else {
                TextField("", text: $text, prompt: prompt)
                    .keyboardType(keyboard)
            }
        }
        .textContentType(contentType)
        .textInputAutocapitalization(capitalization)
        .autocorrectionDisabled()
        .submitLabel(submitLabel)
        .font(.dianeSubhead.weight(.regular))
        .foregroundStyle(Color.dianeTextPrimary)
        .tint(Color.dianePrimary)
        .padding(.horizontal, Spacing.lg)
        .frame(minHeight: 52)
        .background(Color.dianeSurface, in: RoundedRectangle.diane(Radius.md))
        .overlay(
            RoundedRectangle.diane(Radius.md)
                .strokeBorder(isFocused ? Color.dianePrimary : Color.dianeBorderSubtle,
                              lineWidth: isFocused ? 2 : 1)
        )
        .dianeAnimation(Motion.fast, value: isFocused)
        .accessibilityLabel(placeholder)
    }

    private var prompt: Text {
        Text(placeholder).foregroundColor(Color.dianeTextPlaceholder)
    }
}

// MARK: - Auth Layout
// Shared hero + form + CTA + switch link for Sign In and Create Account.

private struct AuthLayout<Fields: View>: View {
    let title: String
    let subtitle: String
    let ctaTitle: String
    let switchPrompt: String
    let switchAction: String
    let isLoading: Bool
    let errorMessage: String?
    let canSubmit: Bool
    let onSubmit: () -> Void
    let onSwitch: () -> Void
    @ViewBuilder let fields: Fields

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {

                // Hero
                VStack(spacing: Spacing.lg) {
                    AppIconLogo()
                    VStack(spacing: Spacing.sm) {
                        Text(title)
                            .font(.dianeTitle)
                            .foregroundStyle(Color.dianeTextPrimary)
                            .multilineTextAlignment(.center)
                            .accessibilityAddTraits(.isHeader)
                        Text(subtitle)
                            .font(.dianeBody)
                            .foregroundStyle(Color.dianeTextSecondary)
                            .multilineTextAlignment(.center)
                    }
                }
                .padding(.top, Spacing.xxxl + Spacing.xl)
                .padding(.bottom, Spacing.xxxl)

                // Form
                VStack(spacing: Spacing.sm) {
                    fields
                }

                // Error
                if let errorMessage {
                    DianeErrorBanner(message: errorMessage)
                        .padding(.top, Spacing.md)
                        .transition(.opacity.combined(with: .move(edge: .top)))
                }

                // Primary action
                DianePrimaryButton(ctaTitle, isLoading: isLoading, action: onSubmit)
                    .disabled(!canSubmit)
                    .padding(.top, Spacing.xl)

                // Switch between sign in / sign up
                Button(action: onSwitch) {
                    (Text(switchPrompt + " ").foregroundStyle(Color.dianeTextSecondary)
                     + Text(switchAction).foregroundStyle(Color.dianePrimary).bold())
                        .font(.dianeBody)
                        .frame(maxWidth: .infinity, minHeight: Layout.minTapTarget)
                        .contentShape(Rectangle())
                }
                .buttonStyle(DianePressStyle(pressedScale: 1))
                .padding(.top, Spacing.lg)

                Text("Made by Eldo")
                    .font(.dianeLabel)
                    .foregroundStyle(Color.dianeTextSecondary)
                    .padding(.top, Spacing.xxxl)
                    .padding(.bottom, Spacing.xl)
            }
            .padding(.horizontal, Spacing.xl)
            .frame(maxWidth: 480)
            .frame(maxWidth: .infinity)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollDismissesKeyboard(.interactively)
        .dianeAnimation(Motion.default, value: errorMessage)
    }
}

// MARK: - Login

struct LoginView: View {
    @Binding var showRegister: Bool
    @StateObject private var vm = AuthViewModel()
    @State private var email = ""
    @State private var password = ""
    @FocusState private var focus: Field?

    private enum Field { case email, password }

    private var canSubmit: Bool { !email.isEmpty && !password.isEmpty }

    var body: some View {
        AuthLayout(
            title: "Wayfinder",
            subtitle: "Your AI mental wellness companion",
            ctaTitle: "Sign In",
            switchPrompt: "Don't have an account?",
            switchAction: "Sign up",
            isLoading: vm.isLoading,
            errorMessage: vm.errorMessage,
            canSubmit: canSubmit,
            onSubmit: submit,
            onSwitch: { showRegister = true }
        ) {
            AuthField(placeholder: "Email", text: $email,
                      keyboard: .emailAddress, contentType: .emailAddress,
                      isFocused: focus == .email)
                .focused($focus, equals: .email)
                .onSubmit { focus = .password }

            AuthField(placeholder: "Password", text: $password, isSecure: true,
                      contentType: .password, submitLabel: .go,
                      isFocused: focus == .password)
                .focused($focus, equals: .password)
                .onSubmit { if canSubmit { submit() } }
        }
    }

    private func submit() {
        focus = nil
        Task { await vm.login(email: email, password: password) }
    }
}

// MARK: - Register

struct RegisterView: View {
    @Binding var showRegister: Bool
    @StateObject private var vm = AuthViewModel()
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    @FocusState private var focus: Field?

    private enum Field { case name, email, password }

    private var canSubmit: Bool { !name.isEmpty && !email.isEmpty && !password.isEmpty }

    var body: some View {
        AuthLayout(
            title: "Create Account",
            subtitle: "Begin your wellness journey today",
            ctaTitle: "Create Account",
            switchPrompt: "Already have an account?",
            switchAction: "Sign in",
            isLoading: vm.isLoading,
            errorMessage: vm.errorMessage,
            canSubmit: canSubmit,
            onSubmit: submit,
            onSwitch: { showRegister = false }
        ) {
            AuthField(placeholder: "Full name", text: $name,
                      contentType: .name, capitalization: .words,
                      isFocused: focus == .name)
                .focused($focus, equals: .name)
                .onSubmit { focus = .email }

            AuthField(placeholder: "Email", text: $email,
                      keyboard: .emailAddress, contentType: .emailAddress,
                      isFocused: focus == .email)
                .focused($focus, equals: .email)
                .onSubmit { focus = .password }

            AuthField(placeholder: "Password", text: $password, isSecure: true,
                      contentType: .newPassword, submitLabel: .go,
                      isFocused: focus == .password)
                .focused($focus, equals: .password)
                .onSubmit { if canSubmit { submit() } }
        }
    }

    private func submit() {
        focus = nil
        Task { await vm.register(name: name, email: email, password: password) }
    }
}
