import SwiftUI

// ─────────────────────────────────────────────────────────────────────────────
// DIANE Design System — tokens
//
// Principles (Apple Human Interface Guidelines):
//  • Clarity     – text uses Dynamic Type styles and meets WCAG AA contrast.
//  • Deference   – grouped surfaces (grey page, white cards) in light mode,
//                  deep violet layers in dark mode; materials for bars/sheets.
//  • Depth       – subtle elevation, continuous (squircle) corners.
//  • Accessibility – 44pt minimum tap target, Reduce Motion respected.
//
// Layers:  Palette (private primitives) → Semantic tokens (use these in UI).
// ─────────────────────────────────────────────────────────────────────────────

// MARK: - Adaptive helper
// UIColor trait-based resolution: responds to system appearance AND to
// .preferredColorScheme() overrides set in DianeDOSTApp.
private func adaptive(_ light: UInt32, _ dark: UInt32) -> Color {
    Color(uiColor: UIColor { t in
        t.userInterfaceStyle == .dark ? UIColor(rgb: dark) : UIColor(rgb: light)
    })
}

private extension UIColor {
    convenience init(rgb: UInt32) {
        self.init(
            red:   CGFloat((rgb >> 16) & 0xFF) / 255,
            green: CGFloat((rgb >> 8)  & 0xFF) / 255,
            blue:  CGFloat( rgb        & 0xFF) / 255,
            alpha: 1
        )
    }
}

// MARK: - Primitive Palette (never reference in UI)
private enum Palette {
    // Brand violet — stable across modes. violet500 on white = 4.9:1.
    static let violet300: UInt32 = 0x9589F5
    static let violet400: UInt32 = 0x7B6CF0
    static let violet500: UInt32 = 0x6B5CE7
    static let violet600: UInt32 = 0x5548C8
    static let violet700: UInt32 = 0x3F35A0

    // Surfaces (light, dark). Light follows iOS grouped style:
    // grey page (F2F2F7) with white cards.
    static let bg      = (light: UInt32(0xF2F2F7), dark: UInt32(0x100D1E)) // page
    static let chrome  = (light: UInt32(0xF2F2F7), dark: UInt32(0x0A0814)) // top of page gradient / bars
    static let card    = (light: UInt32(0xFFFFFF), dark: UInt32(0x130F24)) // card
    static let raised  = (light: UInt32(0xF2F2F7), dark: UInt32(0x1C1530)) // control / inset fill on a card
    static let overlay = (light: UInt32(0xFFFFFF), dark: UInt32(0x261D3F)) // sheet / modal

    // Text (light, dark). Light values pass WCAG AA on white and on F2F2F7
    // except disabled, which is exempt.
    static let text0   = (light: UInt32(0x111114), dark: UInt32(0xF2F0FF)) // primary    ≈ 18:1
    static let text1   = (light: UInt32(0x5C5C63), dark: UInt32(0xC4C0DC)) // secondary  ≈ 6.5:1
    static let text2   = (light: UInt32(0x74747B), dark: UInt32(0x8B87A8)) // placeholder ≈ 4.6:1
    static let text3   = (light: UInt32(0xA6A6AD), dark: UInt32(0x5A5670)) // disabled

    // Borders (light, dark)
    static let border0 = (light: UInt32(0xC6C6CC), dark: UInt32(0x2E2A45)) // container outline
    static let border1 = (light: UInt32(0xE3E3E8), dark: UInt32(0x1E1B30)) // hairline divider

    // Status (light, dark). Light values are darkened so they are readable
    // as text on white; dark values stay vivid.
    static let green = (light: UInt32(0x1E8449), dark: UInt32(0x3DD68C))
    static let amber = (light: UInt32(0xA66300), dark: UInt32(0xF0A429))
    static let red   = (light: UInt32(0xC62828), dark: UInt32(0xFF6B63))
    static let blue   = (light: UInt32(0x1F63B0), dark: UInt32(0x6AAEF0))
    static let purple = (light: UInt32(0x7D3C98), dark: UInt32(0xC792E0))
    static let pink   = (light: UInt32(0xB0295F), dark: UInt32(0xF58DB5))
}

// MARK: - Semantic Color Tokens
extension Color {
    // Backgrounds
    static let dianeBackground     = adaptive(Palette.bg.light,      Palette.bg.dark)
    static let dianeChrome         = adaptive(Palette.chrome.light,  Palette.chrome.dark)
    static let dianeSurface        = adaptive(Palette.card.light,    Palette.card.dark)
    static let dianeSurfaceRaised  = adaptive(Palette.raised.light,  Palette.raised.dark)
    static let dianeSurfaceOverlay = adaptive(Palette.overlay.light, Palette.overlay.dark)

