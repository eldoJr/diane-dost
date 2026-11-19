import SwiftUI

// ─────────────────────────────────────────────
// MARK: - DianeCard
// Gestalt: radius-large (16), floating shadow
// ─────────────────────────────────────────────
struct DianeCard<Content: View>: View {
    var elevated: Bool = false
    let content: Content

    init(elevated: Bool = false, @ViewBuilder content: () -> Content) {
        self.elevated = elevated
        self.content = content()
    }

    var body: some View {
        content
            .padding(Spacing.lg)
            .background(
                RoundedRectangle(cornerRadius: Radius.lg)
                    .fill(elevated ? Color.dianeSurfaceRaised : Color.dianeSurface)
                    .overlay(
                        RoundedRectangle(cornerRadius: Radius.lg)
                            .strokeBorder(Color.dianeBorder, lineWidth: 1)
                    )
            )
            .dianeElevation(elevated ? Elevation.mid : Elevation.low)
    }
}

// ─────────────────────────────────────────────
// MARK: - DianePrimaryButton
// Gestalt: radius-default (8), motion-default
// ─────────────────────────────────────────────
struct DianePrimaryButton: View {
    let title: String
    var isLoading: Bool = false
    let action: () -> Void

    init(_ title: String, isLoading: Bool = false, action: @escaping () -> Void) {
        self.title = title
        self.isLoading = isLoading
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            ZStack {
                if isLoading {
                    ProgressView().tint(.white)
                } else {
                    Text(title)
                        .font(.dianeSubhead)
                        .foregroundStyle(.white)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(
                RoundedRectangle(cornerRadius: Radius.sm)
                    .fill(LinearGradient.dianePrimary)
            )
        }
        .buttonStyle(.plain)
        .contentShape(RoundedRectangle(cornerRadius: Radius.sm))
        .disabled(isLoading)
        .dianeElevation(Elevation.action)
        .animation(Motion.default, value: isLoading)
    }
}

// ─────────────────────────────────────────────
// MARK: - DianeSecondaryButton
// ─────────────────────────────────────────────
struct DianeSecondaryButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.dianeSubhead)
                .foregroundStyle(Color.dianeSecondary)
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(
                    RoundedRectangle(cornerRadius: Radius.sm)
                        .strokeBorder(Color.dianeBorder, lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
        .contentShape(RoundedRectangle(cornerRadius: Radius.sm))
    }
}

// ─────────────────────────────────────────────
// MARK: - DianeTextField
// ─────────────────────────────────────────────
struct DianeTextField: View {
    let placeholder: String
    @Binding var text: String
    var isSecure: Bool = false

    var body: some View {
        Group {
            if isSecure {
                SecureField(placeholder, text: $text)
            } else {
                TextField(placeholder, text: $text)
            }
        }
        .font(.dianeBody)
        .foregroundStyle(Color.dianeTextPrimary)
        .padding(.horizontal, Spacing.lg)
        .padding(.vertical, Spacing.md)
        .background(
            RoundedRectangle(cornerRadius: Radius.sm)
                .fill(Color.dianeSurface)
                .overlay(
                    RoundedRectangle(cornerRadius: Radius.sm)
                        .strokeBorder(Color.dianeBorder, lineWidth: 1)
                )
        )
        .autocorrectionDisabled()
        .textInputAutocapitalization(.never)
        .toolbarBackground(.hidden, for: .automatic)
    }
}

// ─────────────────────────────────────────────
// MARK: - DianeErrorBanner
// ─────────────────────────────────────────────
struct DianeErrorBanner: View {
    let message: String

    var body: some View {
        HStack(spacing: Spacing.sm) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Color.dianeError)
            Text(message)
                .font(.dianeBodySmall)
                .foregroundStyle(Color.dianeTextPrimary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, Spacing.lg)
        .padding(.vertical, Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: Radius.sm)
                .fill(Color.dianeError.opacity(0.10))
                .overlay(
                    RoundedRectangle(cornerRadius: Radius.sm)
                        .strokeBorder(Color.dianeError.opacity(0.30), lineWidth: 1)
                )
        )
    }
}

// ─────────────────────────────────────────────
// MARK: - Sidebar Environment Key
// Lets any tab view open the sidebar without prop drilling.
// ─────────────────────────────────────────────
struct ShowSidebarKey: EnvironmentKey {
    static let defaultValue: Binding<Bool> = .constant(false)
}

extension EnvironmentValues {
    var showSidebar: Binding<Bool> {
        get { self[ShowSidebarKey.self] }
        set { self[ShowSidebarKey.self] = newValue }
    }
}

