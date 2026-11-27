import SwiftUI

// ─────────────────────────────────────────────
// MARK: - DianePressStyle
// Shared press feedback: subtle scale + dim. No scale when Reduce Motion is on.
// ─────────────────────────────────────────────
struct DianePressStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.isEnabled) private var isEnabled
    var pressedScale: CGFloat = 0.98
    /// Grows the tappable area to the 44pt HIG minimum without changing the visuals.
    var minTarget: Bool = false

    func makeBody(configuration: Configuration) -> some View {
        Group {
            if minTarget {
                configuration.label
                    .frame(minWidth: Layout.minTapTarget, minHeight: Layout.minTapTarget)
                    .contentShape(Rectangle())
            } else {
                configuration.label
            }
        }
            .scaleEffect(configuration.isPressed && !reduceMotion ? pressedScale : 1)
            .opacity(configuration.isPressed ? 0.85 : (isEnabled ? 1 : 0.5))
            .animation(Motion.fast, value: configuration.isPressed)
    }
}

// ─────────────────────────────────────────────
// MARK: - DianeCard
// Light: white card on grey page, soft shadow, hairline border.
// Dark: layered violet surface with border.
// ─────────────────────────────────────────────
struct DianeCard<Content: View>: View {
    var elevated: Bool = false
    let content: Content
    @Environment(\.colorScheme) private var scheme

    init(elevated: Bool = false, @ViewBuilder content: () -> Content) {
        self.elevated = elevated
        self.content = content()
    }

    private var fill: Color {
        // In light mode "raised" would be the same grey as the page, so the
        // card stays white and relies on the stronger shadow instead.
        (elevated && scheme == .dark) ? Color.dianeSurfaceRaised : Color.dianeSurface
    }

    var body: some View {
        content
            .padding(Spacing.lg)
            .background(
                RoundedRectangle.diane(Radius.lg)
                    .fill(fill)
                    .overlay(
                        RoundedRectangle.diane(Radius.lg)
                            .strokeBorder(Color.dianeBorderSubtle, lineWidth: 1)
                    )
            )
            .dianeElevation(elevated ? Elevation.mid : Elevation.low)
    }
}

// ─────────────────────────────────────────────
// MARK: - DianePrimaryButton
// ─────────────────────────────────────────────
struct DianePrimaryButton: View {
    let title: String
    var isLoading: Bool = false
    let action: () -> Void

    @Environment(\.isEnabled) private var isEnabled

    init(_ title: String, isLoading: Bool = false, action: @escaping () -> Void) {
        self.title = title
        self.isLoading = isLoading
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            ZStack {
                // Keep the title in layout while loading so the button never resizes.
                Text(title)
                    .font(.dianeSubhead)
                    .foregroundStyle(Color.dianeOnPrimary)
                    .opacity(isLoading ? 0 : 1)
                if isLoading {
                    ProgressView().tint(Color.dianeOnPrimary)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(
                RoundedRectangle.diane(Radius.md)
                    .fill(LinearGradient.dianePrimary)
            )
            .contentShape(RoundedRectangle.diane(Radius.md))
        }
        .buttonStyle(DianePressStyle())
        .disabled(isLoading)
        .dianeElevation(isEnabled && !isLoading ? Elevation.action : Elevation.low)
        .dianeAnimation(Motion.default, value: isLoading)
        .accessibilityLabel(title)
        .accessibilityValue(isLoading ? "Loading" : "")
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
                .foregroundStyle(Color.dianePrimary)
                .frame(maxWidth: .infinity, minHeight: 52)
                .background(
                    RoundedRectangle.diane(Radius.md)
                        .strokeBorder(Color.dianeBorder, lineWidth: 1)
                )
                .contentShape(RoundedRectangle.diane(Radius.md))
        }
        .buttonStyle(DianePressStyle())
    }
}

// ─────────────────────────────────────────────
// MARK: - DianeTextField
// Border turns violet while focused.
// ─────────────────────────────────────────────
struct DianeTextField: View {
    let placeholder: String
    @Binding var text: String
    var isSecure: Bool = false

    @FocusState private var isFocused: Bool

