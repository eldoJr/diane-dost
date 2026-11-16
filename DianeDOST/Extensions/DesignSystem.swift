import SwiftUI

// ─────────────────────────────────────────────────────────────────────────────
// MARK: - Adaptive helper
// UIColor trait-based resolution — responds to system appearance AND to
// .preferredColorScheme() overrides set in DianeDOSTApp.
// ─────────────────────────────────────────────────────────────────────────────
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

// ─────────────────────────────────────────────────────────────────────────────
// MARK: - Primitive Palette  (never reference in UI)
// Light values: Gestalt snow-white surface hierarchy
// Dark values:  DIANE deep-violet surface hierarchy
// ─────────────────────────────────────────────────────────────────────────────
private enum Palette {
    // Brand — fixed, perceptually stable across modes
    static let violet300: UInt32 = 0x9589F5
    static let violet400: UInt32 = 0x7B6CF0
    static let violet500: UInt32 = 0x6B5CE7
    static let violet600: UInt32 = 0x5548C8
    static let violet700: UInt32 = 0x3F35A0

    // Surfaces  light → dark
    static let bg      = (light: UInt32(0xFFFFFF), dark: UInt32(0x100D1E)) // page bg
    static let chrome  = (light: UInt32(0xFFFFFF), dark: UInt32(0x0A0814)) // top bar / deepest chrome
    static let card    = (light: UInt32(0xFFFFFF), dark: UInt32(0x130F24)) // card base
    static let raised  = (light: UInt32(0xF5F5F5), dark: UInt32(0x1C1530)) // raised card
    static let overlay = (light: UInt32(0xFFFFFF), dark: UInt32(0x261D3F)) // drawer / modal

    // Text  light → dark
    static let text0   = (light: UInt32(0x111111), dark: UInt32(0xF2F0FF)) // Gestalt color-text-default
    static let text1   = (light: UInt32(0x767676), dark: UInt32(0xC4C0DC)) // Gestalt color-text-subtle
    static let text2   = (light: UInt32(0xAAAAAA), dark: UInt32(0x8B87A8)) // placeholder
    static let text3   = (light: UInt32(0xCCCCCC), dark: UInt32(0x5A5670)) // disabled

    // Borders  light → dark
    static let border0 = (light: UInt32(0xCDCDCD), dark: UInt32(0x2E2A45)) // Gestalt color-border-container
    static let border1 = (light: UInt32(0xEFEFEF), dark: UInt32(0x1E1B30)) // subtle divider

    // Status — fixed
    static let green: UInt32 = 0x3DD68C
    static let amber: UInt32 = 0xF0A429
    static let red:   UInt32 = 0xE5534B
}

// ─────────────────────────────────────────────────────────────────────────────
// MARK: - Semantic Color Tokens
// ─────────────────────────────────────────────────────────────────────────────
extension Color {
    // Backgrounds
    static let dianeBackground     = adaptive(Palette.bg.light,      Palette.bg.dark)
    static let dianeChrome         = adaptive(Palette.chrome.light,   Palette.chrome.dark)
    static let dianeSurface        = adaptive(Palette.card.light,     Palette.card.dark)
    static let dianeSurfaceRaised  = adaptive(Palette.raised.light,   Palette.raised.dark)
    static let dianeSurfaceOverlay = adaptive(Palette.overlay.light,  Palette.overlay.dark)

    // Brand (fixed)
    static let dianePrimary        = Color(rgb: Palette.violet500)
    static let dianeSecondary      = Color(rgb: Palette.violet400)
    static let dianeAccent         = Color(rgb: Palette.violet300)

    // Text
    static let dianeTextPrimary     = adaptive(Palette.text0.light, Palette.text0.dark)
    static let dianeTextSecondary   = adaptive(Palette.text1.light, Palette.text1.dark)
    static let dianeTextPlaceholder = adaptive(Palette.text2.light, Palette.text2.dark)
    static let dianeTextDisabled    = adaptive(Palette.text3.light, Palette.text3.dark)

    // Borders
    static let dianeBorder         = adaptive(Palette.border0.light, Palette.border0.dark)
    static let dianeBorderSubtle   = adaptive(Palette.border1.light, Palette.border1.dark)

    // Status (fixed)
    static let dianeSuccess        = Color(rgb: Palette.green)
    static let dianeError          = Color(rgb: Palette.red)
    static let dianeWarning        = Color(rgb: Palette.amber)