// ─────────────────────────────────────────────
// MARK: - DianeHamburger
// Two trailing-aligned lines, different widths
// ─────────────────────────────────────────────
struct DianeHamburger: View {
    var body: some View {
        VStack(alignment: .trailing, spacing: 5) {
            RoundedRectangle(cornerRadius: 2)
                .fill(Color.dianeTextPrimary)
                .frame(width: 22, height: 2)
            RoundedRectangle(cornerRadius: 2)
                .fill(Color.dianeTextPrimary)
                .frame(width: 13, height: 2)
        }
        .frame(width: 28, height: 28)
    }
}

// ─────────────────────────────────────────────
// MARK: - DianeTopBar
// Fixed header pinned via .safeAreaInset(edge: .top).
// "DianeDOST" wordmark left — hamburger right.
// Background: surface0 (deepest chrome) + 1px border-container bottom rule.
// ─────────────────────────────────────────────
struct DianeTopBar: View {
    var title: String = "DianeDOST"
    var trailingItem: AnyView? = nil
    @Environment(\.showSidebar) private var showSidebar

    var body: some View {
        HStack(spacing: 0) {
            Text(title)
                .font(.dianeSubhead)
                .foregroundStyle(Color.dianeTextPrimary)

            Spacer()

            if let trailing = trailingItem {
                trailing
                    .padding(.trailing, Spacing.md)
            }

            Button {
                withAnimation(Motion.smooth) { showSidebar.wrappedValue = true }
            } label: {
                DianeHamburger()
                    .padding(Spacing.xs)
            }
            .buttonStyle(.plain)
            .contentShape(Rectangle())
        }
        .padding(.horizontal, Spacing.lg)
        .padding(.vertical, Spacing.md)
        .background(
            Color.dianeChrome
                .ignoresSafeArea(edges: .top)
                .overlay(alignment: .bottom) {
                    Rectangle()
                        .fill(Color.dianeBorder)
                        .frame(height: 1)
                }
        )
    }
}

// ─────────────────────────────────────────────
// MARK: - DianeSidebar  (trailing / right edge)
// Gestalt: radius-large drawer, motion-smooth slide
// ─────────────────────────────────────────────
private struct SidebarNavItem: Identifiable {
    let id = UUID()
    let label: String
    let icon: String
}

struct DianeSidebar: View {
    @Binding var isOpen: Bool
    let onLogout: () -> Void

    @AppStorage("dianeColorScheme") private var colorSchemeRaw: String = "dark"
    @State private var showAppearance = false

    private let navItems: [SidebarNavItem] = [
        .init(label: "Experts",          icon: "person.2.fill"),
        .init(label: "Notifications",    icon: "bell.fill"),
        .init(label: "Blog",             icon: "doc.richtext.fill"),
        .init(label: "Clinics",          icon: "cross.case.fill"),
        .init(label: "Customer Support", icon: "headphones"),
        .init(label: "Privacy & Policy", icon: "lock.shield.fill"),
    ]

    var body: some View {
        ZStack(alignment: .trailing) {
            // Scrim
            if isOpen {
                Color.black.opacity(0.55)
                    .ignoresSafeArea()
                    .onTapGesture { close() }
                    .transition(.opacity)
            }

            // Drawer — slides from right
            if isOpen {
                drawerContent
                    .transition(.move(edge: .trailing).combined(with: .opacity))
            }
        }
        .ignoresSafeArea()
        .animation(Motion.smooth, value: isOpen)
    }

    private var drawerContent: some View {
        VStack(spacing: 0) {

            // Logo block
            VStack(spacing: Spacing.sm) {
                Image(colorSchemeRaw == "dark" ? "logo-b" : "logo-w")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 72, height: 72)
                    .clipShape(RoundedRectangle(cornerRadius: Radius.lg))
                    .dianeElevation(Elevation.mid)
                Text("DianeDOST")
                    .font(.dianeLabel)
                    .foregroundStyle(Color.dianeTextSecondary)
                    .tracking(1.5)
                    .textCase(.uppercase)
            }
            .frame(maxWidth: .infinity)
            .padding(.top, Spacing.xxxl)
            .padding(.bottom, Spacing.xl)

            // Divider — Gestalt color-border-container
            Rectangle()
                .fill(Color.dianeBorder)
                .frame(height: 1)
                .padding(.horizontal, Spacing.lg)

            // Nav items
            VStack(spacing: 0) {
                ForEach(navItems) { item in
                    navRow(item)
                }
                appearanceRow
            }
            .padding(.top, Spacing.sm)

            Spacer()

            // Divider
            Rectangle()
                .fill(Color.dianeBorder)
                .frame(height: 1)
                .padding(.horizontal, Spacing.lg)

            // Logout row
            Button {
                close()
                onLogout()
            } label: {
                HStack(spacing: Spacing.md) {
                    Image(systemName: "rectangle.portrait.and.arrow.right")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(Color.dianeError)
                        .frame(width: 22)
                    Text("Log Out")
                        .font(.dianeBody)
                        .foregroundStyle(Color.dianeError)
                    Spacer()
                }
                .padding(.horizontal, Spacing.xl)
                .padding(.vertical, Spacing.lg)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(.bottom, Spacing.xl)
        }
        .frame(width: 280)
        .background(Color.dianeSurfaceOverlay)   // surface4 — deepest overlay
        .overlay(alignment: .leading) {
            Rectangle()
                .fill(Color.dianeBorder)
                .frame(width: 1)
        }
    }