    // Brand (fixed). Also set as AccentColor in the asset catalog.
    static let dianePrimary        = Color(rgb: Palette.violet500)
    static let dianeSecondary      = Color(rgb: Palette.violet400)
    static let dianeAccent         = Color(rgb: Palette.violet300)
    /// Pressed state of the primary action.
    static let dianePrimaryPressed = Color(rgb: Palette.violet600)
    /// Foreground on top of `dianePrimary` fills.
    static let dianeOnPrimary      = Color.white

    // Text
    static let dianeTextPrimary     = adaptive(Palette.text0.light, Palette.text0.dark)
    static let dianeTextSecondary   = adaptive(Palette.text1.light, Palette.text1.dark)
    static let dianeTextPlaceholder = adaptive(Palette.text2.light, Palette.text2.dark)
    static let dianeTextDisabled    = adaptive(Palette.text3.light, Palette.text3.dark)

    // Borders
    static let dianeBorder         = adaptive(Palette.border0.light, Palette.border0.dark)
    static let dianeBorderSubtle   = adaptive(Palette.border1.light, Palette.border1.dark)

    // Status
    static let dianeSuccess        = adaptive(Palette.green.light, Palette.green.dark)
    static let dianeError          = adaptive(Palette.red.light,   Palette.red.dark)
    static let dianeWarning        = adaptive(Palette.amber.light, Palette.amber.dark)

    // Categorical accents (adaptive, readable as text on cards)
    static let dianeInfo           = adaptive(Palette.blue.light,   Palette.blue.dark)
    static let dianePurple         = adaptive(Palette.purple.light, Palette.purple.dark)
    static let dianePink           = adaptive(Palette.pink.light,   Palette.pink.dark)

    /// Fixed (not adaptive) so white text on it keeps 5.6:1 in both modes.
    static let dianeCrisis         = Color(rgb: 0xC62828)

    // Mood
    static let dianeMoodLow        = dianeError
    static let dianeMoodMid        = dianeWarning
    static let dianeMoodHigh       = dianeSuccess

    // Legacy aliases (kept so existing screens compile during the redraw;
    // remove once no longer referenced)
    static let dianeOnSurface       = dianeTextPrimary
    static let dianeSubtle          = dianeTextPlaceholder
    static let dianeSurfaceBase     = dianeSurface
    static let dianeSurfaceElevated = dianeSurfaceRaised
}