    // Mood (fixed)
    static let dianeMoodLow        = Color(rgb: Palette.red)
    static let dianeMoodMid        = Color(rgb: Palette.amber)
    static let dianeMoodHigh       = Color(rgb: Palette.green)

    // Legacy aliases
    static let dianeOnSurface       = dianeTextPrimary
    static let dianeSubtle          = dianeTextPlaceholder
    static let dianeSurfaceBase     = dianeSurface
    static let dianeSurfaceElevated = dianeSurfaceRaised
}

// ─────────────────────────────────────────────────────────────────────────────
// MARK: - Gradient Tokens
// dianeBackground adapts: white→white in light, dark0→dark1 in dark.
// dianePrimary is always the violet gradient — brand action.
// ─────────────────────────────────────────────────────────────────────────────
extension LinearGradient {
    static let dianeBackground = LinearGradient(
        colors: [Color.dianeChrome, Color.dianeBackground],
        startPoint: .top, endPoint: .bottom
    )
    static let dianePrimary = LinearGradient(
        colors: [Color(rgb: Palette.violet500), Color(rgb: Palette.violet400)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
    static let dianeChartFill = LinearGradient(
        colors: [Color(rgb: Palette.violet500).opacity(0.30), .clear],
        startPoint: .top, endPoint: .bottom
    )
    static let dianeGradient        = LinearGradient.dianeBackground
    static let dianePrimaryGradient = LinearGradient.dianePrimary
}

// ─────────────────────────────────────────────────────────────────────────────
// MARK: - Typography  (Gestalt heading-600→body-200, SF Rounded)
// ─────────────────────────────────────────────────────────────────────────────
extension Font {
    static let dianeDisplay   = Font.system(size: 34, weight: .bold,     design: .rounded)
    static let dianeTitle     = Font.system(size: 28, weight: .bold,     design: .rounded)
    static let dianeHeadline  = Font.system(size: 22, weight: .semibold, design: .rounded)
    static let dianeSubhead   = Font.system(size: 17, weight: .semibold, design: .rounded)
    static let dianeBody      = Font.system(size: 15, weight: .regular,  design: .rounded)
    static let dianeBodySmall = Font.system(size: 13, weight: .regular,  design: .rounded)
    static let dianeLabel     = Font.system(size: 12, weight: .semibold, design: .rounded)
    static let dianeCaption   = Font.system(size: 11, weight: .medium,   design: .rounded)
}

// ─────────────────────────────────────────────────────────────────────────────
// MARK: - Spacing  (Gestalt 4pt base)
// ─────────────────────────────────────────────────────────────────────────────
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

// ─────────────────────────────────────────────────────────────────────────────
// MARK: - Radius  (Gestalt: default=8, large=16, pill=9999)
// ─────────────────────────────────────────────────────────────────────────────
enum Radius {
    static let xs:   CGFloat = 4
    static let sm:   CGFloat = 8
    static let md:   CGFloat = 12
    static let lg:   CGFloat = 16
    static let xl:   CGFloat = 24
    static let pill: CGFloat = 9999
}

// ─────────────────────────────────────────────────────────────────────────────
// MARK: - Elevation  (Gestalt floating: 0 0 8px rgba(0,0,0,0.10))
// ─────────────────────────────────────────────────────────────────────────────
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

// ─────────────────────────────────────────────────────────────────────────────
// MARK: - Motion  (Gestalt default: 200ms ease)
// ─────────────────────────────────────────────────────────────────────────────
enum Motion {
    static let `default`: Animation = .easeInOut(duration: 0.20)
    static let fast:      Animation = .easeOut(duration: 0.15)
    static let smooth:    Animation = .spring(response: 0.35, dampingFraction: 0.78)
    static let bounce:    Animation = .spring(response: 0.45, dampingFraction: 0.62)
}

// ─────────────────────────────────────────────────────────────────────────────
// MARK: - Mood helper
// ─────────────────────────────────────────────────────────────────────────────
func moodColor(for score: Int) -> Color {
    switch score {
    case 1...3:  return .dianeMoodLow
    case 4...6:  return .dianeMoodMid
    case 7...10: return .dianeMoodHigh
    default:     return .dianeMoodMid
    }
}

// ─────────────────────────────────────────────────────────────────────────────
// MARK: - Color initialisers
// ─────────────────────────────────────────────────────────────────────────────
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
