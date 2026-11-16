import SwiftUI

struct AuthView: View {
    @State private var showRegister = false

    var body: some View {
        ZStack {
            LinearGradient.dianeBackground.ignoresSafeArea()
            if showRegister {
                RegisterView(showRegister: $showRegister)
                    .transition(.asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .leading)))
            } else {
                LoginView(showRegister: $showRegister)
                    .transition(.asymmetric(insertion: .move(edge: .leading), removal: .move(edge: .trailing)))
            }
        }
        .animation(Motion.smooth, value: showRegister)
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
            VStack(spacing: Spacing.xxl) {
                Spacer().frame(height: Spacing.xxxl)

                // Logo
                VStack(spacing: Spacing.md) {
                    DianeAvatar(size: 72)

                    VStack(spacing: Spacing.xs) {
                        Text("DIANE")
                            .font(.dianeDisplay)
                            .foregroundStyle(Color.dianeTextPrimary)
                        Text("Your AI companion")
                            .font(.dianeBody)
                            .foregroundStyle(Color.dianeTextSecondary)
                    }
                }

                // Form
                VStack(spacing: Spacing.md) {
                    DianeTextField(placeholder: "Email", text: $email)
                        .keyboardType(.emailAddress)

                    DianeTextField(placeholder: "Password", text: $password, isSecure: true)

                    if let error = vm.errorMessage {
                        DianeErrorBanner(message: error)
                    }

                    DianePrimaryButton("Sign In", isLoading: vm.isLoading) {
                        Task { await vm.login(email: email, password: password) }
                    }
                }
                .padding(.horizontal, Spacing.xl)

                Button { showRegister = true } label: {
                    Text("Don't have an account? ")
                        .foregroundStyle(Color.dianeTextSecondary)
                    + Text("Create one")
                        .foregroundStyle(Color.dianeSecondary)
                }
                .font(.dianeBody)

                Spacer()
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
            VStack(spacing: Spacing.xxl) {
                Spacer().frame(height: Spacing.xxxl)

                VStack(spacing: Spacing.xs) {
                    Text("Create Account")
                        .font(.dianeTitle)
                        .foregroundStyle(Color.dianeTextPrimary)
                    Text("Begin your journey with DIANE")
                        .font(.dianeBody)
                        .foregroundStyle(Color.dianeTextSecondary)
                }

                VStack(spacing: Spacing.md) {
                    DianeTextField(placeholder: "Your name", text: $name)
                        .textInputAutocapitalization(.words)

                    DianeTextField(placeholder: "Email", text: $email)
                        .keyboardType(.emailAddress)

                    DianeTextField(placeholder: "Password", text: $password, isSecure: true)

                    if let error = vm.errorMessage {
                        DianeErrorBanner(message: error)
                    }

                    DianePrimaryButton("Create Account", isLoading: vm.isLoading) {
                        Task { await vm.register(name: name, email: email, password: password) }
                    }
                }
                .padding(.horizontal, Spacing.xl)

                Button { showRegister = false } label: {
                    Text("Already have an account? ")
                        .foregroundStyle(Color.dianeTextSecondary)
                    + Text("Sign in")
                        .foregroundStyle(Color.dianeSecondary)
                }
                .font(.dianeBody)

                Spacer()
            }
        }
        .scrollBounceBehavior(.basedOnSize)
    }
}
