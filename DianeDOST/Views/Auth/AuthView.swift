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
        .animation(Motion.smooth, value: showRegister)
    }
}

// MARK: - App Icon Logo
// Apple app icon corner radius = size × 0.2237 (continuous squircle)

private struct AppIconLogo: View {
    @AppStorage("dianeColorScheme") private var scheme: String = "dark"
    private let size: CGFloat = 80

    var body: some View {
        Image(scheme == "dark" ? "logo-b" : "logo-w")
            .resizable()
            .scaledToFill()
            .frame(width: size, height: size)
            .clipShape(RoundedRectangle(cornerRadius: size * 0.2237, style: .continuous))
    }
}

// MARK: - Auth Field
// Apple-style: filled background, no border, generous height

private struct AuthField: View {
    let placeholder: String
    @Binding var text: String
    var isSecure: Bool = false
    var keyboard: UIKeyboardType = .default

    var body: some View {
        Group {
            if isSecure {
                SecureField(placeholder, text: $text)
            } else {
                TextField(placeholder, text: $text)
                    .keyboardType(keyboard)
            }
        }
        .font(.system(size: 17, weight: .regular, design: .rounded))
        .foregroundStyle(Color.dianeTextPrimary)
        .tint(Color.dianePrimary)
        .padding(.horizontal, 16)
        .frame(height: 50)
        .background(Color.dianeSurfaceRaised, in: RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
        .autocorrectionDisabled()
        .textInputAutocapitalization(.never)
    }
}

// MARK: - Login

struct LoginView: View {
    @Binding var showRegister: Bool
    @StateObject private var vm = AuthViewModel()
    @State private var email = ""
    @State private var password = ""

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {

                // ── Hero ──────────────────────────────────────────────
                VStack(spacing: Spacing.lg) {
                    AppIconLogo()

                    VStack(spacing: 6) {
                        Text("Wayfinder")
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundStyle(Color.dianeTextPrimary)
                        Text("Your AI mental wellness companion")
                            .font(.system(size: 15, weight: .regular, design: .rounded))
                            .foregroundStyle(Color.dianeTextSecondary)
                    }
                }
                .padding(.top, 72)
                .padding(.bottom, 48)

                // ── Form ──────────────────────────────────────────────
                VStack(spacing: Spacing.sm) {
                    AuthField(placeholder: "Email", text: $email, keyboard: .emailAddress)
                    AuthField(placeholder: "Password", text: $password, isSecure: true)
                }
                .padding(.horizontal, Spacing.lg)

                // ── Error ─────────────────────────────────────────────
                if let error = vm.errorMessage {
                    DianeErrorBanner(message: error)
                        .padding(.horizontal, Spacing.lg)
                        .padding(.top, Spacing.md)
                        .transition(.opacity.combined(with: .move(edge: .top)))
                }

                // ── CTA ───────────────────────────────────────────────
                Button {
                    Task { await vm.login(email: email, password: password) }
                } label: {
                    ZStack {
                        if vm.isLoading {
                            ProgressView().tint(.white)
                        } else {
                            Text("Sign In")
                                .font(.system(size: 17, weight: .semibold, design: .rounded))
                                .foregroundStyle(.white)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(LinearGradient.dianePrimary, in: RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
                    .shadow(color: Color.dianePrimary.opacity(0.30), radius: 12, y: 4)
                }
                .buttonStyle(.plain)
                .disabled(vm.isLoading)
                .padding(.horizontal, Spacing.lg)
                .padding(.top, Spacing.xl)
                .animation(Motion.default, value: vm.isLoading)

                // ── Switch ────────────────────────────────────────────
                Button { showRegister = true } label: {
                    Text("Don't have an account? ")
                        .foregroundStyle(Color.dianeTextSecondary)
                    + Text("Sign up")
                        .foregroundStyle(Color.dianePrimary)
                        .bold()
                }
                .font(.system(size: 15, weight: .regular, design: .rounded))
                .padding(.top, Spacing.xxl)

                // ── Footer ───────────────────────────────────────────
                Text("Made by Eldo")
                    .font(.system(size: 12, weight: .regular, design: .rounded))
                    .foregroundStyle(Color.dianeTextDisabled)
                    .padding(.top, Spacing.xxxl)
                    .padding(.bottom, Spacing.xl)
            }
        }
        .scrollBounceBehavior(.basedOnSize)
    }
}

// MARK: - Register

struct RegisterView: View {
    @Binding var showRegister: Bool
    @StateObject private var vm = AuthViewModel()
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {

                // ── Hero ──────────────────────────────────────────────
                VStack(spacing: Spacing.lg) {
                    AppIconLogo()

                    VStack(spacing: 6) {
                        Text("Create Account")
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundStyle(Color.dianeTextPrimary)
                        Text("Begin your wellness journey today")
                            .font(.system(size: 15, weight: .regular, design: .rounded))
                            .foregroundStyle(Color.dianeTextSecondary)
                    }
                }
                .padding(.top, 72)
                .padding(.bottom, 48)

                // ── Form ──────────────────────────────────────────────
                VStack(spacing: Spacing.sm) {
                    AuthField(placeholder: "Full name", text: $name)
                        .textInputAutocapitalization(.words)
                    AuthField(placeholder: "Email", text: $email, keyboard: .emailAddress)
                    AuthField(placeholder: "Password", text: $password, isSecure: true)
                }
                .padding(.horizontal, Spacing.lg)

                // ── Error ─────────────────────────────────────────────
                if let error = vm.errorMessage {
                    DianeErrorBanner(message: error)
                        .padding(.horizontal, Spacing.lg)
                        .padding(.top, Spacing.md)
                        .transition(.opacity.combined(with: .move(edge: .top)))
                }

                // ── CTA ───────────────────────────────────────────────
                Button {
                    Task { await vm.register(name: name, email: email, password: password) }
                } label: {
                    ZStack {
                        if vm.isLoading {
                            ProgressView().tint(.white)
                        } else {
                            Text("Create Account")
                                .font(.system(size: 17, weight: .semibold, design: .rounded))
                                .foregroundStyle(.white)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(LinearGradient.dianePrimary, in: RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
                    .shadow(color: Color.dianePrimary.opacity(0.30), radius: 12, y: 4)
                }
                .buttonStyle(.plain)
                .disabled(vm.isLoading)
                .padding(.horizontal, Spacing.lg)
                .padding(.top, Spacing.xl)
                .animation(Motion.default, value: vm.isLoading)

                // ── Switch ────────────────────────────────────────────
                Button { showRegister = false } label: {
                    Text("Already have an account? ")
                        .foregroundStyle(Color.dianeTextSecondary)
                    + Text("Sign in")
                        .foregroundStyle(Color.dianePrimary)
                        .bold()
                }
                .font(.system(size: 15, weight: .regular, design: .rounded))
                .padding(.top, Spacing.xxl)

                // ── Footer ───────────────────────────────────────────
                Text("Made by Eldo")
                    .font(.system(size: 12, weight: .regular, design: .rounded))
                    .foregroundStyle(Color.dianeTextDisabled)
                    .padding(.top, Spacing.xxxl)
                    .padding(.bottom, Spacing.xl)
            }
        }
        .scrollBounceBehavior(.basedOnSize)
    }
}
