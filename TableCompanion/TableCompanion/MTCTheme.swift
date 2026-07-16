//
//  MTCTheme.swift
//  MahjongTableCompanion
//
//  Central design system: colors, fonts, spacing, and shared visual helpers.
//  Style target: "Premium Table Control Center" — deep green table, frosted
//  glass cards, champagne-gold accents.
//

import UIKit

enum MTCTheme {

    // MARK: - Palette

    /// Deep mahjong-table green, used as the app backdrop.
    static let tableGreenDark = UIColor(red: 0.043, green: 0.157, blue: 0.118, alpha: 1.0)
    static let tableGreen     = UIColor(red: 0.063, green: 0.235, blue: 0.180, alpha: 1.0)
    static let tableGreenLite = UIColor(red: 0.098, green: 0.310, blue: 0.239, alpha: 1.0)

    /// Champagne gold accent family.
    static let gold      = UIColor(red: 0.831, green: 0.686, blue: 0.427, alpha: 1.0)
    static let goldBright = UIColor(red: 0.929, green: 0.808, blue: 0.573, alpha: 1.0)
    static let goldDeep  = UIColor(red: 0.639, green: 0.502, blue: 0.278, alpha: 1.0)

    /// Frosted glass surfaces.
    static let glassFill        = UIColor(white: 1.0, alpha: 0.08)
    static let glassFillStrong  = UIColor(white: 1.0, alpha: 0.14)
    static let glassStroke      = UIColor(white: 1.0, alpha: 0.18)

    // MARK: - Text

    static let textPrimary   = UIColor(white: 0.98, alpha: 1.0)
    static let textSecondary = UIColor(white: 0.98, alpha: 0.62)
    static let textTertiary  = UIColor(white: 0.98, alpha: 0.38)

    // MARK: - Player avatar colors

    static let avatarColors: [UIColor] = [
        UIColor(red: 0.85, green: 0.35, blue: 0.33, alpha: 1.0),
        UIColor(red: 0.36, green: 0.63, blue: 0.85, alpha: 1.0),
        UIColor(red: 0.45, green: 0.74, blue: 0.51, alpha: 1.0),
        UIColor(red: 0.90, green: 0.71, blue: 0.36, alpha: 1.0),
        UIColor(red: 0.66, green: 0.51, blue: 0.82, alpha: 1.0),
        UIColor(red: 0.88, green: 0.52, blue: 0.71, alpha: 1.0),
        UIColor(red: 0.40, green: 0.73, blue: 0.72, alpha: 1.0),
        UIColor(red: 0.79, green: 0.60, blue: 0.42, alpha: 1.0)
    ]

    static func avatarColor(_ index: Int) -> UIColor {
        guard !avatarColors.isEmpty else { return gold }
        let i = ((index % avatarColors.count) + avatarColors.count) % avatarColors.count
        return avatarColors[i]
    }

    /// Table cloth color options (label + color).
    static let clothColors: [(name: String, color: UIColor)] = [
        ("Emerald",   UIColor(red: 0.063, green: 0.235, blue: 0.180, alpha: 1.0)),
        ("Forest",    UIColor(red: 0.086, green: 0.298, blue: 0.208, alpha: 1.0)),
        ("Teal",      UIColor(red: 0.043, green: 0.243, blue: 0.259, alpha: 1.0)),
        ("Sapphire",  UIColor(red: 0.086, green: 0.196, blue: 0.353, alpha: 1.0)),
        ("Bordeaux",  UIColor(red: 0.310, green: 0.086, blue: 0.129, alpha: 1.0)),
        ("Charcoal",  UIColor(red: 0.145, green: 0.157, blue: 0.176, alpha: 1.0))
    ]

    static func clothColor(_ index: Int) -> UIColor {
        guard !clothColors.isEmpty else { return tableGreen }
        let i = ((index % clothColors.count) + clothColors.count) % clothColors.count
        return clothColors[i].color
    }

    // MARK: - Fonts

    static func title(_ size: CGFloat = 26) -> UIFont {
        UIFont.systemFont(ofSize: size, weight: .bold)
    }
    static func heading(_ size: CGFloat = 18) -> UIFont {
        UIFont.systemFont(ofSize: size, weight: .semibold)
    }
    static func body(_ size: CGFloat = 15) -> UIFont {
        UIFont.systemFont(ofSize: size, weight: .regular)
    }
    static func mono(_ size: CGFloat = 15, weight: UIFont.Weight = .semibold) -> UIFont {
        UIFont.monospacedDigitSystemFont(ofSize: size, weight: weight)
    }

    // MARK: - Metrics

    static let cardRadius: CGFloat = 20
    static let cardInset: CGFloat = 16
    static let screenInset: CGFloat = 18

    // MARK: - Backgrounds

    /// Applies the signature vertical green gradient to a view's layer.
    static func applyTableBackground(to view: UIView) {
        view.backgroundColor = tableGreenDark
        let gradient = CAGradientLayer()
        gradient.name = "MTCTableBackground"
        gradient.colors = [
            tableGreenLite.cgColor,
            tableGreen.cgColor,
            tableGreenDark.cgColor
        ]
        gradient.locations = [0.0, 0.45, 1.0]
        gradient.startPoint = CGPoint(x: 0.0, y: 0.0)
        gradient.endPoint = CGPoint(x: 1.0, y: 1.0)
        gradient.frame = view.bounds
        view.layer.insertSublayer(gradient, at: 0)
    }
}

// MARK: - Convenience

extension UIView {
    /// Keeps a named background gradient sized to the view's bounds.
    func mtcLayoutTableBackground() {
        guard let gradient = layer.sublayers?.first(where: { $0.name == "MTCTableBackground" }) as? CAGradientLayer else { return }
        gradient.frame = bounds
    }
}