    var body: some View {
        Group {
            if isSecure {
                SecureField("", text: $text, prompt: prompt)
            } else {
                TextField("", text: $text, prompt: prompt)
            }
        }
        .focused($isFocused)
        .font(.dianeBody)
        .foregroundStyle(Color.dianeTextPrimary)
        .tint(Color.dianePrimary)
        .padding(.horizontal, Spacing.lg)
        .frame(minHeight: 52)
        .background(
            RoundedRectangle.diane(Radius.md)
                .fill(Color.dianeSurface)
                .overlay(
                    RoundedRectangle.diane(Radius.md)
                        .strokeBorder(
                            isFocused ? Color.dianePrimary : Color.dianeBorder,
                            lineWidth: isFocused ? 2 : 1
                        )
                )
        )
        .contentShape(RoundedRectangle.diane(Radius.md))
        .onTapGesture { isFocused = true }
        .autocorrectionDisabled()
        .textInputAutocapitalization(.never)
        .dianeAnimation(Motion.fast, value: isFocused)
        .accessibilityLabel(placeholder)
    }

    private var prompt: Text {
        Text(placeholder).foregroundColor(Color.dianeTextPlaceholder)
    }
}

// ─────────────────────────────────────────────
// MARK: - DianeErrorBanner
// ─────────────────────────────────────────────
struct DianeErrorBanner: View {
    let message: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Spacing.sm) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.dianeBodySmall.weight(.semibold))
                .foregroundStyle(Color.dianeError)
                .accessibilityHidden(true)
            Text(message)
                .font(.dianeBodySmall)
                .foregroundStyle(Color.dianeTextPrimary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, Spacing.lg)
        .padding(.vertical, Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle.diane(Radius.md)
                .fill(Color.dianeError.opacity(0.10))
                .overlay(
                    RoundedRectangle.diane(Radius.md)
                        .strokeBorder(Color.dianeError.opacity(0.30), lineWidth: 1)
                )
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Error: \(message)")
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
// Two trailing-aligned lines, different widths. Decorative: the enclosing
// button provides the accessibility label.
// ─────────────────────────────────────────────
struct DianeHamburger: View {
    var body: some View {
        VStack(alignment: .trailing, spacing: 5) {
            Capsule()
                .fill(Color.dianeTextPrimary)
                .frame(width: 22, height: 2)
            Capsule()
                .fill(Color.dianeTextPrimary)
                .frame(width: 13, height: 2)
        }
        .frame(width: Layout.minTapTarget, height: Layout.minTapTarget)
        .accessibilityHidden(true)
    }
}

// ─────────────────────────────────────────────
// MARK: - DianeTopBar
// Pinned via .safeAreaInset(edge: .top). Translucent bar material with a
// hairline bottom rule, 44pt menu target.
// ─────────────────────────────────────────────
struct DianeTopBar: View {
    var title: String = "Wayfinder"
    var trailingItem: AnyView? = nil
    @Environment(\.showSidebar) private var showSidebar

    var body: some View {
        HStack(spacing: Spacing.sm) {
            Text(title)
                .font(.dianeSubhead)
                .foregroundStyle(Color.dianeTextPrimary)
                .lineLimit(1)
                .accessibilityAddTraits(.isHeader)

            Spacer(minLength: Spacing.sm)

            if let trailing = trailingItem {
                trailing
            }

            Button {
                withAnimation(Motion.smooth) { showSidebar.wrappedValue = true }
            } label: {
                DianeHamburger()
            }
            .buttonStyle(DianePressStyle(pressedScale: 0.92))
            .contentShape(Rectangle())
            .accessibilityLabel("Menu")
            .accessibilityHint("Opens the navigation drawer")
        }
        .padding(.leading, Spacing.lg)
        .padding(.trailing, Spacing.xs)
        .frame(minHeight: Layout.minTapTarget + Spacing.sm)
        .background(
            Rectangle()
                .fill(DianeMaterial.bar)
                .ignoresSafeArea(edges: .top)
                .overlay(alignment: .bottom) {
                    Rectangle()
                        .fill(Color.dianeBorderSubtle)
                        .frame(height: 1)
                }
        )
    }
}

// ─────────────────────────────────────────────
// MARK: - DianeSidebar  (trailing / right edge)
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
            if isOpen {
                Color.black.opacity(0.45)
                    .ignoresSafeArea()
                    .onTapGesture { close() }
                    .transition(.opacity)
                    .accessibilityElement()
                    .accessibilityLabel("Close menu")
                    .accessibilityAddTraits(.isButton)

                drawerContent
                    .transition(.move(edge: .trailing).combined(with: .opacity))
            }
        }
        .ignoresSafeArea()
        .dianeAnimation(Motion.smooth, value: isOpen)
    }

    private var drawerContent: some View {
        VStack(spacing: 0) {

            // Logo block
            VStack(spacing: Spacing.sm) {
                Image(colorSchemeRaw == "dark" ? "logo-b" : "logo-w")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 72, height: 72)
                    .dianeClip(Radius.lg)
                    .dianeElevation(Elevation.mid)
                    .accessibilityHidden(true)
                Text("Wayfinder")
                    .font(.dianeLabel)
                    .foregroundStyle(Color.dianeTextSecondary)
                    .tracking(1.5)
                    .textCase(.uppercase)
            }
            .frame(maxWidth: .infinity)
            .padding(.top, Spacing.xxxl + Spacing.sm)
            .padding(.bottom, Spacing.xl)

            divider

            ScrollView {
                VStack(spacing: 0) {
                    ForEach(navItems) { item in
                        navRow(item)
                    }
                    appearanceRow
                }
                .padding(.top, Spacing.sm)
            }

            divider

            Button {
                close()
                onLogout()
            } label: {
                HStack(spacing: Spacing.md) {
                    Image(systemName: "rectangle.portrait.and.arrow.right")
                        .font(.dianeBody.weight(.medium))
                        .foregroundStyle(Color.dianeError)
                        .frame(width: 24)
                        .accessibilityHidden(true)
                    Text("Log Out")
                        .font(.dianeBody)
                        .foregroundStyle(Color.dianeError)
                    Spacer()
                }
                .padding(.horizontal, Spacing.xl)
                .frame(minHeight: Layout.minTapTarget + Spacing.sm)
                .contentShape(Rectangle())
            }
            .buttonStyle(DianePressStyle(pressedScale: 1))
            .padding(.bottom, Spacing.lg)
        }
        .frame(width: 300)
        .frame(maxHeight: .infinity)
        .background(Color.dianeSurfaceOverlay)
        .overlay(alignment: .leading) {
            Rectangle()
                .fill(Color.dianeBorderSubtle)
                .frame(width: 1)
        }
        .dianeElevation(Elevation.mid)
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
        .accessibilityAction(.escape) { close() }
    }

    private var divider: some View {
        Rectangle()
            .fill(Color.dianeBorderSubtle)
            .frame(height: 1)
            .padding(.horizontal, Spacing.lg)
    }

    private var appearanceRow: some View {
        VStack(spacing: 0) {
            Button {
                withAnimation(Motion.default) { showAppearance.toggle() }
            } label: {
                HStack(spacing: Spacing.md) {
                    Image(systemName: "circle.lefthalf.filled")
                        .font(.dianeBody.weight(.medium))
                        .foregroundStyle(Color.dianePrimary)
                        .frame(width: 24)
                        .accessibilityHidden(true)
                    Text("Appearance")
                        .font(.dianeBody)
                        .foregroundStyle(Color.dianeTextPrimary)
                    Spacer()
                    Image(systemName: "chevron.down")
                        .font(.dianeCaption.weight(.semibold))
                        .foregroundStyle(Color.dianeTextSecondary)
                        .rotationEffect(.degrees(showAppearance ? 180 : 0))
                        .accessibilityHidden(true)
                }
                .padding(.horizontal, Spacing.xl)
                .frame(minHeight: Layout.minTapTarget)
                .contentShape(Rectangle())
            }
            .buttonStyle(DianePressStyle(pressedScale: 1))
            .accessibilityValue(showAppearance ? "Expanded" : "Collapsed")

            if showAppearance {
                VStack(spacing: Spacing.xs) {
                    appearanceOption(label: "Dark",  icon: "moon.fill",    value: "dark")
                    appearanceOption(label: "Light", icon: "sun.max.fill", value: "light")
                }
                .padding(.leading, Spacing.xl + 24 + Spacing.md - Spacing.sm)
                .padding(.trailing, Spacing.sm)
                .padding(.bottom, Spacing.sm)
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
                    .font(.dianeBodySmall.weight(.medium))
                    .foregroundStyle(isActive ? Color.dianePrimary : Color.dianeTextSecondary)
                    .frame(width: 20)
                    .accessibilityHidden(true)
                Text(label)
                    .font(.dianeBodySmall)
                    .foregroundStyle(isActive ? Color.dianeTextPrimary : Color.dianeTextSecondary)
                Spacer()
                if isActive {
                    Image(systemName: "checkmark")
                        .font(.dianeCaption.weight(.bold))
                        .foregroundStyle(Color.dianePrimary)
                        .accessibilityHidden(true)
                }
            }
            .padding(.horizontal, Spacing.md)
            .frame(minHeight: Layout.minTapTarget)
            .background(
                isActive ? Color.dianePrimary.opacity(0.10) : Color.clear,
                in: RoundedRectangle.diane(Radius.md)
            )
            .contentShape(RoundedRectangle.diane(Radius.md))
        }
        .buttonStyle(DianePressStyle(pressedScale: 1))
        .accessibilityAddTraits(isActive ? .isSelected : [])
    }

    private func navRow(_ item: SidebarNavItem) -> some View {
        Button { close() } label: {
            HStack(spacing: Spacing.md) {
                Image(systemName: item.icon)
                    .font(.dianeBody.weight(.medium))
                    .foregroundStyle(Color.dianePrimary)
                    .frame(width: 24)
                    .accessibilityHidden(true)
                Text(item.label)
                    .font(.dianeBody)
                    .foregroundStyle(Color.dianeTextPrimary)
                Spacer()
            }
            .padding(.horizontal, Spacing.xl)
            .frame(minHeight: Layout.minTapTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(DianePressStyle(pressedScale: 1))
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
            .accessibilityLabel("Status: \(status.rawValue)")
    }
}

// ─────────────────────────────────────────────
// MARK: - DianePill  (tag / filter chip)
// Visual pill stays compact; the tappable area is at least 44pt tall.
// ─────────────────────────────────────────────
struct DianePill: View {
    let label: String
    var isSelected: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.dianeLabel)
                .foregroundStyle(isSelected ? Color.dianeOnPrimary : Color.dianeTextSecondary)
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
                .frame(minHeight: Layout.minTapTarget)
                .contentShape(Rectangle())
        }
        .buttonStyle(DianePressStyle())
        .dianeAnimation(Motion.default, value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

// ─────────────────────────────────────────────
// MARK: - DianeStateView
// Full-width empty / error / offline state with an optional action.
// ─────────────────────────────────────────────
struct DianeStateView: View {
    let icon: String
    var tint: Color = .dianePrimary
    let title: String
    let message: String
    var actionTitle: String? = nil
    var actionIcon: String? = nil
    var action: () -> Void = {}

    var body: some View {
        VStack(spacing: Spacing.lg) {
            Image(systemName: icon)
                .font(.dianeDisplay)
                .foregroundStyle(tint)
                .frame(width: 88, height: 88)
                .background(tint.opacity(0.14), in: Circle())
                .accessibilityHidden(true)
            VStack(spacing: Spacing.xs) {
                Text(title)
                    .font(.dianeSubhead)
                    .foregroundStyle(Color.dianeTextPrimary)
                    .multilineTextAlignment(.center)
                Text(message)
                    .font(.dianeBodySmall)
                    .foregroundStyle(Color.dianeTextSecondary)
                    .multilineTextAlignment(.center)
            }
            if let actionTitle {
                Button(action: action) {
                    HStack(spacing: Spacing.xs) {
                        if let actionIcon {
                            Image(systemName: actionIcon).accessibilityHidden(true)
                        }
                        Text(actionTitle)
                    }
                    .font(.dianeLabel)
                    .foregroundStyle(Color.dianeOnPrimary)
                    .padding(.horizontal, Spacing.xl)
                    .frame(minHeight: Layout.minTapTarget + Spacing.xs)
                    .background(LinearGradient.dianePrimary, in: Capsule())
                    .contentShape(Capsule())
                }
                .buttonStyle(DianePressStyle())
            }
        }
        .frame(maxWidth: 420)
        .frame(maxWidth: .infinity)
        .padding(.horizontal, Spacing.xl)
        .accessibilityElement(children: .contain)
    }
}