// MARK: - Gradient Tokens
extension LinearGradient {
    /// Page background: chrome fades into page colour.
    static let dianeBackground = LinearGradient(
        colors: [Color.dianeChrome, Color.dianeBackground],
        startPoint: .top, endPoint: .bottom
    )
    /// Brand action fill.
    static let dianePrimary = LinearGradient(
        colors: [Color(rgb: Palette.violet500), Color(rgb: Palette.violet400)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
    static let dianeChartFill = LinearGradient(
        colors: [Color(rgb: Palette.violet500).opacity(0.30), .clear],
        startPoint: .top, endPoint: .bottom
    )

    // Legacy aliases
    static let dianeGradient        = LinearGradient.dianeBackground
    static let dianePrimaryGradient = LinearGradient.dianePrimary
}

// MARK: - Typography
// Dynamic Type text styles in SF Rounded. Every token scales with the user's
// text-size setting. Point sizes shown are the default (Large) size.
extension Font {
    static let dianeDisplay   = Font.system(.largeTitle,  design: .rounded, weight: .bold)      // 34
    static let dianeTitle     = Font.system(.title,       design: .rounded, weight: .bold)      // 28
    static let dianeHeadline  = Font.system(.title2,      design: .rounded, weight: .semibold)  // 22
    static let dianeSubhead   = Font.system(.headline,    design: .rounded, weight: .semibold)  // 17
    static let dianeBody      = Font.system(.subheadline, design: .rounded, weight: .regular)   // 15
    static let dianeBodySmall = Font.system(.footnote,    design: .rounded, weight: .regular)   // 13
    static let dianeLabel     = Font.system(.caption,     design: .rounded, weight: .semibold)  // 12
    static let dianeCaption   = Font.system(.caption2,    design: .rounded, weight: .medium)    // 11
}

// MARK: - Spacing (4pt base)
enum Spacing {
    static let space1: CGFloat = 4
    static let space2: CGFloat = 8
    static let space3: CGFloat = 12
    static let space4: CGFloat = 16
    static let space5: CGFloat = 24
    static let space6: CGFloat = 32
    static let space7: CGFloat = 48

    static let xs = space1; static let sm = space2; static let md = space3
    static let lg = space4; static let xl = space5; static let xxl = space6
    static let xxxl = space7
}

// MARK: - Layout
enum Layout {
    /// Apple HIG minimum hit target.
    static let minTapTarget: CGFloat = 44
    /// Standard horizontal screen margin.
    static let screenMargin: CGFloat = Spacing.lg
}

// MARK: - Radius
// Always draw with continuous corners (see `dianeRoundedRect`).
enum Radius {
    static let xs:   CGFloat = 4
    static let sm:   CGFloat = 8
    static let md:   CGFloat = 12
    static let lg:   CGFloat = 16
    static let xl:   CGFloat = 24
    static let pill: CGFloat = 9999
}

extension RoundedRectangle {
    /// Rounded rectangle with Apple's continuous (squircle) corner curve.
    static func diane(_ radius: CGFloat) -> RoundedRectangle {
        RoundedRectangle(cornerRadius: radius, style: .continuous)
    }
}

extension View {
    /// Clips to a continuous rounded rectangle.
    func dianeClip(_ radius: CGFloat) -> some View {
        clipShape(RoundedRectangle.diane(radius))
    }
}

// MARK: - Elevation
struct DianeShadow { let color: Color; let radius: CGFloat; let x: CGFloat; let y: CGFloat }

enum Elevation {
    static let low    = DianeShadow(color: .black.opacity(0.08), radius: 8,  x: 0, y: 2)
    static let mid    = DianeShadow(color: .black.opacity(0.12), radius: 16, x: 0, y: 4)
    static let action = DianeShadow(color: Color.dianePrimary.opacity(0.35), radius: 20, x: 0, y: 6)
}

extension View {
    func dianeElevation(_ e: DianeShadow) -> some View {
        shadow(color: e.color, radius: e.radius, x: e.x, y: e.y)
    }
}

extension View {
    /// Standard card surface: fill, hairline border, soft elevation.
    func dianeCardStyle(radius: CGFloat = Radius.lg, elevation: DianeShadow = Elevation.low) -> some View {
        background(
            RoundedRectangle.diane(radius)
                .fill(Color.dianeSurface)
                .overlay(
                    RoundedRectangle.diane(radius)
                        .strokeBorder(Color.dianeBorderSubtle, lineWidth: 1)
                )
        )
        .dianeElevation(elevation)
    }
}

// MARK: - Materials
// Translucent system materials for bars, floating controls and sheets.
enum DianeMaterial {
    static let bar:     Material = .bar
    static let floating: Material = .regularMaterial
    static let overlay: Material = .ultraThinMaterial
}

// MARK: - Motion
enum Motion {
    static let `default`: Animation = .easeInOut(duration: 0.20)
    static let fast:      Animation = .easeOut(duration: 0.15)
    static let smooth:    Animation = .spring(response: 0.35, dampingFraction: 0.78)
    static let bounce:    Animation = .spring(response: 0.45, dampingFraction: 0.62)
}

/// Animates a value change, or switches to a short fade when the user has
/// Reduce Motion enabled.
private struct DianeAnimationModifier<V: Equatable>: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let animation: Animation
    let value: V

    func body(content: Content) -> some View {
        content.animation(reduceMotion ? .easeOut(duration: 0.12) : animation, value: value)
    }
}

extension View {
    /// Drop-in replacement for `.animation(_:value:)` that honours Reduce Motion.
    func dianeAnimation<V: Equatable>(_ animation: Animation = Motion.smooth, value: V) -> some View {
        modifier(DianeAnimationModifier(animation: animation, value: value))
    }
}

// MARK: - Mood helper
func moodColor(for score: Int) -> Color {
    switch score {
    case 1...3:  return .dianeMoodLow
    case 4...6:  return .dianeMoodMid
    case 7...10: return .dianeMoodHigh
    default:     return .dianeMoodMid
    }
}

// MARK: - Color initialisers
extension Color {
    nonisolated init(hex: String) {
        let h = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var v: UInt64 = 0; Scanner(string: h).scanHexInt64(&v)
        self.init(red: Double((v>>16)&0xFF)/255,
                  green: Double((v>>8)&0xFF)/255,
                  blue:  Double(v&0xFF)/255)
    }

    nonisolated init(rgb: UInt32) {
        self.init(red:   Double((rgb >> 16) & 0xFF) / 255,
                  green: Double((rgb >> 8)  & 0xFF) / 255,
                  blue:  Double( rgb        & 0xFF) / 255)
    }
}