    private var appearanceRow: some View {
        VStack(spacing: 0) {
            // Row header
            Button {
                withAnimation(Motion.default) { showAppearance.toggle() }
            } label: {
                HStack(spacing: Spacing.md) {
                    Image(systemName: "circle.lefthalf.filled")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(Color.dianeSecondary)
                        .frame(width: 22)
                    Text("Appearance")
                        .font(.dianeBody)
                        .foregroundStyle(Color.dianeTextPrimary)
                    Spacer()
                    Image(systemName: showAppearance ? "chevron.up" : "chevron.down")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Color.dianeTextSecondary)
                }
                .padding(.horizontal, Spacing.xl)
                .padding(.vertical, Spacing.md)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            // Submenu
            if showAppearance {
                VStack(spacing: 0) {
                    appearanceOption(label: "Dark",  icon: "moon.fill",  value: "dark")
                    appearanceOption(label: "Light", icon: "sun.max.fill", value: "light")
                }
                .padding(.leading, Spacing.xl + 22 + Spacing.md) // indent under icon
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
    }

    private func appearanceOption(label: String, icon: String, value: String) -> some View {
        let isActive = colorSchemeRaw == value
        return Button {
            withAnimation(Motion.default) { colorSchemeRaw = value }
        } label: {
            HStack(spacing: Spacing.sm) {
                Image(systemName: icon)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(isActive ? Color.dianePrimary : Color.dianeTextSecondary)
                    .frame(width: 18)
                Text(label)
                    .font(.dianeBodySmall)
                    .foregroundStyle(isActive ? Color.dianeTextPrimary : Color.dianeTextSecondary)
                Spacer()
                if isActive {
                    Image(systemName: "checkmark")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(Color.dianePrimary)
                }
            }
            .padding(.horizontal, Spacing.lg)
            .padding(.vertical, Spacing.sm)
            .background(
                isActive
                    ? Color.dianePrimary.opacity(0.10)
                    : Color.clear,
                in: RoundedRectangle(cornerRadius: Radius.sm)
            )
            .padding(.horizontal, Spacing.sm)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .animation(Motion.default, value: isActive)
    }

    private func navRow(_ item: SidebarNavItem) -> some View {
        Button { close() } label: {
            HStack(spacing: Spacing.md) {
                Image(systemName: item.icon)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(Color.dianeSecondary)
                    .frame(width: 22)
                Text(item.label)
                    .font(.dianeBody)
                    .foregroundStyle(Color.dianeTextPrimary)
                Spacer()
            }
            .padding(.horizontal, Spacing.xl)
            .padding(.vertical, Spacing.md)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func close() {
        withAnimation(Motion.smooth) { isOpen = false }
    }
}

// ─────────────────────────────────────────────
// MARK: - StatusPill
// ─────────────────────────────────────────────
struct StatusPill: View {
    let status: SessionStatus

    private var color: Color {
        switch status {
        case .scheduled: return .dianeWarning
        case .active:    return .dianePrimary
        case .closed:    return .dianeMoodHigh
        case .archived:  return .dianeTextSecondary
        }
    }

    var body: some View {
        Text(status.rawValue.capitalized)
            .font(.dianeCaption)
            .foregroundStyle(color)
            .padding(.horizontal, Spacing.sm)
            .padding(.vertical, Spacing.xs)
            .background(color.opacity(0.15), in: Capsule())
    }
}

// ─────────────────────────────────────────────
// MARK: - DianePill  (tag / filter chip)
// Gestalt: radius-pill, motion-default
// ─────────────────────────────────────────────
struct DianePill: View {
    let label: String
    var isSelected: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.dianeLabel)
                .foregroundStyle(isSelected ? .white : Color.dianeTextSecondary)
                .padding(.horizontal, Spacing.lg)
                .padding(.vertical, Spacing.sm)
                .background(
                    Capsule()
                        .fill(isSelected
                              ? AnyShapeStyle(LinearGradient.dianePrimary)
                              : AnyShapeStyle(Color.dianeSurface))
                        .overlay(
                            Capsule()
                                .strokeBorder(
                                    isSelected ? Color.clear : Color.dianeBorder,
                                    lineWidth: 1
                                )
                        )
                )
        }
        .buttonStyle(.plain)
        .animation(Motion.default, value: isSelected)
    }
}
