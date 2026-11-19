import Foundation

struct HomeHighlight: Codable, Identifiable {
    let id: String
    let badge: String
    let badgeColor: String
    let cardBg: String
    let title: String
    let dateLabel: String

    enum CodingKeys: String, CodingKey {
        case id, badge, title
        case badgeColor = "badge_color"
        case cardBg     = "card_bg"
        case dateLabel  = "date_label"
    }
}

struct HomeHabit: Codable, Identifiable {
    let id: String
    let icon: String
    let iconBg: String
    let iconFg: String
    let title: String
    let subtitle: String

    enum CodingKeys: String, CodingKey {
        case id, icon, title, subtitle
        case iconBg = "icon_bg"
        case iconFg = "icon_fg"
    }
}

struct HomeContent: Codable, Identifiable {
    let id: String
    let type: String
    let title: String
    let subtitle: String?
    let url: String?
    let thumbnail: String?
    let duration: String?
}

struct HomeAssessment: Codable, Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let icon: String
    let iconBg: String
    let iconFg: String

    enum CodingKeys: String, CodingKey {
        case id, title, subtitle, icon
        case iconBg = "icon_bg"
        case iconFg = "icon_fg"
    }
}

struct HomeSelfTest: Codable, Identifiable {
    let id: String
    let icon: String
    let iconBg: String
    let iconFg: String
    let gradientStart: String
    let gradientEnd: String
    let title: String
    let subtitle: String
    let duration: String

    enum CodingKeys: String, CodingKey {
        case id, icon, title, subtitle, duration
        case iconBg        = "icon_bg"
        case iconFg        = "icon_fg"
        case gradientStart = "gradient_start"
        case gradientEnd   = "gradient_end"
    }
}
