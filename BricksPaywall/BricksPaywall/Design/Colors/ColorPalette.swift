import SwiftUI

extension Color {
    // MARK: - Background
    /// Screen background, header gradient end.
    static let backgroundPrimary = Color(light: Color(hex: 0xF2F2F7), dark: Color(hex: 0x000000))

    /// Plan cards.
    static let backgroundSecondary = Color(light: Color(hex: 0xFFFFFF), dark: Color(hex: 0x1C1C1E))

    /// Backdrop around the hero photo: the photo's own white, so the two blend on wide screens.
    static let backgroundHero = Color(light: Color(hex: 0xFFFFFF), dark: Color(hex: 0xFFFFFF))

    // MARK: - Text
    /// Screen title.
    static let textHeading = Color(light: Color(hex: 0x212121), dark: Color(hex: 0xF2F2F7))

    /// Plan name and price, advantage titles, document body.
    static let textPrimary = Color(light: Color(hex: 0x0C0C0D), dark: Color(hex: 0xFFFFFF))

    /// Descriptions, plan details, conditions, "Updated ..." line.
    static let textSecondary = Color(light: Color(hex: 0x767C89), dark: Color(hex: 0x98989F))

    /// CTA label, badge label, CTA spinner.
    static let textOnAccent = Color(light: Color(hex: 0xFFFFFF), dark: Color(hex: 0xFFFFFF))

    // MARK: - Accent
    /// CTA background, selected-plan border, legal links.
    static let accentPrimary = Color(light: Color(hex: 0x007AFF), dark: Color(hex: 0x0A84FF))

    /// "Best value" badge background.
    static let accentPositive = Color(light: Color(hex: 0x34C759), dark: Color(hex: 0x30D158))
}

extension ShapeStyle where Self == Color {
    static var backgroundPrimary: Color { Color.backgroundPrimary }
    static var backgroundSecondary: Color { Color.backgroundSecondary }
    static var backgroundHero: Color { Color.backgroundHero }
    static var textHeading: Color { Color.textHeading }
    static var textPrimary: Color { Color.textPrimary }
    static var textSecondary: Color { Color.textSecondary }
    static var textOnAccent: Color { Color.textOnAccent }
    static var accentPrimary: Color { Color.accentPrimary }
    static var accentPositive: Color { Color.accentPositive }
}
